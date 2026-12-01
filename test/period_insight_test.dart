import 'package:flutter_test/flutter_test.dart';
import 'package:spendwise/models/category.dart';
import 'package:spendwise/models/period_insight.dart';
import 'package:spendwise/models/transaction.dart';

void main() {
  const food = Category(
    id: 1,
    name: 'Food',
    iconName: 'food',
    colorValue: 0xFFF97316,
  );
  const shopping = Category(
    id: 2,
    name: 'Shopping',
    iconName: 'shopping',
    colorValue: 0xFFA855F7,
  );
  final today = DateTime(2026, 12, 10);

  Transaction spend(
    double amount,
    Category category,
    DateTime date, {
    bool needed = true,
  }) {
    return Transaction(
      title: 'Test',
      amount: amount,
      category: category,
      date: date,
      isNeeded: needed,
    );
  }

  final transactions = [
    spend(100, food, DateTime(2026, 12, 10)),
    spend(50, shopping, DateTime(2026, 12, 8), needed: false),
    spend(30, food, DateTime(2026, 12, 1)),
    spend(200, food, DateTime(2026, 11, 20)),
  ];

  test('month insight totals only the current month', () {
    final month = PeriodInsight.month(transactions, today);
    expect(month.total, 180);
    expect(month.previousTotal, 200);
    expect(month.needed, 130);
    expect(month.notNeeded, 50);
    expect(month.topNotNeeded, shopping);
    expect(month.byCategory.keys.first, food);
    expect(month.trendText, '10% vs November');
    expect(month.barValues, [30, 150, 0, 0, 0]);
  });

  test('week insight covers the last seven days', () {
    final week = PeriodInsight.week(transactions, today);
    expect(week.total, 150);
    expect(week.barValues.last, 100);
    expect(week.periodLabel, 'Dec 4 – Dec 10');
  });
}
