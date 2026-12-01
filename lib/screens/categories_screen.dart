import 'package:flutter/material.dart';

import '../models/category.dart';
import '../models/transaction.dart';
import '../repositories/category_repository.dart';
import '../repositories/transaction_repository.dart';
import '../utils/formatters.dart';
import '../widgets/category_avatar.dart';
import 'category_dialog.dart';

class CategoriesScreen extends StatefulWidget {
  const CategoriesScreen({super.key});

  @override
  State<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends State<CategoriesScreen> {
  bool _isLoading = true;
  List<Category> _categories = [];
  List<Transaction> _thisMonth = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final categories = await CategoryRepository().getAll();
    final transactions = await TransactionRepository().getAll();
    final now = today();
    if (!mounted) return;
    setState(() {
      _categories = categories;
      _thisMonth = transactions
          .where((t) => t.date.year == now.year && t.date.month == now.month)
          .toList();
      _isLoading = false;
    });
  }

  String _countLabel(Category category) {
    final count = _thisMonth.where((t) => t.category == category).length;
    if (count == 0) return 'No transactions this month';
    if (count == 1) return '1 transaction this month';
    return '$count transactions this month';
  }

  Future<void> _openDialog({Category? category}) async {
    if (await showCategoryDialog(context, category: category) != null) _load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Categories')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openDialog(),
        child: const Icon(Icons.add),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.only(bottom: 88),
              children: [
                const Padding(
                  padding: EdgeInsets.fromLTRB(16, 8, 16, 8),
                  child: Text(
                    'Tap a category to rename it or change its color and icon.',
                  ),
                ),
                for (final category in _categories)
                  ListTile(
                    leading: CategoryAvatar(category: category),
                    title: Text(category.name),
                    subtitle: Text(_countLabel(category)),
                    trailing: const Icon(Icons.edit_outlined),
                    onTap: () => _openDialog(category: category),
                  ),
              ],
            ),
    );
  }
}
