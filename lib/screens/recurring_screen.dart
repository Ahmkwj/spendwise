import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/recurring_payment.dart';
import '../repositories/recurring_repository.dart';
import '../utils/formatters.dart';
import '../widgets/category_avatar.dart';
import 'recurring_form_screen.dart';

class RecurringScreen extends StatefulWidget {
  const RecurringScreen({super.key});

  @override
  State<RecurringScreen> createState() => _RecurringScreenState();
}

class _RecurringScreenState extends State<RecurringScreen> {
  bool _isLoading = true;
  List<RecurringPayment> _payments = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final payments = await RecurringRepository().getAll();
    if (!mounted) return;
    setState(() {
      _payments = payments;
      _isLoading = false;
    });
  }

  Future<void> _openForm({RecurringPayment? payment}) async {
    final changed = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (context) => RecurringFormScreen(payment: payment),
      ),
    );
    if (changed == true) _load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Recurring')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openForm(),
        child: const Icon(Icons.add),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.only(bottom: 88),
              children: [
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Card.filled(
                    color: Theme.of(context).colorScheme.primaryContainer,
                    child: const ListTile(
                      leading: Icon(Icons.info_outline),
                      title: Text(
                        'Spendwise adds these automatically when they’re due.',
                      ),
                    ),
                  ),
                ),
                if (_payments.isEmpty)
                  const ListTile(title: Text('No recurring payments yet')),
                for (final payment in _payments)
                  ListTile(
                    leading: CategoryAvatar(category: payment.category),
                    title: Text(payment.name),
                    subtitle: Text(
                      '${payment.isMonthly ? 'Monthly' : 'Weekly'} · Next: ${DateFormat('MMM d').format(payment.nextDate)}',
                    ),
                    trailing: Text(formatQar(payment.amount)),
                    onTap: () => _openForm(payment: payment),
                  ),
              ],
            ),
    );
  }
}
