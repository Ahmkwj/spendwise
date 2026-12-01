import 'package:sqflite/sqflite.dart' show DatabaseExecutor;

import '../models/budget.dart';
import '../models/category.dart';
import '../models/recurring_payment.dart';
import '../models/transaction.dart';
import '../theme.dart';
import '../utils/formatters.dart';

class SampleData {
  static final defaultCategories = [
    Category(
      name: 'Rent & Bills',
      iconName: 'bills',
      colorValue: AppColors.bills.toARGB32(),
    ),
    Category(
      name: 'Food & Groceries',
      iconName: 'food',
      colorValue: AppColors.food.toARGB32(),
    ),
    Category(
      name: 'Transport',
      iconName: 'transport',
      colorValue: AppColors.transport.toARGB32(),
    ),
    Category(
      name: 'Shopping',
      iconName: 'shopping',
      colorValue: AppColors.shopping.toARGB32(),
    ),
    Category(
      name: 'Entertainment',
      iconName: 'entertainment',
      colorValue: AppColors.entertainment.toARGB32(),
    ),
    Category(
      name: 'Health',
      iconName: 'health',
      colorValue: AppColors.health.toARGB32(),
    ),
    Category(
      name: 'Other',
      iconName: 'other',
      colorValue: AppColors.other.toARGB32(),
    ),
  ];

  static Future<Map<String, Category>> insertCategories(
    DatabaseExecutor db,
  ) async {
    final saved = <String, Category>{};
    for (final category in defaultCategories) {
      final id = await db.insert('categories', category.toMap());
      saved[category.name] = category.withId(id);
    }
    return saved;
  }

  static Future<void> insertAll(DatabaseExecutor db) async {
    final categories = await insertCategories(db);
    final now = today();
    DateTime daysAgo(int days) => DateTime(now.year, now.month, now.day - days);
    DateTime nextDayOfMonth(int day) => now.day < day
        ? DateTime(now.year, now.month, day)
        : DateTime(now.year, now.month + 1, day);

    await db.insert('settings', {'key': 'monthly_budget', 'value': '6000'});

    final budgets = [
      Budget(category: categories['Rent & Bills']!, monthlyLimit: 2800),
      Budget(category: categories['Food & Groceries']!, monthlyLimit: 900),
      Budget(category: categories['Transport']!, monthlyLimit: 500),
      Budget(category: categories['Shopping']!, monthlyLimit: 300),
      Budget(category: categories['Entertainment']!, monthlyLimit: 300),
    ];
    for (final budget in budgets) {
      await db.insert('budgets', budget.toMap());
    }

    final transactions = [
      Transaction(
        title: 'Talabat order',
        amount: 64,
        category: categories['Food & Groceries']!,
        date: daysAgo(0),
        isNeeded: false,
      ),
      Transaction(
        title: 'Metro card top-up',
        amount: 30,
        category: categories['Transport']!,
        date: daysAgo(0),
        isNeeded: true,
      ),
      Transaction(
        title: 'Carrefour',
        amount: 186,
        category: categories['Food & Groceries']!,
        date: daysAgo(1),
        isNeeded: true,
      ),
      Transaction(
        title: 'Uber',
        amount: 42,
        category: categories['Transport']!,
        date: daysAgo(1),
        isNeeded: true,
      ),
      Transaction(
        title: 'H&M',
        amount: 220,
        category: categories['Shopping']!,
        date: daysAgo(2),
        isNeeded: false,
      ),
      Transaction(
        title: 'Starbucks',
        amount: 28,
        category: categories['Food & Groceries']!,
        date: daysAgo(2),
        isNeeded: false,
      ),
      Transaction(
        title: 'Cinema tickets',
        amount: 80,
        category: categories['Entertainment']!,
        date: daysAgo(4),
        isNeeded: false,
      ),
      Transaction(
        title: 'Lulu Hypermarket',
        amount: 240,
        category: categories['Food & Groceries']!,
        date: daysAgo(5),
        isNeeded: true,
      ),
      Transaction(
        title: 'Pharmacy',
        amount: 55,
        category: categories['Health']!,
        date: daysAgo(6),
        isNeeded: true,
      ),
      Transaction(
        title: 'Electricity bill',
        amount: 300,
        category: categories['Rent & Bills']!,
        date: daysAgo(9),
        isNeeded: true,
      ),
      Transaction(
        title: 'Karwa taxi',
        amount: 35,
        category: categories['Transport']!,
        date: daysAgo(11),
        isNeeded: true,
      ),
      Transaction(
        title: 'Zara',
        amount: 160,
        category: categories['Shopping']!,
        date: daysAgo(13),
        isNeeded: false,
      ),
      Transaction(
        title: 'Monoprix',
        amount: 120,
        category: categories['Food & Groceries']!,
        date: daysAgo(16),
        isNeeded: true,
      ),
      Transaction(
        title: 'Rent',
        amount: 2500,
        category: categories['Rent & Bills']!,
        date: daysAgo(now.day - 1),
        isNeeded: true,
      ),
    ];
    for (final transaction in transactions) {
      await db.insert('transactions', transaction.toMap());
    }

    final payments = [
      RecurringPayment(
        name: 'Rent',
        amount: 2500,
        category: categories['Rent & Bills']!,
        isMonthly: true,
        nextDate: nextDayOfMonth(1),
      ),
      RecurringPayment(
        name: 'Internet',
        amount: 150,
        category: categories['Rent & Bills']!,
        isMonthly: true,
        nextDate: nextDayOfMonth(5),
      ),
      RecurringPayment(
        name: 'Phone bill',
        amount: 150,
        category: categories['Rent & Bills']!,
        isMonthly: true,
        nextDate: nextDayOfMonth(10),
      ),
      RecurringPayment(
        name: 'Netflix',
        amount: 39,
        category: categories['Entertainment']!,
        isMonthly: true,
        nextDate: nextDayOfMonth(12),
      ),
      RecurringPayment(
        name: 'Metro pass',
        amount: 30,
        category: categories['Transport']!,
        isMonthly: false,
        nextDate: daysAgo(-3),
      ),
    ];
    for (final payment in payments) {
      await db.insert('recurring_payments', payment.toMap());
    }
  }
}
