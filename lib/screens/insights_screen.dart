import 'package:flutter/material.dart';

import '../models/period_insight.dart';
import '../repositories/transaction_repository.dart';
import '../theme.dart';
import '../utils/formatters.dart';
import '../widgets/category_chart.dart';
import '../widgets/spending_bar_chart.dart';

class InsightsScreen extends StatefulWidget {
  const InsightsScreen({super.key});

  @override
  State<InsightsScreen> createState() => _InsightsScreenState();
}

class _InsightsScreenState extends State<InsightsScreen> {
  bool _isLoading = true;
  late PeriodInsight _week;
  late PeriodInsight _month;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final transactions = await TransactionRepository().getAll();
    if (!mounted) return;
    setState(() {
      _week = PeriodInsight.week(transactions, today());
      _month = PeriodInsight.month(transactions, today());
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) return const Center(child: CircularProgressIndicator());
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
                _PeriodView(insight: _week),
                _PeriodView(insight: _month),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PeriodView extends StatelessWidget {
  final PeriodInsight insight;

  const _PeriodView({required this.insight});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final trendColor = insight.isUp ? AppColors.danger : AppColors.success;
    final topNotNeeded = insight.topNotNeeded;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card.outlined(
          child: ListTile(
            title: Text(insight.totalLabel),
            subtitle: Text(insight.periodLabel),
            trailing: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(formatQar(insight.total), style: textTheme.titleMedium),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: 4,
                  children: [
                    Icon(
                      insight.isUp ? Icons.trending_up : Icons.trending_down,
                      size: 16,
                      color: trendColor,
                    ),
                    Text(
                      insight.trendText,
                      style: textTheme.bodySmall?.copyWith(color: trendColor),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        _ChartCard(
          title: 'By category',
          child: insight.byCategory.isEmpty
              ? const Text('No spending in this period yet')
              : CategoryChart(amounts: insight.byCategory),
        ),
        _ChartCard(
          title: insight.barsTitle,
          child: SpendingBarChart(
            labels: insight.barLabels,
            values: insight.barValues,
          ),
        ),
        _ChartCard(
          title: 'Needed vs not needed',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 8,
            children: [
              LinearProgressIndicator(
                value: insight.total == 0 ? 0 : insight.needed / insight.total,
                minHeight: 10,
                borderRadius: BorderRadius.circular(5),
                color: AppColors.primary,
                backgroundColor: insight.total == 0 ? null : AppColors.warning,
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Needed ${formatQar(insight.needed)}'),
                  Text(
                    'Not needed ${formatQar(insight.notNeeded)}',
                    style: const TextStyle(color: AppColors.warningText),
                  ),
                ],
              ),
              Text(
                topNotNeeded == null
                    ? 'No not-needed spending in this period'
                    : 'Most not-needed spending: ${topNotNeeded.name}',
                style: textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ChartCard extends StatelessWidget {
  final String title;
  final Widget child;

  const _ChartCard({required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Card.outlined(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 16,
            children: [
              Text(title, style: Theme.of(context).textTheme.titleMedium),
              child,
            ],
          ),
        ),
      ),
    );
  }
}
