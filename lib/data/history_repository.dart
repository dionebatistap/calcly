import 'package:sqflite/sqflite.dart';

import '../models/history_entry.dart';

class HistoryRepository {
  HistoryRepository(this._db, {this.maxEntries = 500});

  final Database _db;
  final int maxEntries;

  /// Insere e apaga os mais antigos além do limite. Retorna a entrada com id.
  Future<HistoryEntry> insert(HistoryEntry entry) async {
    return _db.transaction((txn) async {
      final id = await txn.insert('history', entry.toMap()..remove('id'));
      await txn.rawDelete(
        'DELETE FROM history WHERE id NOT IN '
        '(SELECT id FROM history ORDER BY created_at DESC, id DESC LIMIT ?)',
        [maxEntries],
      );
      return entry.copyWith(id: id);
    });
  }

  /// Mais recentes primeiro.
  Future<List<HistoryEntry>> list() async {
    final rows = await _db.query(
      'history',
      orderBy: 'created_at DESC, id DESC',
    );
    return rows.map(HistoryEntry.fromMap).toList();
  }

  Future<void> delete(int id) =>
      _db.delete('history', where: 'id = ?', whereArgs: [id]);

  Future<void> clear() => _db.delete('history');

  Future<int> count() async =>
      Sqflite.firstIntValue(
        await _db.rawQuery('SELECT COUNT(*) FROM history'),
      ) ??
      0;
}
