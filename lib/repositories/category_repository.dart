import '../models/category.dart';
import 'repository.dart';

class CategoryRepository extends Repository {
  Future<List<Category>> getAll() async {
    final db = await database;
    final rows = await db.query('categories', orderBy: 'id');
    return rows.map(Category.fromMap).toList();
  }

  Future<Map<int, Category>> getAllById() async {
    final categories = await getAll();
    return {for (final category in categories) category.id!: category};
  }

  Future<Category> save(Category category) async {
    final id = await insertOrUpdate('categories', category.toMap());
    return category.withId(id);
  }
}
