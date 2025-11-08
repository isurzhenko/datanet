import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:csv/csv.dart';
import 'package:drift/drift.dart' show Variable;
import 'package:datanet/data/database.dart';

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
  final List<InferredType>? typeOverrides; // optional per-column override
  CsvImportOptions({
    required this.path,
    this.delimiter = ',', // pass 'auto' to enable delimiter detection
    this.hasHeader = true,
    this.datasetName,
    this.previewRows = 20,
    this.typeOverrides,
  });
}

class ImportRowError {
  final int rowIndex; // 0-based index within data rows (excluding header)
  final String message;
  final List<String?> row;
  ImportRowError({required this.rowIndex, required this.message, required this.row});
}

class ImportOutcome {
  final int datasetId;
  final int processed;
  final int skipped;
  final int total;
  final List<ImportRowError> errors;
  final List<String> headers;
  final List<InferredType> types;
  ImportOutcome({required this.datasetId, required this.processed, required this.skipped, required this.total, required this.errors, required this.headers, required this.types});
}

class CsvImporter {
  final AppDatabase db;
  CsvImporter(this.db);

  Future<CsvPreview> preview(CsvImportOptions options) async {
    final file = File(options.path);
    final delimiter = options.delimiter == 'auto' ? await _detectDelimiter(file) : options.delimiter;
    final csvConverter = CsvToListConverter(
      fieldDelimiter: delimiter,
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
    var types = _inferTypes(headers.length, rows);
    if (options.typeOverrides != null && options.typeOverrides!.length == types.length) {
      types = List<InferredType>.from(options.typeOverrides!);
    }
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
    // Backward compatible thin wrapper delegating to streaming method
    final outcome = await importWithProgress(options,
        onProgress: (processed, total) => onProgress?.call(processed), isCancelled: isCancelled);
    return outcome.datasetId;
  }

  Future<ImportOutcome> importWithProgress(
    CsvImportOptions options, {
    void Function(int processed, int total)? onProgress,
    FutureOr<bool> Function()? isCancelled,
  }) async {
    final file = File(options.path);
    final delimiter = options.delimiter == 'auto' ? await _detectDelimiter(file) : options.delimiter;

    // Pass 1: read headers, sample first N rows for inference, and count total rows
    final recStream1 = _recordStream(file);
  List<String>? headersOpt;
    final sample = <List<String?>>[];
    int total = 0;
    final converter = CsvToListConverter(fieldDelimiter: delimiter, shouldParseNumbers: false, eol: '\n');
    await for (final rec in recStream1) {
      if (rec.isEmpty) continue;
      final parsed = converter.convert(rec);
      if (parsed.isEmpty) continue;
      final row = parsed.first.map((e) => e?.toString()).toList();
      if (headersOpt == null) {
        if (options.hasHeader) {
          headersOpt = row.map((h) => (h ?? '').trim()).toList();
          continue;
        } else {
          headersOpt = List.generate(row.length, (i) => 'col_${i + 1}');
        }
      }
      total++;
      if (sample.length < 200) sample.add(row);
    }
  headersOpt ??= const <String>[];
  if (headersOpt.isEmpty) {
      // Empty dataset
      final emptyId = await db.insertDataset(
        name: options.datasetName ?? File(options.path).uri.pathSegments.last,
        path: options.path,
        rows: 0,
        cols: 0,
      );
      return ImportOutcome(datasetId: emptyId, processed: 0, skipped: 0, total: 0, errors: const [], headers: const [], types: const []);
    }

  final headers = headersOpt;
    var types = _inferTypes(headers.length, sample);
    if (options.typeOverrides != null && options.typeOverrides!.length == types.length) {
      types = List<InferredType>.from(options.typeOverrides!);
    }

    // Transaction: create dataset + columns, then stream Pass 2 to insert rows in chunks
    return await db.transaction<ImportOutcome>(() async {
      final datasetName = options.datasetName ?? File(options.path).uri.pathSegments.last;
  final datasetId = await db.insertDataset(name: datasetName, path: options.path, rows: total, cols: headers.length);

      final colCompanions = <DatasetColumnsCompanion>[];
      for (int i = 0; i < headers.length; i++) {
        colCompanions.add(DatasetColumnsCompanion.insert(
          datasetId: datasetId,
          name: headers[i],
          inferredType: _typeToString(types[i]),
          ordinal: i,
        ));
      }
      await db.insertColumns(datasetId, colCompanions);

      // Pass 2: stream rows and insert
      final recStream2 = _recordStream(file);
      int processed = 0;
      final errors = <ImportRowError>[];
      final toInsert = <DatasetRowsCompanion>[];
      int dataIndex = -1; // -1 until first data row hit; increments starting at 0
      await for (final rec in recStream2) {
        if (rec.isEmpty) continue;
        final parsed = converter.convert(rec);
        if (parsed.isEmpty) continue;
        final row = parsed.first.map((e) => e?.toString()).toList();

        // Skip header if present
        if (options.hasHeader && dataIndex < 0) {
          dataIndex = 0;
          continue;
        }
        if (dataIndex < 0) dataIndex = 0; // no header case

        if (isCancelled != null && await isCancelled()) break;

        final err = _validateRow(headers, types, row);
        if (err != null) {
          errors.add(ImportRowError(rowIndex: dataIndex, message: err, row: row));
        } else {
          toInsert.add(DatasetRowsCompanion.insert(datasetId: datasetId, rawJson: jsonEncode(_rowToMap(headers, types, row))));
          processed++;
        }
        dataIndex++;

        if (toInsert.length >= 500) {
          await db.insertRows(datasetId, List.of(toInsert));
          toInsert.clear();
          onProgress?.call(processed, total);
        }
      }
      if (toInsert.isNotEmpty) {
        await db.insertRows(datasetId, toInsert);
      }
      onProgress?.call(processed, total);
      await db.upsertDatasetCounts(datasetId, rows: processed, cols: headers.length);
      return ImportOutcome(datasetId: datasetId, processed: processed, skipped: total - processed, total: total, errors: errors, headers: headers, types: types);
    });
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

  // Return error message if row doesn't match expected types; otherwise null
  String? _validateRow(List<String> headers, List<InferredType> types, List<String?> row) {
    for (int i = 0; i < headers.length; i++) {
      final String? v = i < row.length ? row[i] : null;
      if (v == null || v.isEmpty) continue; // nulls allowed
      switch (types[i]) {
        case InferredType.boolean:
          final lv = v.toLowerCase();
          if (lv != 'true' && lv != 'false') return "Invalid boolean for '${headers[i]}': '$v'";
          break;
        case InferredType.integer:
          if (int.tryParse(v) == null) return "Invalid integer for '${headers[i]}': '$v'";
          break;
        case InferredType.double_:
          if (double.tryParse(v) == null) return "Invalid number for '${headers[i]}': '$v'";
          break;
        case InferredType.date:
          if (DateTime.tryParse(v) == null) return "Invalid date for '${headers[i]}': '$v'";
          break;
        case InferredType.string:
          // always ok
          break;
      }
    }
    return null;
  }

  Future<String> _detectDelimiter(File file) async {
    // Simple heuristic: Sample first 4KB and count candidate delimiters.
    final candidates = {',': 0, ';': 0, '\t': 0, '|': 0};
    final sampleBytes = await file.openRead(0, 4096).fold<List<int>>(<int>[], (prev, chunk) {
      prev.addAll(chunk);
      return prev;
    });
    final sample = utf8.decode(sampleBytes, allowMalformed: true);
    for (final key in candidates.keys) {
      final pattern = key == '\t' ? '\t' : key;
      candidates[key] = _countOccurrences(sample, pattern);
    }
    String best = ',';
    int bestCount = -1;
    candidates.forEach((k, v) {
      if (v > bestCount) {
        best = k;
        bestCount = v;
      }
    });
    return bestCount <= 0 ? ',' : best;
  }

  int _countOccurrences(String source, String pattern) {
    int count = 0;
    int index = 0;
    while (true) {
      index = source.indexOf(pattern, index);
      if (index == -1) break;
      count++;
      index += pattern.length;
    }
    return count;
  }

  // Stream CSV records (rows) robustly: join lines until quotes are balanced
  Stream<String> _recordStream(File file) async* {
    final lineStream = file.openRead().transform(utf8.decoder).transform(const LineSplitter());
    final buffer = StringBuffer();
    bool inQuotes = false;
    await for (final line in lineStream) {
      // Append the physical line and a newline; CSV parser will respect newlines inside quotes
      buffer.write(line);
      buffer.write('\n');
      // Scan line to update inQuotes state, respecting escaped quotes ""
      for (int i = 0; i < line.length; i++) {
        final ch = line.codeUnitAt(i);
        if (ch == 34) { // '"'
          if (inQuotes) {
            final isEscaped = (i + 1 < line.length) && line.codeUnitAt(i + 1) == 34;
            if (isEscaped) {
              // Skip the escaped quote pair
              i++; // advance to consume second quote
              continue;
            }
            // closing quote
            inQuotes = false;
          } else {
            // opening quote
            inQuotes = true;
          }
        }
      }
      if (!inQuotes) {
        final record = buffer.toString();
        buffer.clear();
        if (record.isNotEmpty) yield record;
      }
    }
    // Flush trailing partial record (if file ended while still in quotes, treat as a record)
    if (buffer.isNotEmpty) {
      final record = buffer.toString();
      if (record.isNotEmpty) yield record;
    }
  }

  // _rawQuoteCount removed; inQuotes scan is used instead

  // Retry insertion for failed rows using provided overrides (types). Returns processed/skipped for those rows.
  Future<(int processed, int skipped, List<ImportRowError> remaining)> retryFailedRows({
    required int datasetId,
    required CsvImportOptions options,
    required Set<int> errorIndices,
  }) async {
    final file = File(options.path);
    final delimiter = options.delimiter == 'auto' ? await _detectDelimiter(file) : options.delimiter;
    final converter = CsvToListConverter(fieldDelimiter: delimiter, shouldParseNumbers: false, eol: '\n');
    final headers = <String>[];
    List<InferredType> types = options.typeOverrides ?? [];

    int dataIndex = -1;
    int processed = 0;
    int skipped = 0;
    final remaining = <ImportRowError>[];
    final toInsert = <DatasetRowsCompanion>[];
    final recStream = _recordStream(file);
    await for (final rec in recStream) {
      if (rec.isEmpty) continue;
      final parsed = converter.convert(rec);
      if (parsed.isEmpty) continue;
      final row = parsed.first.map((e) => e?.toString()).toList();
      if (dataIndex < 0) {
        // header or first row without header
        if (options.hasHeader) {
          headers.clear();
          headers.addAll(row.map((e) => (e ?? '').toString()));
          dataIndex = 0;
          continue;
        } else {
          if (headers.isEmpty) headers.addAll(List.generate(row.length, (i) => 'col_${i + 1}'));
          dataIndex = 0;
        }
      }
      // Only process rows whose index is in errorIndices
      if (!errorIndices.contains(dataIndex)) {
        dataIndex++;
        continue;
      }
      if (types.isEmpty) {
        // Fallback infer once if not provided
        types = _inferTypes(headers.length, [row]);
      }
      final err = _validateRow(headers, types, row);
      if (err != null) {
        remaining.add(ImportRowError(rowIndex: dataIndex, message: err, row: row));
        skipped++;
      } else {
        toInsert.add(DatasetRowsCompanion.insert(datasetId: datasetId, rawJson: jsonEncode(_rowToMap(headers, types, row))));
        processed++;
      }
      if (toInsert.length >= 200) {
        await db.insertRows(datasetId, List.of(toInsert));
        toInsert.clear();
      }
      dataIndex++;
    }
    if (toInsert.isNotEmpty) {
      await db.insertRows(datasetId, toInsert);
    }
    // Update counts
    final currentProcessed = processed;
    final q = await db.customSelect('SELECT rows AS r, cols AS c FROM datasets WHERE id = ?', variables: [Variable<int>(datasetId)]).getSingleOrNull();
    final prevRows = (q?.data['r'] as int?) ?? 0;
    final prevCols = (q?.data['c'] as int?) ?? headers.length;
    await db.upsertDatasetCounts(datasetId, rows: prevRows + currentProcessed, cols: prevCols);
    return (processed, skipped, remaining);
  }

  Future<String> exportErrorsCsv(String outPath, List<String> headers, List<ImportRowError> errors) async {
    final f = File(outPath);
    final sink = f.openWrite();
    // Header line plus _error column
    final hdr = [...headers, '_error'];
    sink.writeln(_toCsvLine(hdr));
    for (final e in errors) {
      final row = [...e.row.map((v) => v ?? ''), e.message];
      sink.writeln(_toCsvLine(row));
    }
    await sink.flush();
    await sink.close();
    return f.path;
  }

  String _toCsvLine(List<dynamic> fields) {
    String esc(String s) {
      if (s.contains(',') || s.contains('"') || s.contains('\n') || s.contains('\r')) {
        return '"' + s.replaceAll('"', '""') + '"';
      }
      return s;
    }
    return fields.map((f) => esc(f.toString())).join(',');
  }
}
