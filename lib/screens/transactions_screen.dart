import 'package:flutter/material.dart';

import '../models/category.dart';
import '../models/expense.dart';
import '../utils/formatters.dart';
import '../widgets/expense_tile.dart';
import '../widgets/group_label.dart';
import 'expense_form_screen.dart';

class TransactionsScreen extends StatefulWidget {
  final List<Expense> expenses;
  final List<Category> categories;
  final Function() onChanged;

  const TransactionsScreen({
    super.key,
    required this.expenses,
    required this.categories,
    required this.onChanged,
  });

  @override
  State<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends State<TransactionsScreen> {
  final searchController = TextEditingController();

  String search = '';

  int selectedFilter = 0;

  @override
  void dispose() {
    searchController.dispose();

    super.dispose();
  }

  bool isVisible(Expense expense) {
    DateTime now = today();

    if (selectedFilter == 1 &&
        (expense.date.year != now.year || expense.date.month != now.month)) {
      return false;
    }

    if (selectedFilter == 2 && expense.isNeeded) {
      return false;
    }

    String text = search.toLowerCase();
    return expense.title.toLowerCase().contains(text) ||
        expense.category.name.toLowerCase().contains(text);
  }

  Future<void> editExpense(Expense expense) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) =>
            ExpenseFormScreen(categories: widget.categories, expense: expense),
      ),
    );

    widget.onChanged();
  }

  List<Widget> buildRows() {
    List<Widget> rows = [];
    String currentDay = '';

    for (Expense expense in widget.expenses) {
      if (!isVisible(expense)) {
        continue;
      }

      String day = dayLabel(expense.date);
      if (day != currentDay) {
        currentDay = day;
        rows.add(GroupLabel(text: day));
      }

      rows.add(
        ExpenseTile(
          expense: expense,
          onTap: () {
            editExpense(expense);
          },
        ),
      );
    }

    if (rows.isEmpty) {
      rows.add(const ListTile(title: Text('No transactions found')));
    }
    return rows;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
          child: Column(
            children: [
              TextField(
                controller: searchController,
                decoration: const InputDecoration(
                  hintText: 'Search transactions',
                  prefixIcon: Icon(Icons.search),
                  border: OutlineInputBorder(),
                ),
                onChanged: (value) {
                  setState(() {
                    search = value;
                  });
                },
              ),
              const SizedBox(height: 8),
              DropdownButton<int>(
                value: selectedFilter,
                isExpanded: true,
                items: const [
                  DropdownMenuItem(value: 0, child: Text('All')),
                  DropdownMenuItem(value: 1, child: Text('This month')),
                  DropdownMenuItem(value: 2, child: Text('Not needed')),
                ],
                onChanged: (value) {
                  setState(() {
                    selectedFilter = value!;
                  });
                },
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.only(bottom: 88),
            children: buildRows(),
          ),
        ),
      ],
    );
  }
}
