import 'package:sqflite/sqflite.dart' show ConflictAlgorithm;

import 'repository.dart';

class SettingsRepository extends Repository {
  static const _monthlyBudgetKey = 'monthly_budget';

  Future<double> getMonthlyBudget() async {
    final db = await database;
    final rows = await db.query(
      'settings',
      where: 'key = ?',
      whereArgs: [_monthlyBudgetKey],
    );
    if (rows.isEmpty) return 0;
    return double.parse(rows.first['value'] as String);
  }

  Future<void> saveMonthlyBudget(double amount) async {
    final db = await database;
    await db.insert('settings', {
      'key': _monthlyBudgetKey,
      'value': amount.toString(),
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }
}
