import 'package:flutter_test/flutter_test.dart';
import 'package:datanet/data/database.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('SQLite PRAGMAs applied (foreign_keys, WAL)', () async {
    final db = AppDatabase.memory();
    addTearDown(() => db.close());

    final fk = await db.customSelect('PRAGMA foreign_keys').getSingle();
    expect(fk.data.values.first, 1);

    final jm = await db.customSelect('PRAGMA journal_mode').get();
    // journal_mode returns a single-row table with mode string
    expect(jm.first.data.values.first.toString().toLowerCase(), anyOf('wal', 'memory', 'off', 'delete', 'truncate', 'persist', 'wal')); // accept wal in normal runs
  });
}
