import 'package:flutter/material.dart';

import '../theme.dart';
import 'categories_screen.dart';
import 'recurring_screen.dart';
import 'settings_screen.dart';

class AppDrawer extends StatelessWidget {
  final VoidCallback onDataChanged;

  const AppDrawer({super.key, required this.onDataChanged});

  Future<void> _open(BuildContext context, Widget screen) async {
    final navigator = Navigator.of(context);
    navigator.pop();
    await navigator.push(MaterialPageRoute(builder: (context) => screen));
    onDataChanged();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          DrawerHeader(
            decoration: const BoxDecoration(color: AppColors.primary),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.end,
              spacing: 4,
              children: [
                const CircleAvatar(
                  backgroundColor: Colors.white,
                  child: Icon(
                    Icons.account_balance_wallet,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Spendwise',
                  style: textTheme.titleLarge?.copyWith(color: Colors.white),
                ),
                const Text(
                  'Track smarter, spend wiser',
                  style: TextStyle(color: Colors.white70),
                ),
              ],
            ),
          ),
          ListTile(
            leading: const Icon(Icons.category_outlined),
            title: const Text('Categories'),
            onTap: () => _open(context, const CategoriesScreen()),
          ),
          ListTile(
            leading: const Icon(Icons.repeat),
            title: const Text('Recurring'),
            onTap: () => _open(context, const RecurringScreen()),
          ),
          ListTile(
            leading: const Icon(Icons.settings_outlined),
            title: const Text('Settings'),
            onTap: () => _open(context, const SettingsScreen()),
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
}
