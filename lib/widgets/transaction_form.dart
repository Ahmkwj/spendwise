import 'package:flutter/material.dart';

import '../models/category.dart';
import '../models/transaction.dart';
import '../screens/category_dialog.dart';
import '../utils/formatters.dart';
import 'form_fields.dart';

class TransactionForm extends StatefulWidget {
  final List<Category> categories;
  final Transaction? transaction;
  final ValueChanged<Transaction> onSave;
  final VoidCallback? onDelete;

  const TransactionForm({
    super.key,
    required this.categories,
    this.transaction,
    required this.onSave,
    this.onDelete,
  });

  @override
  State<TransactionForm> createState() => _TransactionFormState();
}

class _TransactionFormState extends State<TransactionForm> {
  final _formKey = GlobalKey<FormState>();
  late final _amountController = TextEditingController(
    text: widget.transaction == null
        ? ''
        : formatNumber(widget.transaction!.amount, cents: true),
  );
  late final _descriptionController = TextEditingController(
    text: widget.transaction?.title ?? '',
  );
  late final List<Category> _categories = List.of(widget.categories);
  late Category _category = widget.transaction?.category ?? _categories.first;
  late DateTime _date = widget.transaction?.date ?? today();
  late bool _isNeeded = widget.transaction?.isNeeded ?? true;

  @override
  void dispose() {
    _amountController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _addCategory() async {
    final category = await showCategoryDialog(context);
    if (category == null) return;
    setState(() {
      _categories.add(category);
      _category = category;
    });
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final description = _descriptionController.text.trim();
    widget.onSave(
      Transaction(
        id: widget.transaction?.id,
        title: description.isEmpty ? _category.name : description,
        amount: parseAmount(_amountController.text)!,
        category: _category,
        date: _date,
        isNeeded: _isNeeded,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 16,
        children: [
          AmountField(controller: _amountController),
          LabeledSection(
            label: 'Category',
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final category in _categories)
                  ChoiceChip(
                    label: Text(category.name),
                    selected: category == _category,
                    onSelected: (_) => setState(() => _category = category),
                  ),
                ActionChip(
                  avatar: const Icon(Icons.add),
                  label: const Text('New'),
                  onPressed: _addCategory,
                ),
              ],
            ),
          ),
          DateField(
            label: 'Date',
            date: _date,
            onChanged: (date) => setState(() => _date = date),
          ),
          TextFormField(
            controller: _descriptionController,
            decoration: const InputDecoration(
              labelText: 'Description (optional)',
            ),
          ),
          LabeledSection(
            label: 'Was this needed?',
            child: SegmentedButton<bool>(
              segments: const [
                ButtonSegment(value: true, label: Text('Needed')),
                ButtonSegment(value: false, label: Text('Not needed')),
              ],
              selected: {_isNeeded},
              onSelectionChanged: (selection) {
                setState(() => _isNeeded = selection.first);
              },
            ),
          ),
          Row(
            spacing: 12,
            children: [
              Expanded(
                child: FilledButton(
                  onPressed: _save,
                  child: const Text('Save'),
                ),
              ),
              if (widget.onDelete != null)
                Expanded(
                  child: OutlinedButton(
                    onPressed: widget.onDelete,
                    child: const Text('Delete'),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
