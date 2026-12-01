import 'package:flutter/material.dart';

import '../models/transaction.dart';
import '../theme.dart';
import '../utils/formatters.dart';
import 'category_avatar.dart';

class TransactionTile extends StatelessWidget {
  final Transaction transaction;
  final VoidCallback onTap;
  final bool showDay;
  final bool selected;

  const TransactionTile({
    super.key,
    required this.transaction,
    required this.onTap,
    this.showDay = false,
    this.selected = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final categoryName = transaction.category.name;
    return ListTile(
      leading: CategoryAvatar(category: transaction.category),
      title: Text(transaction.title),
      subtitle: Text(
        showDay
            ? '$categoryName · ${dayLabel(transaction.date)}'
            : categoryName,
      ),
      trailing: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            formatQar(transaction.amount, cents: true),
            style: theme.textTheme.titleSmall,
          ),
          if (!transaction.isNeeded)
            Text(
              'Not needed',
              style: theme.textTheme.labelSmall?.copyWith(
                color: AppColors.warningText,
              ),
            ),
        ],
      ),
      selected: selected,
      selectedTileColor: theme.colorScheme.primaryContainer,
      onTap: onTap,
    );
  }
}
