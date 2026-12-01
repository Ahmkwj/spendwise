import 'package:sqflite/sqflite.dart' show Database;

import '../database/app_database.dart';

abstract class Repository {
  Future<Database> get database => AppDatabase.instance.database;

  Future<int> insertOrUpdate(String table, Map<String, Object?> row) async {
    final db = await database;
    final id = row['id'] as int?;
    if (id == null) return db.insert(table, row);
    await db.update(table, row, where: 'id = ?', whereArgs: [id]);
    return id;
  }

  Future<void> deleteById(String table, int id) async {
    final db = await database;
    await db.delete(table, where: 'id = ?', whereArgs: [id]);
  }
}
