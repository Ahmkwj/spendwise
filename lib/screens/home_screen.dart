import 'package:flutter/material.dart';

import '../models/category.dart';
import '../models/expense.dart';
import '../theme.dart';
import '../utils/formatters.dart';
import '../utils/spending.dart';
import '../widgets/category_avatar.dart';
import '../widgets/expense_tile.dart';
import '../widgets/section_header.dart';
import '../widgets/summary_card.dart';
import 'expense_form_screen.dart';

class HomeScreen extends StatelessWidget {
  final List<Expense> expenses;
  final List<Category> categories;
  final double monthlyBudget;
  final Function(int) onOpenTab;
  final Function() onChanged;

  const HomeScreen({
    super.key,
    required this.expenses,
    required this.categories,
    required this.monthlyBudget,
    required this.onOpenTab,
    required this.onChanged,
  });

  Future<void> editExpense(BuildContext context, Expense expense) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) =>
            ExpenseFormScreen(categories: categories, expense: expense),
      ),
    );

    onChanged();
  }

  String spendingCheck(List<Expense> monthExpenses) {
    List<Expense> notNeeded = notNeededExpenses(monthExpenses);
    List<CategoryTotal> totals = categoryTotals(notNeeded, categories);

    if (totals.isEmpty) {
      return 'Everything you spent this month was marked as needed.';
    }
    return '${formatQar(totalOf(notNeeded))} of this month\'s spending was marked not needed, mostly ${totals[0].category.name}.';
  }

  List<Widget> buildTopCategories(List<Expense> monthExpenses) {
    List<CategoryTotal> totals = categoryTotals(monthExpenses, categories);
    List<Widget> rows = [];

    if (totals.isEmpty) {
      rows.add(const ListTile(title: Text('No spending this month yet')));
    }

    for (int i = 0; i < totals.length && i < 3; i++) {
      rows.add(
        ListTile(
          leading: CategoryAvatar(category: totals[i].category),
          title: Text(totals[i].category.name),
          trailing: Text(
            formatQar(totals[i].amount),
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
      );
    }
    return rows;
  }

  List<Widget> buildRecent(BuildContext context) {
    List<Widget> rows = [];

    if (expenses.isEmpty) {
      rows.add(const ListTile(title: Text('No transactions yet')));
    }

    for (int i = 0; i < expenses.length && i < 3; i++) {
      Expense expense = expenses[i];
      rows.add(
        ExpenseTile(
          expense: expense,
          showDay: true,
          onTap: () {
            editExpense(context, expense);
          },
        ),
      );
    }
    return rows;
  }

  @override
  Widget build(BuildContext context) {
    List<Expense> monthExpenses = expensesThisMonth(expenses, today());
    double spent = totalOf(monthExpenses);
    double left = monthlyBudget - spent;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 88),
      children: [
        SummaryCard(
          label: 'Spent this month',
          spent: spent,
          budget: monthlyBudget,
          footerStart: 'Budget ${formatQar(monthlyBudget)}',
          footerEnd: left >= 0
              ? '${formatQar(left)} left'
              : '${formatQar(-left)} over',
        ),
        const SizedBox(height: 12),
        Card(
          color: AppColors.warningContainer,
          child: ListTile(
            leading: const Icon(Icons.lightbulb, color: AppColors.warning),
            title: const Text('Spending check'),
            subtitle: Text(spendingCheck(monthExpenses)),
          ),
        ),
        SectionHeader(
          title: 'Top categories',
          actionLabel: 'See insights',
          onAction: () {
            onOpenTab(3);
          },
        ),
        Card(child: Column(children: buildTopCategories(monthExpenses))),
        SectionHeader(
          title: 'Recent transactions',
          actionLabel: 'See all',
          onAction: () {
            onOpenTab(1);
          },
        ),
        Card(child: Column(children: buildRecent(context))),
      ],
    );
  }
}
