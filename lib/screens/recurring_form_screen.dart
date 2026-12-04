import 'package:flutter/material.dart';

import '../database/database_helper.dart';
import '../models/category.dart';
import '../models/recurring_payment.dart';
import '../utils/formatters.dart';
import '../widgets/confirm_dialog.dart';

class RecurringFormScreen extends StatefulWidget {
  final List<Category> categories;
  final RecurringPayment? payment;

  const RecurringFormScreen({
    super.key,
    required this.categories,
    this.payment,
  });

  @override
  State<RecurringFormScreen> createState() => _RecurringFormScreenState();
}

class _RecurringFormScreenState extends State<RecurringFormScreen> {
  final amountController = TextEditingController();

  final nameController = TextEditingController();

  int categoryId = 0;

  bool isMonthly = true;

  DateTime startDate = today();

  @override
  void initState() {
    super.initState();

    categoryId = widget.categories[0].id!;

    if (widget.payment != null) {
      RecurringPayment payment = widget.payment!;
      amountController.text = formatNumber(payment.amount);
      nameController.text = payment.name;
      categoryId = payment.category.id!;
      isMonthly = payment.isMonthly;
      startDate = payment.nextDate;
    }
  }

  @override
  void dispose() {
    amountController.dispose();

    nameController.dispose();

    super.dispose();
  }

  void showMessage(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  List<DropdownMenuItem<int>> categoryItems() {
    List<DropdownMenuItem<int>> items = [];
    for (Category category in widget.categories) {
      items.add(
        DropdownMenuItem(value: category.id, child: Text(category.name)),
      );
    }
    return items;
  }

  Future<void> pickDate() async {
    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: startDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );

    if (picked != null) {
      setState(() {
        startDate = picked;
      });
    }
  }

  Future<void> savePayment() async {
    double? amount = double.tryParse(amountController.text.trim());

    if (amount == null || amount <= 0) {
      showMessage('Enter an amount greater than 0');
      return;
    }

    Category category = findCategory(widget.categories, categoryId);

    String name = nameController.text.trim();
    if (name.isEmpty) {
      name = category.name;
    }

    RecurringPayment payment = RecurringPayment(
      name: name,
      amount: amount,
      category: category,
      isMonthly: isMonthly,
      nextDate: startDate,
    );

    if (widget.payment == null) {
      await DatabaseHelper.instance.insertRecurringPayment(payment);
    } else {
      await DatabaseHelper.instance.updateRecurringPayment(
        widget.payment!.id!,
        payment,
      );
    }

    await DatabaseHelper.instance.addDuePayments();

    if (!mounted) return;

    showMessage('Recurring payment saved');

    Navigator.pop(context);
  }

  Future<void> deletePayment() async {
    bool confirm = await showConfirmDialog(
      context,
      'Delete recurring payment',
      'Are you sure you want to delete this recurring payment?',
      'Delete',
    );

    if (!confirm) return;

    await DatabaseHelper.instance.deleteRecurringPayment(widget.payment!.id!);

    if (!mounted) return;

    showMessage('Recurring payment deleted');

    Navigator.pop(context);
  }

  Widget buildButtons() {
    Widget saveButton = ElevatedButton(
      onPressed: savePayment,
      child: const Text('Save'),
    );

    if (widget.payment == null) {
      return saveButton;
    }

    return Row(
      children: [
        Expanded(child: saveButton),
        const SizedBox(width: 12),
        Expanded(
          child: OutlinedButton(
            onPressed: deletePayment,
            child: const Text('Delete'),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    String period = isMonthly ? 'month' : 'week';

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.payment == null ? 'New recurring' : 'Edit recurring',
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
          DropdownButton<int>(
            value: categoryId,
            isExpanded: true,
            items: categoryItems(),
            onChanged: (value) {
              setState(() {
                categoryId = value!;
              });
            },
          ),
          const SizedBox(height: 16),
          TextField(
            controller: nameController,
            decoration: const InputDecoration(
              labelText: 'Description (optional)',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          const Text('Repeats', style: TextStyle(fontWeight: FontWeight.bold)),
          DropdownButton<bool>(
            value: isMonthly,
            isExpanded: true,
            items: const [
              DropdownMenuItem(value: true, child: Text('Monthly')),
              DropdownMenuItem(value: false, child: Text('Weekly')),
            ],
            onChanged: (value) {
              setState(() {
                isMonthly = value!;
              });
            },
          ),
          const SizedBox(height: 8),
          Card(
            child: ListTile(
              leading: const Icon(Icons.calendar_today),
              title: const Text('Starts on'),
              subtitle: Text(fullDate(startDate)),
              trailing: const Icon(Icons.edit),
              onTap: pickDate,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'The first payment is added on ${shortDate(startDate)}, then every $period on the same day.',
            style: const TextStyle(fontSize: 12),
          ),
          const SizedBox(height: 16),
          buildButtons(),
        ],
      ),
    );
  }
}
