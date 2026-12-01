import 'package:flutter/material.dart';

import '../models/budget.dart';
import '../models/category.dart';
import '../repositories/budget_repository.dart';
import '../repositories/category_repository.dart';
import '../theme.dart';
import '../utils/formatters.dart';
import '../widgets/form_fields.dart';
import '../widgets/sheet_layout.dart';

Future<bool> showBudgetSheet(
  BuildContext context, {
  Budget? budget,
  double spent = 0,
}) async {
  final categories = await CategoryRepository().getAll();
  final budgets = await BudgetRepository().getAll();
  final usedCategories = budgets
      .where((b) => b.id != budget?.id)
      .map((b) => b.category);
  final available = categories
      .where((category) => !usedCategories.contains(category))
      .toList();
  if (!context.mounted) return false;
  if (available.isEmpty) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Every category already has a budget')),
    );
    return false;
  }
  final changed = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (context) =>
        _BudgetSheet(categories: available, budget: budget, spent: spent),
  );
  return changed ?? false;
}

class _BudgetSheet extends StatefulWidget {
  final List<Category> categories;
  final Budget? budget;
  final double spent;

  const _BudgetSheet({
    required this.categories,
    this.budget,
    required this.spent,
  });

  @override
  State<_BudgetSheet> createState() => _BudgetSheetState();
}

class _BudgetSheetState extends State<_BudgetSheet> {
  final _formKey = GlobalKey<FormState>();
  final _repository = BudgetRepository();
  late final _limitController = TextEditingController(
    text: widget.budget == null
        ? ''
        : formatNumber(widget.budget!.monthlyLimit, cents: true),
  );
  late Category? _category = widget.budget?.category;

  @override
  void dispose() {
    _limitController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    await _repository.save(
      Budget(
        id: widget.budget?.id,
        category: _category!,
        monthlyLimit: parseAmount(_limitController.text)!,
      ),
    );
    if (mounted) Navigator.pop(context, true);
  }

  Future<void> _remove() async {
    await _repository.delete(widget.budget!);
    if (mounted) Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: SheetLayout(
        title: widget.budget == null ? 'Add budget' : 'Edit budget',
        children: [
          CategoryDropdown(
            categories: widget.categories,
            value: _category,
            onChanged: (category) => setState(() => _category = category),
          ),
          AmountField(controller: _limitController, label: 'Monthly limit'),
          if (widget.budget != null)
            Text(
              'You’ve spent ${formatQar(widget.spent)} of this budget so far this month.',
            ),
          FilledButton(onPressed: _save, child: const Text('Save budget')),
          if (widget.budget != null)
            TextButton(
              onPressed: _remove,
              style: TextButton.styleFrom(foregroundColor: AppColors.danger),
              child: const Text('Remove budget'),
            ),
        ],
      ),
    );
  }
}
