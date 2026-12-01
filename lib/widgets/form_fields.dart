import 'package:flutter/material.dart';

import '../models/category.dart';
import '../utils/formatters.dart';

class AmountField extends StatelessWidget {
  final TextEditingController controller;
  final String label;

  const AmountField({
    super.key,
    required this.controller,
    this.label = 'Amount',
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      decoration: InputDecoration(labelText: label, prefixText: 'QAR '),
      validator: (value) {
        final amount = parseAmount(value ?? '');
        if (amount == null || amount <= 0) {
          return 'Enter an amount greater than 0';
        }
        return null;
      },
    );
  }
}

class CategoryDropdown extends StatelessWidget {
  final List<Category> categories;
  final Category? value;
  final ValueChanged<Category?> onChanged;

  const CategoryDropdown({
    super.key,
    required this.categories,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<Category>(
      initialValue: value,
      decoration: const InputDecoration(labelText: 'Category'),
      items: [
        for (final category in categories)
          DropdownMenuItem(value: category, child: Text(category.name)),
      ],
      onChanged: onChanged,
      validator: (category) => category == null ? 'Choose a category' : null,
    );
  }
}

class DateField extends StatelessWidget {
  final String label;
  final DateTime date;
  final ValueChanged<DateTime> onChanged;

  const DateField({
    super.key,
    required this.label,
    required this.date,
    required this.onChanged,
  });

  Future<void> _pickDate(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: date,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (picked != null) onChanged(picked);
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => _pickDate(context),
      borderRadius: BorderRadius.circular(12),
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          suffixIcon: const Icon(Icons.calendar_today),
        ),
        child: Text(dateFieldLabel(date)),
      ),
    );
  }
}

class LabeledSection extends StatelessWidget {
  final String label;
  final Widget child;

  const LabeledSection({super.key, required this.label, required this.child});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        Text(label, style: Theme.of(context).textTheme.labelLarge),
        child,
      ],
    );
  }
}
