import 'package:flutter/material.dart';

import '../database/database_helper.dart';
import '../models/budget.dart';
import '../models/category.dart';
import '../theme.dart';
import '../utils/formatters.dart';
import '../widgets/confirm_dialog.dart';

class BudgetFormScreen extends StatefulWidget {
  final List<Category> categories;
  final List<Budget> budgets;
  final Budget? budget;
  final double spent;

  const BudgetFormScreen({
    super.key,
    required this.categories,
    required this.budgets,
    this.budget,
    required this.spent,
  });

  @override
  State<BudgetFormScreen> createState() => _BudgetFormScreenState();
}

class _BudgetFormScreenState extends State<BudgetFormScreen> {
  final limitController = TextEditingController();

  int? categoryId;

  @override
  void initState() {
    super.initState();

    if (widget.budget != null) {
      categoryId = widget.budget!.category.id;
      limitController.text = formatNumber(widget.budget!.monthlyLimit);
    }
  }

  @override
  void dispose() {
    limitController.dispose();

    super.dispose();
  }

  void showMessage(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  bool hasBudget(Category category) {
    for (Budget budget in widget.budgets) {
      bool isCurrent = widget.budget != null && budget.id == widget.budget!.id;
      if (budget.category.id == category.id && !isCurrent) {
        return true;
      }
    }
    return false;
  }

  List<DropdownMenuItem<int>> categoryItems() {
    List<DropdownMenuItem<int>> items = [];
    for (Category category in widget.categories) {
      if (hasBudget(category)) {
        continue;
      }
      items.add(
        DropdownMenuItem(value: category.id, child: Text(category.name)),
      );
    }
    return items;
  }

  Future<void> saveBudget() async {
    if (categoryId == null) {
      showMessage('Choose a category');
      return;
    }

    double? limit = double.tryParse(limitController.text.trim());

    if (limit == null || limit <= 0) {
      showMessage('Enter an amount greater than 0');
      return;
    }

    Budget budget = Budget(
      category: findCategory(widget.categories, categoryId!),
      monthlyLimit: limit,
    );

    if (widget.budget == null) {
      await DatabaseHelper.instance.insertBudget(budget);
    } else {
      await DatabaseHelper.instance.updateBudget(widget.budget!.id!, budget);
    }

    if (!mounted) return;

    showMessage('Budget saved');

    Navigator.pop(context);
  }

  Future<void> removeBudget() async {
    bool confirm = await showConfirmDialog(
      context,
      'Remove budget',
      'Are you sure you want to remove this budget?',
      'Remove',
    );

    if (!confirm) return;

    await DatabaseHelper.instance.deleteBudget(widget.budget!.id!);

    if (!mounted) return;

    showMessage('Budget removed');

    Navigator.pop(context);
  }

  List<Widget> buildChildren() {
    List<Widget> children = [
      const Text('Category', style: TextStyle(fontWeight: FontWeight.bold)),
      DropdownButton<int>(
        value: categoryId,
        isExpanded: true,
        hint: const Text('Choose a category'),
        items: categoryItems(),
        onChanged: (value) {
          setState(() {
            categoryId = value;
          });
        },
      ),
      const SizedBox(height: 16),
      TextField(
        controller: limitController,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        decoration: const InputDecoration(
          labelText: 'Monthly limit',
          prefixText: 'QAR ',
          border: OutlineInputBorder(),
        ),
      ),
      const SizedBox(height: 16),
    ];

    if (widget.budget != null) {
      children.add(
        Text(
          'You\'ve spent ${formatQar(widget.spent)} of this budget so far this month.',
        ),
      );
      children.add(const SizedBox(height: 16));
    }

    children.add(
      ElevatedButton(onPressed: saveBudget, child: const Text('Save budget')),
    );

    if (widget.budget != null) {
      children.add(
        TextButton(
          onPressed: removeBudget,
          child: const Text(
            'Remove budget',
            style: TextStyle(color: AppColors.danger),
          ),
        ),
      );
    }

    return children;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.budget == null ? 'Add budget' : 'Edit budget'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: buildChildren(),
      ),
    );
  }
}
