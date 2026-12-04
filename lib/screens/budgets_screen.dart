import 'package:flutter/material.dart';

import '../models/budget.dart';
import '../models/category.dart';
import '../models/expense.dart';
import '../theme.dart';
import '../utils/formatters.dart';
import '../utils/spending.dart';
import '../widgets/category_avatar.dart';
import '../widgets/progress_bar.dart';
import '../widgets/section_header.dart';
import '../widgets/summary_card.dart';
import 'budget_form_screen.dart';

class BudgetsScreen extends StatelessWidget {
  final List<Expense> expenses;
  final List<Category> categories;
  final List<Budget> budgets;
  final double monthlyBudget;
  final Function() onChanged;

  const BudgetsScreen({
    super.key,
    required this.expenses,
    required this.categories,
    required this.budgets,
    required this.monthlyBudget,
    required this.onChanged,
  });

  Future<void> openForm(
    BuildContext context,
    Budget? budget,
    double spent,
  ) async {
    if (budget == null && budgets.length >= categories.length) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Every category already has a budget')),
      );
      return;
    }

    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => BudgetFormScreen(
          categories: categories,
          budgets: budgets,
          budget: budget,
          spent: spent,
        ),
      ),
    );

    onChanged();
  }

  Widget buildBudgetCard(BuildContext context, Budget budget, double spent) {
    double limit = budget.monthlyLimit;
    double usage = spent / limit;

    Color color = AppColors.primary;
    if (usage > 1) {
      color = AppColors.danger;
    } else if (usage >= 0.9) {
      color = AppColors.warning;
    }

    String detail = '${formatQar(limit - spent)} left';
    if (spent > limit) {
      detail = '${formatQar(spent - limit)} over budget';
    } else if (spent == limit) {
      detail = 'Fully used';
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(0, 4, 0, 16),
        child: Column(
          children: [
            ListTile(
              leading: CategoryAvatar(category: budget.category),
              title: Text(budget.category.name),
              subtitle: Text(detail),
              trailing: Text(
                '${formatNumber(spent)} / ${formatNumber(limit)}',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              onTap: () {
                openForm(context, budget, spent);
              },
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: ProgressBar(value: usage, color: color),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    DateTime now = today();
    String monthName = monthNames[now.month - 1];
    int daysInMonth = DateTime(now.year, now.month + 1, 0).day;
    int daysLeft = daysInMonth - now.day;

    List<Expense> monthExpenses = expensesThisMonth(expenses, now);
    double spent = totalOf(monthExpenses);
    double left = monthlyBudget - spent;

    List<Widget> children = [
      SummaryCard(
        label: '$monthName budget',
        spent: spent,
        budget: monthlyBudget,
        footerStart: left >= 0
            ? '${formatQar(left)} left'
            : '${formatQar(-left)} over',
        footerEnd: '$daysLeft days left in $monthName',
      ),
      SectionHeader(
        title: 'Category budgets',
        actionLabel: 'Add budget',
        onAction: () {
          openForm(context, null, 0);
        },
      ),
    ];

    if (budgets.isEmpty) {
      children.add(const ListTile(title: Text('No category budgets yet')));
    }

    for (Budget budget in budgets) {
      double categorySpent = totalForCategory(
        monthExpenses,
        budget.category.id!,
      );
      children.add(buildBudgetCard(context, budget, categorySpent));
      children.add(const SizedBox(height: 8));
    }

    return ListView(padding: const EdgeInsets.all(16), children: children);
  }
}
