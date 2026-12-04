import 'package:flutter/material.dart';

import '../database/database_helper.dart';
import '../models/category.dart';
import '../models/recurring_payment.dart';
import '../utils/formatters.dart';
import '../widgets/category_avatar.dart';
import 'recurring_form_screen.dart';

class RecurringScreen extends StatefulWidget {
  const RecurringScreen({super.key});

  @override
  State<RecurringScreen> createState() => _RecurringScreenState();
}

class _RecurringScreenState extends State<RecurringScreen> {
  List<Category> categories = [];

  List<RecurringPayment> payments = [];

  @override
  void initState() {
    super.initState();

    loadPayments();
  }

  Future<void> loadPayments() async {
    List<Category> categoryData = await DatabaseHelper.instance.getCategories();

    List<RecurringPayment> paymentData = await DatabaseHelper.instance
        .getRecurringPayments(categoryData);

    if (!mounted) return;

    setState(() {
      categories = categoryData;
      payments = paymentData;
    });
  }

  Future<void> openForm(RecurringPayment? payment) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) =>
            RecurringFormScreen(categories: categories, payment: payment),
      ),
    );

    loadPayments();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Recurring')),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          openForm(null);
        },
        child: const Icon(Icons.add),
      ),
      body: Column(
        children: [
          const Padding(
            padding: EdgeInsets.all(16),
            child: Card(
              child: ListTile(
                leading: Icon(Icons.info_outline),
                title: Text(
                  'Spendwise adds these automatically when they\'re due.',
                ),
              ),
            ),
          ),
          Expanded(
            child: payments.isEmpty
                ? const Center(child: Text('No recurring payments yet'))
                : ListView.builder(
                    padding: const EdgeInsets.only(bottom: 88),
                    itemCount: payments.length,
                    itemBuilder: (context, index) {
                      RecurringPayment payment = payments[index];

                      return ListTile(
                        leading: CategoryAvatar(category: payment.category),
                        title: Text(payment.name),
                        subtitle: Text(
                          '${payment.isMonthly ? 'Monthly' : 'Weekly'} · Next: ${shortDate(payment.nextDate)}',
                        ),
                        trailing: Text(formatQar(payment.amount)),
                        onTap: () {
                          openForm(payment);
                        },
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
