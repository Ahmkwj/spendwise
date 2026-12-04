import 'package:flutter/material.dart';

import '../database/database_helper.dart';
import '../models/budget.dart';
import '../models/category.dart';
import '../models/expense.dart';
import '../theme.dart';
import 'budgets_screen.dart';
import 'categories_screen.dart';
import 'expense_form_screen.dart';
import 'home_screen.dart';
import 'insights_screen.dart';
import 'recurring_screen.dart';
import 'settings_screen.dart';
import 'transactions_screen.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  final List<String> titles = [
    'Spendwise',
    'Transactions',
    'Budgets',
    'Insights',
  ];

  int selectedTab = 0;

  List<Category> categories = [];

  List<Expense> expenses = [];

  List<Budget> budgets = [];

  double monthlyBudget = 0;

  @override
  void initState() {
    super.initState();

    loadData();
  }

  Future<void> loadData() async {
    await DatabaseHelper.instance.addDuePayments();

    List<Category> categoryData = await DatabaseHelper.instance.getCategories();

    List<Expense> expenseData = await DatabaseHelper.instance.getExpenses(
      categoryData,
    );

    List<Budget> budgetData = await DatabaseHelper.instance.getBudgets(
      categoryData,
    );

    double budget = await DatabaseHelper.instance.getMonthlyBudget();

    if (!mounted) return;

    setState(() {
      categories = categoryData;
      expenses = expenseData;
      budgets = budgetData;
      monthlyBudget = budget;
    });
  }

  void openTab(int index) {
    setState(() {
      selectedTab = index;
    });
  }

  Future<void> openScreen(Widget screen) async {
    Navigator.pop(context);

    await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => screen),
    );

    loadData();
  }

  Future<void> addExpense() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ExpenseFormScreen(categories: categories),
      ),
    );

    loadData();
  }

  Widget buildBody() {
    if (selectedTab == 1) {
      return TransactionsScreen(
        expenses: expenses,
        categories: categories,
        onChanged: loadData,
      );
    }
    if (selectedTab == 2) {
      return BudgetsScreen(
        expenses: expenses,
        categories: categories,
        budgets: budgets,
        monthlyBudget: monthlyBudget,
        onChanged: loadData,
      );
    }
    if (selectedTab == 3) {
      return InsightsScreen(expenses: expenses, categories: categories);
    }
    return HomeScreen(
      expenses: expenses,
      categories: categories,
      monthlyBudget: monthlyBudget,
      onOpenTab: openTab,
      onChanged: loadData,
    );
  }

  Widget buildDrawer() {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          const DrawerHeader(
            decoration: BoxDecoration(color: AppColors.primary),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                CircleAvatar(
                  backgroundColor: Colors.white,
                  child: Icon(
                    Icons.account_balance_wallet,
                    color: AppColors.primary,
                  ),
                ),
                SizedBox(height: 12),
                Text(
                  'Spendwise',
                  style: TextStyle(color: Colors.white, fontSize: 22),
                ),
                SizedBox(height: 4),
                Text(
                  'Track smarter, spend wiser',
                  style: TextStyle(color: Colors.white70),
                ),
              ],
            ),
          ),
          ListTile(
            leading: const Icon(Icons.category_outlined),
            title: const Text('Categories'),
            onTap: () {
              openScreen(const CategoriesScreen());
            },
          ),
          ListTile(
            leading: const Icon(Icons.repeat),
            title: const Text('Recurring'),
            onTap: () {
              openScreen(const RecurringScreen());
            },
          ),
          ListTile(
            leading: const Icon(Icons.settings_outlined),
            title: const Text('Settings'),
            onTap: () {
              openScreen(const SettingsScreen());
            },
          ),
          const Divider(),
          const ListTile(
            leading: Icon(Icons.info_outline),
            title: Text('Version 1.0.0'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(titles[selectedTab])),
      drawer: buildDrawer(),
      body: buildBody(),
      floatingActionButton: selectedTab < 2
          ? FloatingActionButton(
              onPressed: addExpense,
              child: const Icon(Icons.add),
            )
          : null,
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        currentIndex: selectedTab,
        onTap: openTab,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(
            icon: Icon(Icons.list_alt),
            label: 'Transactions',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.account_balance_wallet),
            label: 'Budgets',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.pie_chart),
            label: 'Insights',
          ),
        ],
      ),
    );
  }
}
