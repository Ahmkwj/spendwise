import 'package:flutter/material.dart';

import '../models/category.dart';
import '../models/transaction.dart';
import '../repositories/category_repository.dart';
import '../repositories/transaction_repository.dart';
import '../theme.dart';
import '../utils/formatters.dart';
import '../widgets/group_label.dart';
import '../widgets/transaction_form.dart';
import '../widgets/transaction_tile.dart';
import 'transaction_sheet.dart';

class TransactionsScreen extends StatefulWidget {
  const TransactionsScreen({super.key});

  @override
  State<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends State<TransactionsScreen> {
  static const _filters = ['All', 'This month', 'Not needed'];

  final TransactionRepository _repository = TransactionRepository();
  bool _isLoading = true;
  List<Transaction> _transactions = [];
  List<Category> _categories = [];
  Transaction? _selected;
  int _selectedFilter = 0;
  String _search = '';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final transactions = await _repository.getAll();
    final categories = await CategoryRepository().getAll();
    if (!mounted) return;
    setState(() {
      _transactions = transactions;
      _categories = categories;
      _selected =
          transactions.where((t) => t.id == _selected?.id).firstOrNull ??
          transactions.firstOrNull;
      _isLoading = false;
    });
  }

  List<Transaction> get _visibleTransactions {
    final now = today();
    final query = _search.toLowerCase();
    return _transactions.where((transaction) {
      final date = transaction.date;
      if (_selectedFilter == 1 &&
          (date.year != now.year || date.month != now.month)) {
        return false;
      }
      if (_selectedFilter == 2 && transaction.isNeeded) return false;
      return transaction.title.toLowerCase().contains(query) ||
          transaction.category.name.toLowerCase().contains(query);
    }).toList();
  }

  Future<void> _delete(Transaction transaction) async {
    await _repository.delete(transaction);
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Transaction deleted')));
    _load();
  }

  Future<void> _saveFromDetails(Transaction transaction) async {
    await _repository.save(transaction);
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Changes saved')));
    _load();
  }

  Future<void> _openSheet(Transaction transaction) async {
    if (await showTransactionSheet(context, transaction: transaction)) _load();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) return const Center(child: CircularProgressIndicator());
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 700) return _buildList(isWide: false);
        return Row(
          children: [
            SizedBox(width: 360, child: _buildList(isWide: true)),
            const VerticalDivider(width: 1),
            Expanded(child: _buildDetails()),
          ],
        );
      },
    );
  }

  Widget _buildList({required bool isWide}) {
    final visible = _visibleTransactions;
    final children = <Widget>[
      Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 12,
          children: [
            SearchBar(
              hintText: 'Search transactions',
              leading: const Icon(Icons.search),
              elevation: const WidgetStatePropertyAll(0),
              onChanged: (value) => setState(() => _search = value),
            ),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (var i = 0; i < _filters.length; i++)
                  ChoiceChip(
                    label: Text(_filters[i]),
                    selected: i == _selectedFilter,
                    onSelected: (_) => setState(() => _selectedFilter = i),
                  ),
              ],
            ),
          ],
        ),
      ),
      if (visible.isEmpty) const ListTile(title: Text('No transactions found')),
    ];

    String? currentDay;
    for (final transaction in visible) {
      final day = dayLabel(transaction.date);
      if (day != currentDay) {
        currentDay = day;
        children.add(GroupLabel(day));
      }
      children.add(_buildRow(transaction, isWide));
    }

    return ListView(
      padding: const EdgeInsets.only(bottom: 88),
      children: children,
    );
  }

  Widget _buildRow(Transaction transaction, bool isWide) {
    return Dismissible(
      key: ValueKey(transaction.id),
      direction: DismissDirection.endToStart,
      onDismissed: (_) {
        setState(() => _transactions.remove(transaction));
        _delete(transaction);
      },
      background: Container(
        color: AppColors.danger,
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 24),
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      child: TransactionTile(
        transaction: transaction,
        selected: isWide && transaction.id == _selected?.id,
        onTap: () {
          if (isWide) {
            setState(() => _selected = transaction);
          } else {
            _openSheet(transaction);
          }
        },
      ),
    );
  }

  Widget _buildDetails() {
    final selected = _selected;
    if (selected == null) {
      return const Center(child: Text('No transaction selected'));
    }
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        Text(
          'Transaction details',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 16),
        TransactionForm(
          key: ValueKey(selected.id),
          categories: _categories,
          transaction: selected,
          onSave: _saveFromDetails,
          onDelete: () => _delete(selected),
        ),
      ],
    );
  }
}
