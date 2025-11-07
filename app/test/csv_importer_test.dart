import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:datanet/data/database.dart';
import 'package:datanet/data/csv_importer.dart';
import 'package:path/path.dart' as p;
import 'package:drift/drift.dart' show Variable;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('CsvImporter inference', () {
    late AppDatabase db;
    late CsvImporter importer;

    setUp(() async {
      db = AppDatabase.memory();
      importer = CsvImporter(db);
    });

    tearDown(() async {
      await db.close();
    });

    test('infers primitive types correctly', () async {
      final dir = Directory.systemTemp.createTempSync();
      final file = File(p.join(dir.path, 'sample.csv'));
      file.writeAsStringSync('a,b,c,d,e\ntrue,1,1.5,2024-01-02,hello');

      final preview = await importer.preview(CsvImportOptions(path: file.path));
      expect(preview.headers, ['a', 'b', 'c', 'd', 'e']);
      expect(preview.types.map((t) => t.name).toList(), ['boolean', 'integer', 'double_', 'date', 'string']);
    });
  });

  group('CsvImporter import', () {
    late AppDatabase db;
    late CsvImporter importer;

    setUp(() async {
      db = AppDatabase.memory();
      importer = CsvImporter(db);
    });

    tearDown(() async {
      await db.close();
    });

    test('imports rows and metadata', () async {
      final dir = Directory.systemTemp.createTempSync();
      final file = File(p.join(dir.path, 'dataset.csv'));
      file.writeAsStringSync('x,y\n1,2\n3,4');

  final prev = await importer.preview(CsvImportOptions(path: file.path));
  expect(prev.rows.length, 2);

      final datasetId = await importer.importFile(CsvImportOptions(path: file.path));
  final dataset = await (db.select(db.datasets)..where((t) => t.id.equals(datasetId))).getSingle();
  expect(dataset.rows, 2);
  expect(dataset.cols, 2);
  final columns = await db.select(db.datasetColumns).get();
  expect(columns.length, 2);
  // Ensure table exists
  final tableExists = await db
      .customSelect("SELECT name FROM sqlite_master WHERE type='table' AND name='dataset_rows'")
      .get();
  expect(tableExists.isNotEmpty, true);
  // Direct selection of rows
  final allRows = await db.select(db.datasetRows).get();
  expect(allRows.length, 2);
  // Count via customSelect with typed variable
  final rowCount = await db.customSelect('SELECT COUNT(*) AS c FROM dataset_rows WHERE dataset_id = ?', variables: [Variable<int>(datasetId)]).getSingle();
  expect(rowCount.data['c'], 2);
  // Fallback diagnostic: count all rows without WHERE
  final totalCount = await db.customSelect('SELECT COUNT(*) AS c FROM dataset_rows').getSingle();
  expect(totalCount.data['c'], 2);

  // Manual insert diagnostic
  await db.into(db.datasetRows).insert(DatasetRowsCompanion.insert(datasetId: datasetId, rawJson: '{"x":5,"y":6}'));
  final afterManual = await db.select(db.datasetRows).get();
  expect(afterManual.length, 3);
    });

    test('db inserts rows directly', () async {
      final datasetId = await db.insertDataset(name: 't', path: '/tmp/t.csv', rows: 0, cols: 2);
      await db.insertRows(datasetId, [
        DatasetRowsCompanion.insert(datasetId: datasetId, rawJson: '{"a":1}'),
        DatasetRowsCompanion.insert(datasetId: datasetId, rawJson: '{"a":2}'),
      ]);
      final count = await db.customSelect('SELECT COUNT(*) AS c FROM dataset_rows WHERE dataset_id = ?', variables: [Variable<int>(datasetId)]).getSingle();
      expect(count.data['c'], 2);
    });
  });
}
