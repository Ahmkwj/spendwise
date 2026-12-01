import 'package:flutter/material.dart';

import '../models/period_insight.dart';
import '../models/transaction.dart';
import '../repositories/settings_repository.dart';
import '../repositories/transaction_repository.dart';
import '../theme.dart';
import '../utils/formatters.dart';
import '../widgets/category_avatar.dart';
import '../widgets/section_header.dart';
import '../widgets/summary_card.dart';
import '../widgets/transaction_tile.dart';
import 'transaction_sheet.dart';

class HomeScreen extends StatefulWidget {
  final ValueChanged<int> onOpenTab;

  const HomeScreen({super.key, required this.onOpenTab});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _isLoading = true;
  List<Transaction> _transactions = [];
  late PeriodInsight _month;
  double _monthlyBudget = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final transactions = await TransactionRepository().getAll();
    final monthlyBudget = await SettingsRepository().getMonthlyBudget();
    if (!mounted) return;
    setState(() {
      _transactions = transactions;
      _month = PeriodInsight.month(transactions, today());
      _monthlyBudget = monthlyBudget;
      _isLoading = false;
    });
  }

  Future<void> _editTransaction(Transaction transaction) async {
    if (await showTransactionSheet(context, transaction: transaction)) _load();
  }

  String get _spendingCheck {
    final topCategory = _month.topNotNeeded;
    if (topCategory == null) {
      return 'Everything you spent this month was marked as needed.';
    }
    return '${formatQar(_month.notNeeded)} of this month’s spending was marked not needed, mostly ${topCategory.name}.';
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) return const Center(child: CircularProgressIndicator());
    final left = _monthlyBudget - _month.total;
    final topCategories = _month.byCategory.entries.take(3);
    final recent = _transactions.take(3);
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 88),
      children: [
        SummaryCard(
          label: 'Spent this month',
          spent: _month.total,
          budget: _monthlyBudget,
          footerStart: 'Budget ${formatQar(_monthlyBudget)}',
          footerEnd: left >= 0
              ? '${formatQar(left)} left'
              : '${formatQar(-left)} over',
          onTap: () => widget.onOpenTab(2),
        ),
        const SizedBox(height: 12),
        Card.filled(
          color: AppColors.warningContainer,
          child: ListTile(
            leading: const Icon(Icons.lightbulb, color: AppColors.warning),
            title: const Text('Spending check'),
            subtitle: Text(_spendingCheck),
          ),
        ),
        SectionHeader(
          title: 'Top categories',
          actionLabel: 'See insights',
          onAction: () => widget.onOpenTab(3),
        ),
        Card.outlined(
          child: Column(
            children: [
              if (topCategories.isEmpty)
                const ListTile(title: Text('No spending this month yet')),
              for (final entry in topCategories)
                ListTile(
                  leading: CategoryAvatar(category: entry.key),
                  title: Text(entry.key.name),
                  trailing: Text(
                    formatQar(entry.value),
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                ),
            ],
          ),
        ),
        SectionHeader(
          title: 'Recent transactions',
          actionLabel: 'See all',
          onAction: () => widget.onOpenTab(1),
        ),
        Card.outlined(
          child: Column(
            children: [
              if (recent.isEmpty)
                const ListTile(title: Text('No transactions yet')),
              for (final transaction in recent)
                TransactionTile(
                  transaction: transaction,
                  showDay: true,
                  onTap: () => _editTransaction(transaction),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
