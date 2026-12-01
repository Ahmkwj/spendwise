import 'package:flutter/material.dart';

import '../models/transaction.dart';
import '../repositories/category_repository.dart';
import '../repositories/transaction_repository.dart';
import '../widgets/sheet_layout.dart';
import '../widgets/transaction_form.dart';

Future<bool> showTransactionSheet(
  BuildContext context, {
  Transaction? transaction,
}) async {
  final categories = await CategoryRepository().getAll();
  if (!context.mounted) return false;
  final repository = TransactionRepository();
  final changed = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (sheetContext) => SheetLayout(
      title: transaction == null ? 'Add transaction' : 'Edit transaction',
      children: [
        TransactionForm(
          categories: categories,
          transaction: transaction,
          onSave: (updated) async {
            await repository.save(updated);
            if (sheetContext.mounted) Navigator.pop(sheetContext, true);
          },
          onDelete: transaction == null
              ? null
              : () async {
                  await repository.delete(transaction);
                  if (sheetContext.mounted) Navigator.pop(sheetContext, true);
                },
        ),
      ],
    ),
  );
  return changed ?? false;
}
