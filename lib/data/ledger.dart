import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';
import 'model.dart';
import 'repository.dart';
export 'model.dart';

class Ledger extends ChangeNotifier {
  Ledger(this.repository);
  final TransactionRepository repository;
  List<Entry> _entries = [];
  List<Entry> inMonth(DateTime month) => _entries
      .where((e) => e.date.year == month.year && e.date.month == month.month)
      .toList(growable: false);
  static Future<Ledger> open() async {
    final path = p.join(await getDatabasesPath(), 'pocket-ledger.db');
    final store = Ledger(
      await TransactionRepository.open(databaseFactory, path),
    );
    await store.refresh();
    return store;
  }

  Future<void> refresh() async {
    _entries = await repository.readAll();
    notifyListeners();
  }

  Future<void> save(Entry e) async {
    await repository.save(e);
    await refresh();
  }

  Future<void> remove(int id) async {
    await repository.remove(id);
    await refresh();
  }
}
