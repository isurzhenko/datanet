import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:csv/csv.dart';
import 'package:datanet/data/database.dart';
import 'package:drift/drift.dart' show Variable;

enum InferredType { string, integer, double_, boolean, date }

class CsvPreview {
  final List<String> headers;
  final List<List<String?>> rows; // first N rows for preview
  final List<InferredType> types;
  final int totalRowsEstimate; // if known (-1 if unknown)
  CsvPreview({
    required this.headers,
    required this.rows,
    required this.types,
    required this.totalRowsEstimate,
  });
}

class CsvImportOptions {
  final String path;
  final String delimiter;
  final bool hasHeader;
  final String? datasetName;
  final int previewRows;
  CsvImportOptions({
    required this.path,
    this.delimiter = ',',
    this.hasHeader = true,
    this.datasetName,
    this.previewRows = 20,
  });
}

class CsvImporter {
  final AppDatabase db;
  CsvImporter(this.db);

  Future<CsvPreview> preview(CsvImportOptions options) async {
    final file = File(options.path);
    final csvConverter = CsvToListConverter(
      fieldDelimiter: options.delimiter,
      shouldParseNumbers: false,
      eol: '\n',
    );
    final stream = file.openRead().transform(utf8.decoder).transform(const LineSplitter());
    final rows = <List<String?>>[];
    List<String> headers = [];
    int lineIndex = 0;
    await for (final line in stream) {
      if (line.isEmpty) continue;
      final parsed = csvConverter.convert(line, shouldParseNumbers: false, eol: '\n');
      if (parsed.isEmpty) continue;
      final first = parsed.first.map((e) => e?.toString()).toList();
      if (lineIndex == 0 && options.hasHeader) {
        headers = first.map((h) => (h ?? '').trim()).toList();
      } else {
        rows.add(first);
      }
      lineIndex++;
      if (rows.length >= options.previewRows) break;
    }
    if (headers.isEmpty) {
      final cols = rows.isNotEmpty ? rows.first.length : 0;
      headers = List.generate(cols, (i) => 'col_${i + 1}');
    }
    final types = _inferTypes(headers.length, rows);
    return CsvPreview(headers: headers, rows: rows, types: types, totalRowsEstimate: -1);
  }

  List<InferredType> _inferTypes(int columnCount, List<List<String?>> rows) {
    final result = List<InferredType>.filled(columnCount, InferredType.string);
    for (int c = 0; c < columnCount; c++) {
      InferredType current = InferredType.boolean; // start narrow, expand as needed
      for (final row in rows) {
        final value = c < row.length ? row[c] : null;
        if (value == null || value.isEmpty) continue;
        final t = _classify(value);
        current = _widen(current, t);
        if (current == InferredType.string) break; // can't widen further
      }
      result[c] = current;
    }
    return result;
  }

  InferredType _classify(String v) {
    final lv = v.toLowerCase();
    if (lv == 'true' || lv == 'false') return InferredType.boolean;
    final intVal = int.tryParse(v);
    if (intVal != null) return InferredType.integer;
    final dblVal = double.tryParse(v);
    if (dblVal != null) return InferredType.double_;
    // simple date heuristics: ISO8601 or yyyy-mm-dd
    final iso = DateTime.tryParse(v);
    if (iso != null) return InferredType.date;
    return InferredType.string;
  }

  InferredType _widen(InferredType a, InferredType b) {
    // precedence: boolean < integer < double < date < string
    int rank(InferredType t) {
      switch (t) {
        case InferredType.boolean:
          return 0;
        case InferredType.integer:
          return 1;
        case InferredType.double_:
          return 2;
        case InferredType.date:
          return 3;
        case InferredType.string:
          return 4;
      }
    }

    return rank(a) >= rank(b) ? a : b;
  }

