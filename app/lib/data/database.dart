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
  // Public constructor for app runtime. Uses LazyDatabase under the hood.
  AppDatabase() : super(_openConnection());
  // Legacy helper if call sites expect a Future.
  static Future<AppDatabase> create() async => AppDatabase();
  // Test-only in-memory database
  AppDatabase.memory() : super(NativeDatabase.memory(logStatements: true));

  @override
  int get schemaVersion => 3;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) async {
          await m.createAll();
          await _postCreatePragmasAndIndexes(this);
        },
        onUpgrade: (m, from, to) async {
          if (from < 2) {
            await m.createTable(this.datasetColumns);
            await m.createTable(this.datasetRows);
          }
          if (from < 3) {
            await _postCreatePragmasAndIndexes(this);
          }
        },
        beforeOpen: (details) async {
          // Enforce foreign keys and switch to WAL mode for better concurrency.
          await customStatement('PRAGMA foreign_keys = ON');
          await customStatement('PRAGMA journal_mode = WAL');
          await customStatement('PRAGMA synchronous = NORMAL');
        },
      );

  static Future<void> _postCreatePragmasAndIndexes(AppDatabase db) async {
    // Helpful indexes for common lookups
    await db.customStatement('CREATE INDEX IF NOT EXISTS idx_dataset_columns_dataset_id ON dataset_columns(dataset_id)');
    await db.customStatement('CREATE INDEX IF NOT EXISTS idx_dataset_rows_dataset_id ON dataset_rows(dataset_id)');
  }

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
    await batch((b) => b.insertAll(this.datasetRows, companions));
  }
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dir = await getApplicationDocumentsDirectory();
    final file = File(p.join(dir.path, 'datanet.db'));
    return NativeDatabase.createInBackground(file);
  });
}
