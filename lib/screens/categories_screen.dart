import 'package:flutter/material.dart';

import '../database/database_helper.dart';
import '../models/category.dart';
import '../models/expense.dart';
import '../utils/formatters.dart';
import '../utils/spending.dart';
import '../widgets/category_avatar.dart';
import 'category_form_screen.dart';

class CategoriesScreen extends StatefulWidget {
  const CategoriesScreen({super.key});

  @override
  State<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends State<CategoriesScreen> {
  List<Category> categories = [];

  List<Expense> monthExpenses = [];

  @override
  void initState() {
    super.initState();

    loadCategories();
  }

  Future<void> loadCategories() async {
    List<Category> categoryData = await DatabaseHelper.instance.getCategories();

    List<Expense> expenseData = await DatabaseHelper.instance.getExpenses(
      categoryData,
    );

    if (!mounted) return;

    setState(() {
      categories = categoryData;
      monthExpenses = expensesThisMonth(expenseData, today());
    });
  }

  String countLabel(Category category) {
    int count = 0;
    for (Expense expense in monthExpenses) {
      if (expense.category.id == category.id) {
        count++;
      }
    }

    if (count == 0) return 'No transactions this month';
    if (count == 1) return '1 transaction this month';
    return '$count transactions this month';
  }

  Future<void> openForm(Category? category) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CategoryFormScreen(category: category),
      ),
    );

    loadCategories();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Categories')),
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
            child: Text(
              'Tap a category to rename it or change its color and icon.',
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.only(bottom: 88),
              itemCount: categories.length,
              itemBuilder: (context, index) {
                Category category = categories[index];

                return ListTile(
                  leading: CategoryAvatar(category: category),
                  title: Text(category.name),
                  subtitle: Text(countLabel(category)),
                  trailing: const Icon(Icons.edit_outlined),
                  onTap: () {
                    openForm(category);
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