  Future<int> importFile(CsvImportOptions options, {void Function(int processed)? onProgress, FutureOr<bool> Function()? isCancelled}) async {
    final file = File(options.path);
    final input = await file.openRead().transform(utf8.decoder).join();
  // Specify eol='\n' to ensure newline row separation on Unix-style files
  final converter = CsvToListConverter(fieldDelimiter: options.delimiter, shouldParseNumbers: false, eol: '\n');
    final parsed = converter.convert(input);
    if (parsed.isEmpty) return 0;

    late final List<String> headers;
    final rows = <List<String?>>[];
    if (options.hasHeader) {
      headers = parsed.first.map((e) => (e ?? '').toString()).toList();
      rows.addAll(parsed.skip(1).map((r) => r.map((e) => e?.toString()).toList()));
    } else {
      headers = List.generate(parsed.first.length, (i) => 'col_${i + 1}');
      rows.addAll(parsed.map((r) => r.map((e) => e?.toString()).toList()));
    }
    final types = _inferTypes(headers.length, rows.take(200).toList());

    // Create dataset entry
    final datasetName = options.datasetName ?? File(options.path).uri.pathSegments.last;
    final datasetId = await db.insertDataset(name: datasetName, path: options.path, rows: rows.length, cols: headers.length);

    // Insert columns metadata
    final companions = <DatasetColumnsCompanion>[];
    for (int i = 0; i < headers.length; i++) {
      final t = types[i];
      companions.add(DatasetColumnsCompanion.insert(
        datasetId: datasetId,
        name: headers[i],
        inferredType: _typeToString(t),
        ordinal: i,
      ));
    }
    await db.insertColumns(datasetId, companions);

    // Insert rows (single batch for simplicity and reliability in tests)
    int processed = 0;
    final rowCompanionsAll = rows
        .map((r) => DatasetRowsCompanion.insert(
              datasetId: datasetId,
              rawJson: jsonEncode(_rowToMap(headers, types, r)),
            ))
        .toList();
    assert(rows.isNotEmpty == rowCompanionsAll.isNotEmpty, 'Row list unexpectedly empty');
    if (rowCompanionsAll.isNotEmpty) {
      if (isCancelled == null || !(await isCancelled())) {
        await db.insertRows(datasetId, rowCompanionsAll);
        processed = rowCompanionsAll.length;
        if (onProgress != null) onProgress(processed);
      }
    }

    // Debug: verify inserted count matches expectation during tests
    try {
      final verify = await db.customSelect(
        'SELECT COUNT(*) AS c FROM dataset_rows WHERE dataset_id = ?',
        variables: [Variable<int>(datasetId)],
      ).getSingle();
      final inserted = verify.data['c'] as int? ?? -1;
      assert(inserted == processed, 'Inserted rows ($inserted) do not match expected ($processed)');
    } catch (_) {
      // ignore in production
    }

    await db.upsertDatasetCounts(datasetId, rows: processed, cols: headers.length);
    return datasetId;
  }

  String _typeToString(InferredType t) {
    switch (t) {
      case InferredType.string:
        return 'string';
      case InferredType.integer:
        return 'int';
      case InferredType.double_:
        return 'double';
      case InferredType.boolean:
        return 'bool';
      case InferredType.date:
        return 'date';
    }
  }

  Map<String, dynamic> _rowToMap(List<String> headers, List<InferredType> types, List<String?> row) {
    final map = <String, dynamic>{};
    for (int i = 0; i < headers.length; i++) {
      final key = headers[i];
      final String? v = i < row.length ? row[i] : null;
      if (v == null || v.isEmpty) {
        map[key] = null;
        continue;
      }
      switch (types[i]) {
        case InferredType.boolean:
          map[key] = v.toLowerCase() == 'true';
          break;
        case InferredType.integer:
          map[key] = int.tryParse(v);
          break;
        case InferredType.double_:
          map[key] = double.tryParse(v);
          break;
        case InferredType.date:
          final dt = DateTime.tryParse(v);
          map[key] = dt?.toIso8601String() ?? v;
          break;
        case InferredType.string:
          map[key] = v;
          break;
      }
    }
    return map;
  }
}
