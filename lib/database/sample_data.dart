import 'package:sqflite/sqflite.dart';

import '../utils/formatters.dart';

const int bills = 1;
const int food = 2;
const int transport = 3;
const int shopping = 4;
const int entertainment = 5;
const int health = 6;

Future<void> insertDefaultCategories(Database db) async {
  List<String> names = [
    'Rent & Bills',
    'Food & Groceries',
    'Transport',
    'Shopping',
    'Entertainment',
    'Health',
    'Other',
  ];

  for (int i = 0; i < names.length; i++) {
    await db.insert('categories', {'name': names[i], 'icon': i, 'color': i});
  }
}

DateTime daysAgo(int days) {
  DateTime now = today();
  return DateTime(now.year, now.month, now.day - days);
}

DateTime nextDayOfMonth(int day) {
  DateTime now = today();
  if (now.day < day) {
    return DateTime(now.year, now.month, day);
  }
  return DateTime(now.year, now.month + 1, day);
}

Future<void> addExpense(
  Database db,
  String title,
  double amount,
  int categoryId,
  int days,
  bool isNeeded,
) async {
  await db.insert('transactions', {
    'title': title,
    'amount': amount,
    'category_id': categoryId,
    'date': toDatabaseDate(daysAgo(days)),
    'is_needed': isNeeded ? 1 : 0,
  });
}

Future<void> addBudget(Database db, int categoryId, double limit) async {
  await db.insert('budgets', {
    'category_id': categoryId,
    'monthly_limit': limit,
  });
}

Future<void> addRecurring(
  Database db,
  String name,
  double amount,
  int categoryId,
  bool isMonthly,
  DateTime nextDate,
) async {
  await db.insert('recurring_payments', {
    'name': name,
    'amount': amount,
    'category_id': categoryId,
    'is_monthly': isMonthly ? 1 : 0,
    'next_date': toDatabaseDate(nextDate),
  });
}

Future<void> insertSampleData(Database db) async {
  await insertDefaultCategories(db);

  await db.insert('settings', {'key': 'monthly_budget', 'value': '6000'});

  await addBudget(db, bills, 2800);
  await addBudget(db, food, 900);
  await addBudget(db, transport, 500);
  await addBudget(db, shopping, 300);
  await addBudget(db, entertainment, 300);

  await addExpense(db, 'Talabat order', 64, food, 0, false);
  await addExpense(db, 'Metro card top-up', 30, transport, 0, true);
  await addExpense(db, 'Carrefour', 186, food, 1, true);
  await addExpense(db, 'Uber', 42, transport, 1, true);
  await addExpense(db, 'H&M', 220, shopping, 2, false);
  await addExpense(db, 'Starbucks', 28, food, 2, false);
  await addExpense(db, 'Cinema tickets', 80, entertainment, 4, false);
  await addExpense(db, 'Lulu Hypermarket', 240, food, 5, true);
  await addExpense(db, 'Pharmacy', 55, health, 6, true);
  await addExpense(db, 'Electricity bill', 300, bills, 9, true);
  await addExpense(db, 'Karwa taxi', 35, transport, 11, true);
  await addExpense(db, 'Zara', 160, shopping, 13, false);
  await addExpense(db, 'Monoprix', 120, food, 16, true);
  await addExpense(db, 'Rent', 2500, bills, today().day - 1, true);

  await addRecurring(db, 'Rent', 2500, bills, true, nextDayOfMonth(1));
  await addRecurring(db, 'Internet', 150, bills, true, nextDayOfMonth(5));
  await addRecurring(db, 'Phone bill', 150, bills, true, nextDayOfMonth(10));
  await addRecurring(
    db,
    'Netflix',
    39,
    entertainment,
    true,
    nextDayOfMonth(12),
  );
  await addRecurring(db, 'Metro pass', 30, transport, false, daysAgo(-3));
}
