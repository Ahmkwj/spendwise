import 'package:flutter/material.dart';

import '../database/database_helper.dart';
import '../theme.dart';
import '../utils/formatters.dart';
import '../widgets/confirm_dialog.dart';
import '../widgets/group_label.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final budgetController = TextEditingController();

  double monthlyBudget = 0;

  @override
  void initState() {
    super.initState();

    loadBudget();
  }

  @override
  void dispose() {
    budgetController.dispose();

    super.dispose();
  }

  Future<void> loadBudget() async {
    double budget = await DatabaseHelper.instance.getMonthlyBudget();

    if (!mounted) return;

    setState(() {
      monthlyBudget = budget;
    });
  }

  void showMessage(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> editMonthlyBudget() async {
    budgetController.text = formatNumber(monthlyBudget);

    bool? save = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Monthly budget'),
          content: TextField(
            controller: budgetController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(
              labelText: 'Monthly budget',
              prefixText: 'QAR ',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context, false);
              },
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(context, true);
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );

    if (save != true) return;

    double? amount = double.tryParse(budgetController.text.trim());

    if (amount == null || amount <= 0) {
      showMessage('Enter an amount greater than 0');
      return;
    }

    await DatabaseHelper.instance.saveMonthlyBudget(amount);

    if (!mounted) return;

    showMessage('Monthly budget saved');

    loadBudget();
  }

  Future<void> clearAllData() async {
    bool confirm = await showConfirmDialog(
      context,
      'Clear all data?',
      'This deletes every transaction, budget and recurring payment, and resets your categories. This cannot be undone.',
      'Clear',
    );

    if (!confirm) return;

    await DatabaseHelper.instance.clearAllData();

    if (!mounted) return;

    showMessage('All data cleared');
  }

  void showAbout() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Spendwise'),
          content: const Text('Version 1.0.0\n\nTrack smarter, spend wiser.'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text('OK'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        children: [
          const GroupLabel(text: 'Preferences'),
          const ListTile(
            leading: Icon(Icons.payments_outlined),
            title: Text('Currency'),
            trailing: Text('QAR'),
          ),
          ListTile(
            leading: const Icon(Icons.account_balance_wallet_outlined),
            title: const Text('Monthly budget'),
            subtitle: const Text('Your overall spending limit'),
            trailing: Text(formatQar(monthlyBudget)),
            onTap: editMonthlyBudget,
          ),
          const Divider(),
          const GroupLabel(text: 'Data'),
          ListTile(
            leading: const Icon(Icons.delete_outline, color: AppColors.danger),
            title: const Text(
              'Clear all data',
              style: TextStyle(color: AppColors.danger),
            ),
            subtitle: const Text(
              'Delete every transaction, budget and recurring payment',
            ),
            onTap: clearAllData,
          ),
          const Divider(),
          const GroupLabel(text: 'About'),
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: const Text('About Spendwise'),
            subtitle: const Text('Version 1.0.0'),
            onTap: showAbout,
          ),
        ],
      ),
    );
  }
}
