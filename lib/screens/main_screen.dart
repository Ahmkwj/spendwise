import 'package:flutter/material.dart';

import 'app_drawer.dart';
import 'budgets_screen.dart';
import 'home_screen.dart';
import 'insights_screen.dart';
import 'transaction_sheet.dart';
import 'transactions_screen.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  static const _titles = ['Spendwise', 'Transactions', 'Budgets', 'Insights'];

  int _selectedTab = 0;
  int _dataVersion = 0;

  void _openTab(int index) {
    setState(() => _selectedTab = index);
  }

  void _reload() {
    setState(() => _dataVersion++);
  }

  Future<void> _addTransaction() async {
    if (await showTransactionSheet(context)) _reload();
  }

  Widget _buildTab() {
    switch (_selectedTab) {
      case 1:
        return const TransactionsScreen();
      case 2:
        return const BudgetsScreen();
      case 3:
        return const InsightsScreen();
      default:
        return HomeScreen(onOpenTab: _openTab);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_titles[_selectedTab])),
      drawer: AppDrawer(onDataChanged: _reload),
      body: KeyedSubtree(
        key: ValueKey('$_selectedTab-$_dataVersion'),
        child: _buildTab(),
      ),
      floatingActionButton: _selectedTab < 2
          ? FloatingActionButton(
              onPressed: _addTransaction,
              child: const Icon(Icons.add),
            )
          : null,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedTab,
        onDestinationSelected: _openTab,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.list_alt_outlined),
            selectedIcon: Icon(Icons.list_alt),
            label: 'Transactions',
          ),
          NavigationDestination(
            icon: Icon(Icons.account_balance_wallet_outlined),
            selectedIcon: Icon(Icons.account_balance_wallet),
            label: 'Budgets',
          ),
          NavigationDestination(
            icon: Icon(Icons.pie_chart_outline),
            selectedIcon: Icon(Icons.pie_chart),
            label: 'Insights',
          ),
        ],
      ),
    );
  }
}
