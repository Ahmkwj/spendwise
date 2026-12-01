import 'package:flutter/material.dart';

import '../database/app_database.dart';
import '../repositories/settings_repository.dart';
import '../theme.dart';
import '../utils/formatters.dart';
import '../widgets/form_fields.dart';
import '../widgets/group_label.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _repository = SettingsRepository();
  double? _monthlyBudget;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final budget = await _repository.getMonthlyBudget();
    if (mounted) setState(() => _monthlyBudget = budget);
  }

  Future<void> _editMonthlyBudget() async {
    final amount = await showDialog<double>(
      context: context,
      builder: (context) => _MonthlyBudgetDialog(initial: _monthlyBudget ?? 0),
    );
    if (amount == null) return;
    await _repository.saveMonthlyBudget(amount);
    _load();
  }

  Future<void> _clearAllData() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear all data?'),
        content: const Text(
          'This deletes every transaction, budget and recurring payment, and resets your categories. This cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            style: FilledButton.styleFrom(backgroundColor: AppColors.danger),
            child: const Text('Clear'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await AppDatabase.instance.clearAllData();
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('All data cleared')));
  }

  @override
  Widget build(BuildContext context) {
    final budget = _monthlyBudget;
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        children: [
          const GroupLabel('Preferences'),
          const ListTile(
            leading: Icon(Icons.payments_outlined),
            title: Text('Currency'),
            trailing: Text('QAR'),
          ),
          ListTile(
            leading: const Icon(Icons.account_balance_wallet_outlined),
            title: const Text('Monthly budget'),
            subtitle: const Text('Your overall spending limit'),
            trailing: Text(budget == null ? '' : formatQar(budget)),
            onTap: _editMonthlyBudget,
          ),
          const Divider(),
          const GroupLabel('Data'),
          ListTile(
            leading: const Icon(Icons.delete_outline, color: AppColors.danger),
            title: const Text(
              'Clear all data',
              style: TextStyle(color: AppColors.danger),
            ),
            subtitle: const Text(
              'Delete every transaction, budget and recurring payment',
            ),
            onTap: _clearAllData,
          ),
          const Divider(),
          const GroupLabel('About'),
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: const Text('About Spendwise'),
            subtitle: const Text('Version 1.0.0'),
            onTap: () => showAboutDialog(
              context: context,
              applicationName: 'Spendwise',
              applicationVersion: '1.0.0',
              applicationLegalese: 'Track smarter, spend wiser.',
            ),
          ),
        ],
      ),
    );
  }
}

class _MonthlyBudgetDialog extends StatefulWidget {
  final double initial;

  const _MonthlyBudgetDialog({required this.initial});

  @override
  State<_MonthlyBudgetDialog> createState() => _MonthlyBudgetDialogState();
}

class _MonthlyBudgetDialogState extends State<_MonthlyBudgetDialog> {
  final _formKey = GlobalKey<FormState>();
  late final _controller = TextEditingController(
    text: formatNumber(widget.initial, cents: true),
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.pop(context, parseAmount(_controller.text));
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Monthly budget'),
      content: Form(
        key: _formKey,
        child: AmountField(controller: _controller, label: 'Monthly budget'),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(onPressed: _save, child: const Text('Save')),
      ],
    );
  }
}
