import 'package:sqflite_common/sqlite_api.dart';
import 'model.dart';

class TransactionRepository {
  TransactionRepository(this.db);
  final Database db;
  static Future<TransactionRepository> open(
    DatabaseFactory factory,
    String path,
  ) async {
    final db = await factory.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: 1,
        onCreate: (db, _) async {
          await db.execute(
            'CREATE TABLE entries (id INTEGER PRIMARY KEY AUTOINCREMENT, '
            "kind TEXT NOT NULL CHECK(kind IN ('expense','income')), "
            'cents INTEGER NOT NULL CHECK(cents > 0), category TEXT NOT NULL, '
            'note TEXT NOT NULL, date TEXT NOT NULL)',
          );
        },
      ),
    );
    return TransactionRepository(db);
  }

  Future<List<Entry>> readAll() async => (await db.query(
    'entries',
    orderBy: 'date DESC, id DESC',
  )).map(Entry.read).toList();

  Future<void> save(Entry e) async {
    if (e.cents <= 0 ||
        e.cents > 99999999999 ||
        !categories[e.kind]!.contains(e.category)) {
      throw ArgumentError('Invalid transaction');
    }
    if (e.id == null) {
      await db.insert('entries', e.fields);
    } else if (await db.update(
          'entries',
          e.fields,
          where: 'id = ?',
          whereArgs: [e.id],
        ) !=
        1) {
      throw StateError('Transaction missing');
    }
  }

  Future<void> remove(int id) async {
    await db.delete('entries', where: 'id = ?', whereArgs: [id]);
  }
}
