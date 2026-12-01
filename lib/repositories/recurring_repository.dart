import '../models/recurring_payment.dart';
import 'category_repository.dart';
import 'repository.dart';
import 'transaction_repository.dart';

class RecurringRepository extends Repository {
  final CategoryRepository _categories = CategoryRepository();
  final TransactionRepository _transactions = TransactionRepository();

  Future<List<RecurringPayment>> getAll() async {
    final db = await database;
    final categories = await _categories.getAllById();
    final rows = await db.query('recurring_payments', orderBy: 'next_date');
    return [
      for (final row in rows)
        RecurringPayment.fromMap(row, categories[row['category_id']]!),
    ];
  }

  Future<void> save(RecurringPayment payment) async {
    await insertOrUpdate('recurring_payments', payment.toMap());
  }

  Future<void> delete(RecurringPayment payment) async {
    await deleteById('recurring_payments', payment.id!);
  }

  Future<void> addDuePayments() async {
    for (var payment in await getAll()) {
      if (!payment.isDue) continue;
      while (payment.isDue) {
        await _transactions.save(payment.toTransaction());
        payment = payment.moveToNextDate();
      }
      await save(payment);
    }
  }
}
