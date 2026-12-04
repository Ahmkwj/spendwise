import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/budget.dart';
import '../models/category.dart';
import '../models/expense.dart';
import '../models/recurring_payment.dart';
import '../utils/formatters.dart';
import 'sample_data.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();

  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) {
      return _database!;
    }

    _database = await _initDB();

    return _database!;
  }

  Future<Database> _initDB() async {
    String path = join(await getDatabasesPath(), 'spendwise.db');

    return await openDatabase(path, version: 1, onCreate: _createDB);
  }

  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE categories (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        icon INTEGER NOT NULL,
        color INTEGER NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE transactions (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        amount REAL NOT NULL,
        category_id INTEGER NOT NULL,
        date TEXT NOT NULL,
        is_needed INTEGER NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE budgets (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        category_id INTEGER NOT NULL UNIQUE,
        monthly_limit REAL NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE recurring_payments (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        amount REAL NOT NULL,
        category_id INTEGER NOT NULL,
        is_monthly INTEGER NOT NULL,
        next_date TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE settings (
        key TEXT PRIMARY KEY,
        value TEXT NOT NULL
      )
    ''');

    await insertSampleData(db);
  }

  Future<List<Category>> getCategories() async {
    Database db = await instance.database;

    List<Map<String, dynamic>> rows = await db.query(
      'categories',
      orderBy: 'id',
    );

    List<Category> categories = [];
    for (var row in rows) {
      categories.add(Category.fromMap(row));
    }
    return categories;
  }

  Future<int> insertCategory(Category category) async {
    Database db = await instance.database;

    return await db.insert('categories', category.toMap());
  }

  Future<int> updateCategory(int id, Category category) async {
    Database db = await instance.database;

    return await db.update(
      'categories',
      category.toMap(),
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<List<Expense>> getExpenses(List<Category> categories) async {
    Database db = await instance.database;

    List<Map<String, dynamic>> rows = await db.query(
      'transactions',
      orderBy: 'date DESC, id DESC',
    );

    List<Expense> expenses = [];
    for (var row in rows) {
      Category category = findCategory(categories, row['category_id']);
      expenses.add(Expense.fromMap(row, category));
    }
    return expenses;
  }

  Future<int> insertExpense(Expense expense) async {
    Database db = await instance.database;

    return await db.insert('transactions', expense.toMap());
  }

  Future<int> updateExpense(int id, Expense expense) async {
    Database db = await instance.database;

    return await db.update(
      'transactions',
      expense.toMap(),
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> deleteExpense(int id) async {
    Database db = await instance.database;

    return await db.delete('transactions', where: 'id = ?', whereArgs: [id]);
  }

  Future<List<Budget>> getBudgets(List<Category> categories) async {
    Database db = await instance.database;

    List<Map<String, dynamic>> rows = await db.query(
      'budgets',
      orderBy: 'category_id',
    );

    List<Budget> budgets = [];
    for (var row in rows) {
      Category category = findCategory(categories, row['category_id']);
      budgets.add(Budget.fromMap(row, category));
    }
    return budgets;
  }

  Future<int> insertBudget(Budget budget) async {
    Database db = await instance.database;

    return await db.insert('budgets', budget.toMap());
  }

  Future<int> updateBudget(int id, Budget budget) async {
    Database db = await instance.database;

    return await db.update(
      'budgets',
      budget.toMap(),
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> deleteBudget(int id) async {
    Database db = await instance.database;

    return await db.delete('budgets', where: 'id = ?', whereArgs: [id]);
  }

  Future<List<RecurringPayment>> getRecurringPayments(
    List<Category> categories,
  ) async {
    Database db = await instance.database;

    List<Map<String, dynamic>> rows = await db.query(
      'recurring_payments',
      orderBy: 'next_date',
    );

    List<RecurringPayment> payments = [];
    for (var row in rows) {
      Category category = findCategory(categories, row['category_id']);
      payments.add(RecurringPayment.fromMap(row, category));
    }
    return payments;
  }

  Future<int> insertRecurringPayment(RecurringPayment payment) async {
    Database db = await instance.database;

    return await db.insert('recurring_payments', payment.toMap());
  }

  Future<int> updateRecurringPayment(int id, RecurringPayment payment) async {
    Database db = await instance.database;

    return await db.update(
      'recurring_payments',
      payment.toMap(),
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> deleteRecurringPayment(int id) async {
    Database db = await instance.database;

    return await db.delete(
      'recurring_payments',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> addDuePayments() async {
    Database db = await instance.database;

    List<Map<String, dynamic>> rows = await db.query('recurring_payments');

    DateTime now = today();

    for (var row in rows) {
      DateTime nextDate = DateTime.parse(row['next_date']);

      if (nextDate.isAfter(now)) {
        continue;
      }

      while (!nextDate.isAfter(now)) {
        await db.insert('transactions', {
          'title': row['name'],
          'amount': row['amount'],
          'category_id': row['category_id'],
          'date': toDatabaseDate(nextDate),
          'is_needed': 1,
        });

        if (row['is_monthly'] == 1) {
          nextDate = DateTime(nextDate.year, nextDate.month + 1, nextDate.day);
        } else {
          nextDate = DateTime(nextDate.year, nextDate.month, nextDate.day + 7);
        }
      }

      await db.update(
        'recurring_payments',
        {'next_date': toDatabaseDate(nextDate)},
        where: 'id = ?',
        whereArgs: [row['id']],
      );
    }
  }

  Future<double> getMonthlyBudget() async {
    Database db = await instance.database;

    List<Map<String, dynamic>> rows = await db.query(
      'settings',
      where: 'key = ?',
      whereArgs: ['monthly_budget'],
    );

    if (rows.isEmpty) {
      return 0;
    }
    return double.parse(rows[0]['value']);
  }

  Future<void> saveMonthlyBudget(double amount) async {
    Database db = await instance.database;

    await db.delete(
      'settings',
      where: 'key = ?',
      whereArgs: ['monthly_budget'],
    );

    await db.insert('settings', {
      'key': 'monthly_budget',
      'value': amount.toString(),
    });
  }

  Future<void> clearAllData() async {
    Database db = await instance.database;

    await db.delete('transactions');
    await db.delete('budgets');
    await db.delete('recurring_payments');
    await db.delete('categories');

    await insertDefaultCategories(db);
  }
}
