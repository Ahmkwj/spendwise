import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/budget.dart';
import '../models/period_insight.dart';
import '../repositories/budget_repository.dart';
import '../repositories/settings_repository.dart';
import '../repositories/transaction_repository.dart';
import '../utils/formatters.dart';
import '../widgets/budget_card.dart';
import '../widgets/section_header.dart';
import '../widgets/summary_card.dart';
import 'budget_sheet.dart';

class BudgetsScreen extends StatefulWidget {
  const BudgetsScreen({super.key});

  @override
  State<BudgetsScreen> createState() => _BudgetsScreenState();
}

class _BudgetsScreenState extends State<BudgetsScreen> {
  bool _isLoading = true;
  List<Budget> _budgets = [];
  late PeriodInsight _month;
  double _monthlyBudget = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final budgets = await BudgetRepository().getAll();
    final transactions = await TransactionRepository().getAll();
    final monthlyBudget = await SettingsRepository().getMonthlyBudget();
    if (!mounted) return;
    setState(() {
      _budgets = budgets;
      _month = PeriodInsight.month(transactions, today());
      _monthlyBudget = monthlyBudget;
      _isLoading = false;
    });
  }

  double _spentFor(Budget budget) => _month.byCategory[budget.category] ?? 0;

  Future<void> _openSheet({Budget? budget}) async {
    final spent = budget == null ? 0.0 : _spentFor(budget);
    if (await showBudgetSheet(context, budget: budget, spent: spent)) _load();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) return const Center(child: CircularProgressIndicator());
    final now = today();
    final monthName = DateFormat('MMMM').format(now);
    final daysLeft = DateTime(now.year, now.month + 1, 0).day - now.day;
    final left = _monthlyBudget - _month.total;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        SummaryCard(
          label: '$monthName budget',
          spent: _month.total,
          budget: _monthlyBudget,
          footerStart: left >= 0
              ? '${formatQar(left)} left'
              : '${formatQar(-left)} over',
          footerEnd: '$daysLeft days left in $monthName',
        ),
        SectionHeader(
          title: 'Category budgets',
          actionLabel: 'Add budget',
          onAction: () => _openSheet(),
        ),
        if (_budgets.isEmpty)
          const ListTile(title: Text('No category budgets yet')),
        for (final budget in _budgets)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: BudgetCard(
              budget: budget,
              spent: _spentFor(budget),
              onTap: () => _openSheet(budget: budget),
            ),
          ),
      ],
    );
  }
}
