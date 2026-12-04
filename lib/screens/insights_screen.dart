import 'package:flutter/material.dart';

import '../models/category.dart';
import '../models/expense.dart';
import '../theme.dart';
import '../utils/formatters.dart';
import '../utils/spending.dart';
import '../widgets/progress_bar.dart';
import '../widgets/spending_bars.dart';

class InsightsScreen extends StatelessWidget {
  final List<Expense> expenses;
  final List<Category> categories;

  const InsightsScreen({
    super.key,
    required this.expenses,
    required this.categories,
  });

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Column(
        children: [
          const TabBar(
            tabs: [
              Tab(text: 'Week'),
              Tab(text: 'Month'),
            ],
          ),
          Expanded(
            child: TabBarView(
              children: [
                PeriodView(
                  isWeek: true,
                  expenses: expenses,
                  categories: categories,
                ),
                PeriodView(
                  isWeek: false,
                  expenses: expenses,
                  categories: categories,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class PeriodView extends StatelessWidget {
  final bool isWeek;
  final List<Expense> expenses;
  final List<Category> categories;

  const PeriodView({
    super.key,
    required this.isWeek,
    required this.expenses,
    required this.categories,
  });

  Widget buildCard(String title, Widget child) {
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              child,
            ],
          ),
        ),
      ),
    );
  }

  Widget buildCategoryList(List<CategoryTotal> totals, double total) {
    if (totals.isEmpty) {
      return const Text('No spending in this period yet');
    }

    List<Widget> rows = [];
    for (CategoryTotal item in totals) {
      rows.add(
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Column(
            children: [
              Row(
                children: [
                  Icon(Icons.circle, size: 12, color: item.category.color),
                  const SizedBox(width: 8),
                  Expanded(child: Text(item.category.name)),
                  Text(formatQar(item.amount)),
                ],
              ),
              const SizedBox(height: 6),
              ProgressBar(
                value: item.amount / total,
                color: item.category.color,
              ),
            ],
          ),
        ),
      );
    }
    return Column(children: rows);
  }

  @override
  Widget build(BuildContext context) {
    DateTime now = today();
    DateTime start;
    DateTime end;
    DateTime previousStart;
    String title;
    String dateRange;
    String compareLabel;
    String barsTitle;
    List<String> barLabels = [];
    List<double> barValues = [];

    if (isWeek) {
      start = DateTime(now.year, now.month, now.day - 6);
      end = DateTime(now.year, now.month, now.day + 1);
      previousStart = DateTime(start.year, start.month, start.day - 7);
      title = 'Spent this week';
      dateRange = '${shortDate(start)} - ${shortDate(now)}';
      compareLabel = 'last week';
      barsTitle = 'Daily spending';
    } else {
      start = DateTime(now.year, now.month, 1);
      end = DateTime(now.year, now.month + 1, 1);
      previousStart = DateTime(now.year, now.month - 1, 1);
      title = 'Spent this month';
      dateRange = '${monthNames[now.month - 1]} ${now.year}';
      compareLabel = monthNames[previousStart.month - 1];
      barsTitle = 'Weekly spending';
    }

    List<Expense> current = expensesBetween(expenses, start, end);
    double total = totalOf(current);
    double previousTotal = totalOf(
      expensesBetween(expenses, previousStart, start),
    );

    if (isWeek) {
      for (int i = 0; i < 7; i++) {
        DateTime day = DateTime(start.year, start.month, start.day + i);
        DateTime nextDay = DateTime(day.year, day.month, day.day + 1);
        barLabels.add(dayNames[day.weekday - 1]);
        barValues.add(totalOf(expensesBetween(current, day, nextDay)));
      }
    } else {
      for (int week = 0; week < 5; week++) {
        DateTime weekStart = DateTime(now.year, now.month, 1 + week * 7);
        DateTime weekEnd = DateTime(now.year, now.month, 8 + week * 7);
        barLabels.add('W${week + 1}');
        barValues.add(totalOf(expensesBetween(current, weekStart, weekEnd)));
      }
    }

    bool isUp = total > previousTotal;
    Color trendColor = isUp ? AppColors.danger : AppColors.success;
    String trendText = 'No data for $compareLabel';
    if (previousTotal > 0) {
      double change = (total - previousTotal) / previousTotal * 100;
      trendText = '${change.abs().round()}% vs $compareLabel';
    }

    List<Expense> notNeeded = notNeededExpenses(current);
    double notNeededTotal = totalOf(notNeeded);
    double neededTotal = total - notNeededTotal;
    List<CategoryTotal> notNeededTotals = categoryTotals(notNeeded, categories);
    String topNotNeeded = 'No not-needed spending in this period';
    if (notNeededTotals.isNotEmpty) {
      topNotNeeded =
          'Most not-needed spending: ${notNeededTotals[0].category.name}';
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: ListTile(
            title: Text(title),
            subtitle: Text(dateRange),
            trailing: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  formatQar(total),
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      isUp ? Icons.trending_up : Icons.trending_down,
                      size: 16,
                      color: trendColor,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      trendText,
                      style: TextStyle(fontSize: 12, color: trendColor),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        buildCard(
          'By category',
          buildCategoryList(categoryTotals(current, categories), total),
        ),
        buildCard(
          barsTitle,
          SpendingBars(labels: barLabels, values: barValues),
        ),
        buildCard(
          'Needed vs not needed',
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ProgressBar(
                value: total == 0 ? 0 : neededTotal / total,
                color: AppColors.primary,
                backgroundColor: total == 0
                    ? AppColors.track
                    : AppColors.warning,
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Needed ${formatQar(neededTotal)}'),
                  Text(
                    'Not needed ${formatQar(notNeededTotal)}',
                    style: const TextStyle(color: AppColors.warningText),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(topNotNeeded, style: const TextStyle(fontSize: 12)),
            ],
          ),
        ),
      ],
    );
  }
}
