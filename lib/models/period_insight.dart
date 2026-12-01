import 'package:intl/intl.dart';

import 'category.dart';
import 'transaction.dart';

class PeriodInsight {
  final String periodLabel;
  final String totalLabel;
  final String comparisonLabel;
  final double total;
  final double previousTotal;
  final Map<Category, double> byCategory;
  final String barsTitle;
  final List<String> barLabels;
  final List<double> barValues;
  final double needed;
  final double notNeeded;
  final Category? topNotNeeded;

  const PeriodInsight({
    required this.periodLabel,
    required this.totalLabel,
    required this.comparisonLabel,
    required this.total,
    required this.previousTotal,
    required this.byCategory,
    required this.barsTitle,
    required this.barLabels,
    required this.barValues,
    required this.needed,
    required this.notNeeded,
    required this.topNotNeeded,
  });

  factory PeriodInsight.week(List<Transaction> transactions, DateTime today) {
    final start = DateTime(today.year, today.month, today.day - 6);
    final end = DateTime(today.year, today.month, today.day + 1);
    final previousStart = DateTime(start.year, start.month, start.day - 7);
    final current = _between(transactions, start, end);
    final days = [
      for (var i = 0; i < 7; i++)
        DateTime(start.year, start.month, start.day + i),
    ];
    return PeriodInsight._build(
      current: current,
      previous: _between(transactions, previousStart, start),
      periodLabel:
          '${DateFormat('MMM d').format(start)} – ${DateFormat('MMM d').format(today)}',
      totalLabel: 'Spent this week',
      comparisonLabel: 'last week',
      barsTitle: 'Daily spending',
      barLabels: [for (final day in days) DateFormat('EEE').format(day)],
      barValues: [
        for (final day in days)
          _sum(
            current.where(
              (t) => t.date.day == day.day && t.date.month == day.month,
            ),
          ),
      ],
    );
  }

  factory PeriodInsight.month(List<Transaction> transactions, DateTime today) {
    final start = DateTime(today.year, today.month, 1);
    final end = DateTime(today.year, today.month + 1, 1);
    final previousStart = DateTime(today.year, today.month - 1, 1);
    final current = _between(transactions, start, end);
    return PeriodInsight._build(
      current: current,
      previous: _between(transactions, previousStart, start),
      periodLabel: DateFormat('MMMM y').format(start),
      totalLabel: 'Spent this month',
      comparisonLabel: DateFormat('MMMM').format(previousStart),
      barsTitle: 'Weekly spending',
      barLabels: const ['W1', 'W2', 'W3', 'W4', 'W5'],
      barValues: [
        for (var week = 0; week < 5; week++)
          _sum(current.where((t) => (t.date.day - 1) ~/ 7 == week)),
      ],
    );
  }

  factory PeriodInsight._build({
    required List<Transaction> current,
    required List<Transaction> previous,
    required String periodLabel,
    required String totalLabel,
    required String comparisonLabel,
    required String barsTitle,
    required List<String> barLabels,
    required List<double> barValues,
  }) {
    final notNeeded = current.where((t) => !t.isNeeded).toList();
    final notNeededByCategory = _byCategory(notNeeded);
    return PeriodInsight(
      periodLabel: periodLabel,
      totalLabel: totalLabel,
      comparisonLabel: comparisonLabel,
      total: _sum(current),
      previousTotal: _sum(previous),
      byCategory: _byCategory(current),
      barsTitle: barsTitle,
      barLabels: barLabels,
      barValues: barValues,
      needed: _sum(current.where((t) => t.isNeeded)),
      notNeeded: _sum(notNeeded),
      topNotNeeded: notNeededByCategory.keys.firstOrNull,
    );
  }

  bool get isUp => total > previousTotal;

  String get trendText {
    if (previousTotal == 0) return 'No data for $comparisonLabel';
    final change = (total - previousTotal) / previousTotal * 100;
    return '${change.abs().round()}% vs $comparisonLabel';
  }

  static List<Transaction> _between(
    List<Transaction> transactions,
    DateTime start,
    DateTime end,
  ) {
    return transactions
        .where((t) => !t.date.isBefore(start) && t.date.isBefore(end))
        .toList();
  }

  static double _sum(Iterable<Transaction> transactions) {
    return transactions.fold(0, (total, t) => total + t.amount);
  }

  static Map<Category, double> _byCategory(List<Transaction> transactions) {
    final totals = <Category, double>{};
    for (final transaction in transactions) {
      totals[transaction.category] =
          (totals[transaction.category] ?? 0) + transaction.amount;
    }
    final sorted = totals.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return Map.fromEntries(sorted);
  }
}
