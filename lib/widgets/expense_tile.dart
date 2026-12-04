import 'package:flutter/material.dart';

import '../models/expense.dart';
import '../theme.dart';
import '../utils/formatters.dart';
import 'category_avatar.dart';

class ExpenseTile extends StatelessWidget {
  final Expense expense;
  final bool showDay;
  final Function() onTap;

  const ExpenseTile({
    super.key,
    required this.expense,
    required this.onTap,
    this.showDay = false,
  });

  @override
  Widget build(BuildContext context) {
    String subtitle = expense.category.name;
    if (showDay) {
      subtitle = '$subtitle · ${dayLabel(expense.date)}';
    }

    List<Widget> trailing = [
      Text(
        formatQar(expense.amount),
        style: const TextStyle(fontWeight: FontWeight.bold),
      ),
    ];
    if (!expense.isNeeded) {
      trailing.add(
        const Text(
          'Not needed',
          style: TextStyle(fontSize: 12, color: AppColors.warningText),
        ),
      );
    }

    return ListTile(
      leading: CategoryAvatar(category: expense.category),
      title: Text(expense.title),
      subtitle: Text(subtitle),
      trailing: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: trailing,
      ),
      onTap: onTap,
    );
  }
}
