import 'package:flutter/material.dart';

import '../database/database_helper.dart';
import '../models/category.dart';
import '../models/expense.dart';
import '../utils/formatters.dart';
import '../widgets/confirm_dialog.dart';
import 'category_form_screen.dart';

class ExpenseFormScreen extends StatefulWidget {
  final List<Category> categories;
  final Expense? expense;

  const ExpenseFormScreen({super.key, required this.categories, this.expense});

  @override
  State<ExpenseFormScreen> createState() => _ExpenseFormScreenState();
}

class _ExpenseFormScreenState extends State<ExpenseFormScreen> {
  final amountController = TextEditingController();

  final descriptionController = TextEditingController();

  List<Category> categories = [];

  int categoryId = 0;

  DateTime date = today();

  bool isNeeded = true;

  @override
  void initState() {
    super.initState();

    for (Category category in widget.categories) {
      categories.add(category);
    }
    categoryId = categories[0].id!;

    if (widget.expense != null) {
      Expense expense = widget.expense!;
      amountController.text = formatNumber(expense.amount);
      descriptionController.text = expense.title;
      categoryId = expense.category.id!;
      date = expense.date;
      isNeeded = expense.isNeeded;
    }
  }

  @override
  void dispose() {
    amountController.dispose();

    descriptionController.dispose();

    super.dispose();
  }

  void showMessage(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  List<DropdownMenuItem<int>> categoryItems() {
    List<DropdownMenuItem<int>> items = [];
    for (Category category in categories) {
      items.add(
        DropdownMenuItem(value: category.id, child: Text(category.name)),
      );
    }
    return items;
  }

  Future<void> addCategory() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const CategoryFormScreen()),
    );

    if (result != null) {
      setState(() {
        categories.add(result);
        categoryId = result.id;
      });
    }
  }

  Future<void> pickDate() async {
    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: date,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );

    if (picked != null) {
      setState(() {
        date = picked;
      });
    }
  }

  Future<void> saveExpense() async {
    double? amount = double.tryParse(amountController.text.trim());

    if (amount == null || amount <= 0) {
      showMessage('Enter an amount greater than 0');
      return;
    }

    Category category = findCategory(categories, categoryId);

    String title = descriptionController.text.trim();
    if (title.isEmpty) {
      title = category.name;
    }

    Expense expense = Expense(
      title: title,
      amount: amount,
      category: category,
      date: date,
      isNeeded: isNeeded,
    );

    if (widget.expense == null) {
      await DatabaseHelper.instance.insertExpense(expense);
    } else {
      await DatabaseHelper.instance.updateExpense(widget.expense!.id!, expense);
    }

    if (!mounted) return;

    showMessage(widget.expense == null ? 'Transaction added' : 'Changes saved');

    Navigator.pop(context);
  }

  Future<void> deleteExpense() async {
    bool confirm = await showConfirmDialog(
      context,
      'Delete transaction',
      'Are you sure you want to delete this transaction?',
      'Delete',
    );

    if (!confirm) return;

    await DatabaseHelper.instance.deleteExpense(widget.expense!.id!);

    if (!mounted) return;

    showMessage('Transaction deleted');

    Navigator.pop(context);
  }

  Widget buildButtons() {
    Widget saveButton = ElevatedButton(
      onPressed: saveExpense,
      child: const Text('Save'),
    );

    if (widget.expense == null) {
      return saveButton;
    }

    return Row(
      children: [
        Expanded(child: saveButton),
        const SizedBox(width: 12),
        Expanded(
          child: OutlinedButton(
            onPressed: deleteExpense,
            child: const Text('Delete'),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.expense == null ? 'Add transaction' : 'Edit transaction',
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            controller: amountController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(
              labelText: 'Amount',
              prefixText: 'QAR ',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          const Text('Category', style: TextStyle(fontWeight: FontWeight.bold)),
          Row(
            children: [
              Expanded(
                child: DropdownButton<int>(
                  value: categoryId,
                  isExpanded: true,
                  items: categoryItems(),
                  onChanged: (value) {
                    setState(() {
                      categoryId = value!;
                    });
                  },
                ),
              ),
              const SizedBox(width: 8),
              TextButton(
                onPressed: addCategory,
                child: const Text('New category'),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Card(
            child: ListTile(
              leading: const Icon(Icons.calendar_today),
              title: const Text('Date'),
              subtitle: Text('${dayLabel(date)} (${fullDate(date)})'),
              trailing: const Icon(Icons.edit),
              onTap: pickDate,
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: descriptionController,
            decoration: const InputDecoration(
              labelText: 'Description (optional)',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 8),
          SwitchListTile(
            title: const Text('Was this needed?'),
            subtitle: Text(isNeeded ? 'Needed' : 'Not needed'),
            value: isNeeded,
            onChanged: (value) {
              setState(() {
                isNeeded = value;
              });
            },
          ),
          const SizedBox(height: 16),
          buildButtons(),
        ],
      ),
    );
  }
}
