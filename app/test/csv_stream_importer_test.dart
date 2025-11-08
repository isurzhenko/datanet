import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:datanet/data/database.dart';
import 'package:datanet/data/csv_importer.dart';
import 'package:path/path.dart' as p;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  group('Streaming import', () {
    late AppDatabase db;
    late CsvImporter importer;

    setUp(() async {
      db = AppDatabase.memory();
      importer = CsvImporter(db);
    });

    tearDown(() async {
      await db.close();
    });

    test('reports progress and errors', () async {
      final dir = Directory.systemTemp.createTempSync();
      final file = File(p.join(dir.path, 'stream.csv'));
      // Intentionally include malformed integer and boolean rows
      file.writeAsStringSync('a,b,c\n1,true,2024-01-02\nX,false,2024-01-03\n2,maybe,2024-01-04');

  int lastProcessed = 0;
  int lastTotal = 0;
      final outcome = await importer.importWithProgress(
        CsvImportOptions(
          path: file.path,
          hasHeader: true,
          typeOverrides: const [InferredType.integer, InferredType.boolean, InferredType.date],
        ),
        onProgress: (p, t) {
          lastProcessed = p;
          lastTotal = t;
        },
      );

  expect(lastTotal, 3);
      expect(outcome.total, 3);
  expect(lastProcessed, outcome.processed);
      // Valid rows: first (ok), second has invalid integer for 'a', third invalid boolean
      expect(outcome.processed, 1); // only first row inserted
      expect(outcome.skipped, 2);
      expect(outcome.errors.length, 2);
      expect(outcome.errors.first.message.contains('Invalid integer'), true);
      expect(outcome.errors.last.message.contains('Invalid boolean'), true);
    });
  });
}
