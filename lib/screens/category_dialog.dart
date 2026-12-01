import 'package:flutter/material.dart';

import '../models/category.dart';
import '../repositories/category_repository.dart';
import '../theme.dart';

Future<Category?> showCategoryDialog(
  BuildContext context, {
  Category? category,
}) {
  return showDialog<Category>(
    context: context,
    builder: (context) => CategoryDialog(category: category),
  );
}

class CategoryDialog extends StatefulWidget {
  final Category? category;

  const CategoryDialog({super.key, this.category});

  @override
  State<CategoryDialog> createState() => _CategoryDialogState();
}

class _CategoryDialogState extends State<CategoryDialog> {
  final _formKey = GlobalKey<FormState>();
  late final _nameController = TextEditingController(
    text: widget.category?.name ?? '',
  );
  late Color _color = widget.category?.color ?? CategoryStyles.colors.first;
  late String _iconName =
      widget.category?.iconName ?? CategoryStyles.icons.keys.first;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final saved = await CategoryRepository().save(
      Category(
        id: widget.category?.id,
        name: _nameController.text.trim(),
        iconName: _iconName,
        colorValue: _color.toARGB32(),
      ),
    );
    if (mounted) Navigator.pop(context, saved);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.category == null ? 'New category' : 'Edit category'),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 12,
            children: [
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'Name'),
                validator: (value) => (value ?? '').trim().isEmpty
                    ? 'Enter a category name'
                    : null,
              ),
              const Text('Color'),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final color in CategoryStyles.colors)
                    GestureDetector(
                      onTap: () => setState(() => _color = color),
                      child: CircleAvatar(
                        radius: 18,
                        backgroundColor: color,
                        child: color.toARGB32() == _color.toARGB32()
                            ? const Icon(Icons.check, color: Colors.white)
                            : null,
                      ),
                    ),
                ],
              ),
              const Text('Icon'),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final entry in CategoryStyles.icons.entries)
                    ChoiceChip(
                      label: Icon(entry.value),
                      showCheckmark: false,
                      selected: entry.key == _iconName,
                      onSelected: (_) => setState(() => _iconName = entry.key),
                    ),
                ],
              ),
            ],
          ),
        ),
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
