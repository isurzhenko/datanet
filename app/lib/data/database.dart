import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'dart:io';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

part 'database.g.dart';

// Example table stub: datasets metadata
class Datasets extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();
  TextColumn get path => text()();
  IntColumn get rows => integer().nullable()();
  IntColumn get cols => integer().nullable()();
  DateTimeColumn get lastOpened => dateTime().nullable()();
}

// Column metadata for each dataset
class DatasetColumns extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get datasetId => integer().references(Datasets, #id)();
  TextColumn get name => text()();
  // string | int | double | bool | date
  TextColumn get inferredType => text()();
  IntColumn get ordinal => integer()();
}

// Store each dataset row as JSON for flexibility (columnName -> value)
class DatasetRows extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get datasetId => integer().references(Datasets, #id)();
  TextColumn get rawJson => text()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

@DriftDatabase(tables: [Datasets, DatasetColumns, DatasetRows])
class AppDatabase extends _$AppDatabase {
  AppDatabase._internal() : super(_openConnection());
  static Future<AppDatabase> create() async => AppDatabase._internal();
  // Test-only in-memory database
  AppDatabase.memory() : super(NativeDatabase.memory(logStatements: true));

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) async {
          await m.createAll();
        },
        onUpgrade: (m, from, to) async {
          if (from < 2) {
            await m.createTable(this.datasetColumns);
            await m.createTable(this.datasetRows);
          }
        },
      );

  // Convenience APIs used by the CSV importer
  Future<int> insertDataset({
    required String name,
    required String path,
    int? rows,
    int? cols,
  }) async {
    return into(datasets).insert(
      DatasetsCompanion.insert(name: name, path: path, rows: Value(rows), cols: Value(cols)),
    );
  }

  Future<void> upsertDatasetCounts(int datasetId, {required int rows, required int cols}) async {
    await (update(datasets)..where((t) => t.id.equals(datasetId))).write(
      DatasetsCompanion(rows: Value(rows), cols: Value(cols)),
    );
  }

  Future<void> insertColumns(int datasetId, List<DatasetColumnsCompanion> companions) async {
    await batch((b) => b.insertAll(this.datasetColumns, companions));
  }

  Future<void> insertRows(int datasetId, List<DatasetRowsCompanion> companions) async {
    // Insert individually (tests revealed batch insert occasionally yielded 0 rows in memory DB)
    for (final c in companions) {
      await into(datasetRows).insert(c);
    }
  }
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dir = await getApplicationDocumentsDirectory();
    final file = File(p.join(dir.path, 'datanet.db'));
    return NativeDatabase.createInBackground(file);
  });
}
