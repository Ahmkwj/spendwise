import 'package:flutter/material.dart';

import '../models/budget.dart';
import '../theme.dart';
import '../utils/formatters.dart';
import 'category_avatar.dart';

class BudgetCard extends StatelessWidget {
  final Budget budget;
  final double spent;
  final VoidCallback onTap;

  const BudgetCard({
    super.key,
    required this.budget,
    required this.spent,
    required this.onTap,
  });

  double get _usage => spent / budget.monthlyLimit;

  Color get _color {
    if (_usage > 1) return AppColors.danger;
    if (_usage >= 0.9) return AppColors.warning;
    return AppColors.primary;
  }

  String get _detail {
    final limit = budget.monthlyLimit;
    if (spent > limit) return '${formatQar(spent - limit)} over budget';
    if (spent == limit) return 'Fully used';
    return '${formatQar(limit - spent)} left';
  }

  @override
  Widget build(BuildContext context) {
    return Card.outlined(
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
          child: Column(
            children: [
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: CategoryAvatar(category: budget.category),
                title: Text(budget.category.name),
                subtitle: Text(_detail),
                trailing: Text(
                  '${formatNumber(spent)} / ${formatNumber(budget.monthlyLimit)}',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
              ),
              LinearProgressIndicator(
                value: _usage.clamp(0, 1),
                minHeight: 8,
                borderRadius: BorderRadius.circular(4),
                color: _color,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
