import '../models/budget.dart';
import 'category_repository.dart';
import 'repository.dart';

class BudgetRepository extends Repository {
  final CategoryRepository _categories = CategoryRepository();

  Future<List<Budget>> getAll() async {
    final db = await database;
    final categories = await _categories.getAllById();
    final rows = await db.query('budgets', orderBy: 'category_id');
    return [
      for (final row in rows)
        Budget.fromMap(row, categories[row['category_id']]!),
    ];
  }

  Future<void> save(Budget budget) async {
    await insertOrUpdate('budgets', budget.toMap());
  }

  Future<void> delete(Budget budget) async {
    await deleteById('budgets', budget.id!);
  }
}
