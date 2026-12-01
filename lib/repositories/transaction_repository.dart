import '../models/transaction.dart';
import 'category_repository.dart';
import 'repository.dart';

class TransactionRepository extends Repository {
  final CategoryRepository _categories = CategoryRepository();

  Future<List<Transaction>> getAll() async {
    final db = await database;
    final categories = await _categories.getAllById();
    final rows = await db.query('transactions', orderBy: 'date DESC, id DESC');
    return [
      for (final row in rows)
        Transaction.fromMap(row, categories[row['category_id']]!),
    ];
  }

  Future<void> save(Transaction transaction) async {
    await insertOrUpdate('transactions', transaction.toMap());
  }

  Future<void> delete(Transaction transaction) async {
    await deleteById('transactions', transaction.id!);
  }
}
