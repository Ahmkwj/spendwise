import 'package:flutter_test/flutter_test.dart';
import 'package:spendwise/models/category.dart';
import 'package:spendwise/models/expense.dart';
import 'package:spendwise/utils/spending.dart';

void main() {
  Category food = Category(id: 1, name: 'Food', iconIndex: 0, colorIndex: 0);
  Category shopping = Category(
    id: 2,
    name: 'Shopping',
    iconIndex: 1,
    colorIndex: 1,
  );
  DateTime today = DateTime(2026, 12, 10);

  Expense spend(double amount, Category category, DateTime date, bool needed) {
    return Expense(
      title: 'Test',
      amount: amount,
      category: category,
      date: date,
      isNeeded: needed,
    );
  }

  List<Expense> expenses = [
    spend(100, food, DateTime(2026, 12, 10), true),
    spend(50, shopping, DateTime(2026, 12, 8), false),
    spend(30, food, DateTime(2026, 12, 1), true),
    spend(200, food, DateTime(2026, 11, 20), true),
  ];

  test('this month only counts the current month', () {
    List<Expense> month = expensesThisMonth(expenses, today);
    expect(totalOf(month), 180);
    expect(totalOf(notNeededExpenses(month)), 50);
  });

  test('category totals are sorted from highest to lowest', () {
    List<CategoryTotal> totals = categoryTotals(
      expensesThisMonth(expenses, today),
      [shopping, food],
    );
    expect(totals[0].category.name, 'Food');
    expect(totals[0].amount, 130);
    expect(totals[1].amount, 50);
  });

  test('expensesBetween includes the start and excludes the end', () {
    List<Expense> week = expensesBetween(
      expenses,
      DateTime(2026, 12, 4),
      DateTime(2026, 12, 11),
    );
    expect(totalOf(week), 150);
  });
}
