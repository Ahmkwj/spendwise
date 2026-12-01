import '../utils/formatters.dart';
import 'category.dart';
import 'transaction.dart';

class RecurringPayment {
  final int? id;
  final String name;
  final double amount;
  final Category category;
  final bool isMonthly;
  final DateTime nextDate;

  const RecurringPayment({
    this.id,
    required this.name,
    required this.amount,
    required this.category,
    required this.isMonthly,
    required this.nextDate,
  });

  bool get isDue => !nextDate.isAfter(today());

  Transaction toTransaction() {
    return Transaction(
      title: name,
      amount: amount,
      category: category,
      date: nextDate,
      isNeeded: true,
    );
  }

  RecurringPayment moveToNextDate() {
    final next = isMonthly
        ? DateTime(nextDate.year, nextDate.month + 1, nextDate.day)
        : DateTime(nextDate.year, nextDate.month, nextDate.day + 7);
    return RecurringPayment(
      id: id,
      name: name,
      amount: amount,
      category: category,
      isMonthly: isMonthly,
      nextDate: next,
    );
  }

  Map<String, Object?> toMap() {
    return {
      'id': id,
      'name': name,
      'amount': amount,
      'category_id': category.id,
      'is_monthly': isMonthly ? 1 : 0,
      'next_date': toDatabaseDate(nextDate),
    };
  }

  factory RecurringPayment.fromMap(
    Map<String, Object?> map,
    Category category,
  ) {
    return RecurringPayment(
      id: map['id'] as int,
      name: map['name'] as String,
      amount: (map['amount'] as num).toDouble(),
      category: category,
      isMonthly: map['is_monthly'] == 1,
      nextDate: DateTime.parse(map['next_date'] as String),
    );
  }
}
