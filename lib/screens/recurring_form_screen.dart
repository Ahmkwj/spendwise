import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/category.dart';
import '../models/recurring_payment.dart';
import '../repositories/category_repository.dart';
import '../repositories/recurring_repository.dart';
import '../utils/formatters.dart';
import '../widgets/form_fields.dart';

class RecurringFormScreen extends StatefulWidget {
  final RecurringPayment? payment;

  const RecurringFormScreen({super.key, this.payment});

  @override
  State<RecurringFormScreen> createState() => _RecurringFormScreenState();
}

class _RecurringFormScreenState extends State<RecurringFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _repository = RecurringRepository();
  late final _amountController = TextEditingController(
    text: widget.payment == null
        ? ''
        : formatNumber(widget.payment!.amount, cents: true),
  );
  late final _nameController = TextEditingController(
    text: widget.payment?.name ?? '',
  );
  List<Category> _categories = [];
  late Category? _category = widget.payment?.category;
  late bool _isMonthly = widget.payment?.isMonthly ?? true;
  late DateTime _startDate = widget.payment?.nextDate ?? today();

  @override
  void initState() {
    super.initState();
    _loadCategories();
  }

  @override
  void dispose() {
    _amountController.dispose();
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _loadCategories() async {
    final categories = await CategoryRepository().getAll();
    if (mounted) setState(() => _categories = categories);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final name = _nameController.text.trim();
    await _repository.save(
      RecurringPayment(
        id: widget.payment?.id,
        name: name.isEmpty ? _category!.name : name,
        amount: parseAmount(_amountController.text)!,
        category: _category!,
        isMonthly: _isMonthly,
        nextDate: _startDate,
      ),
    );
    await _repository.addDuePayments();
    if (mounted) Navigator.pop(context, true);
  }

  Future<void> _delete() async {
    await _repository.delete(widget.payment!);
    if (mounted) Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final startDay = DateFormat('MMM d').format(_startDate);
    final period = _isMonthly ? 'month' : 'week';
    return Scaffold(
      appBar: AppBar(
        leading: const CloseButton(),
        title: Text(
          widget.payment == null ? 'New recurring' : 'Edit recurring',
        ),
        actions: [
          if (widget.payment != null)
            IconButton(
              onPressed: _delete,
              tooltip: 'Delete',
              icon: const Icon(Icons.delete_outline),
            ),
          TextButton(onPressed: _save, child: const Text('Save')),
        ],
      ),
      body: _categories.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : Form(
              key: _formKey,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 16,
                  children: [
                    AmountField(controller: _amountController),
                    CategoryDropdown(
                      categories: _categories,
                      value: _category,
                      onChanged: (category) {
                        setState(() => _category = category);
                      },
                    ),
                    TextFormField(
                      controller: _nameController,
                      decoration: const InputDecoration(
                        labelText: 'Description (optional)',
                      ),
                    ),
                    LabeledSection(
                      label: 'Repeats',
                      child: SegmentedButton<bool>(
                        segments: const [
                          ButtonSegment(value: true, label: Text('Monthly')),
                          ButtonSegment(value: false, label: Text('Weekly')),
                        ],
                        selected: {_isMonthly},
                        onSelectionChanged: (selection) {
                          setState(() => _isMonthly = selection.first);
                        },
                      ),
                    ),
                    DateField(
                      label: 'Starts on',
                      date: _startDate,
                      onChanged: (date) => setState(() => _startDate = date),
                    ),
                    Text(
                      'The first payment is added on $startDay, then every $period on the same day.',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
