import '../utils/formatters.dart';
import 'category.dart';

class Transaction {
  final int? id;
  final String title;
  final double amount;
  final Category category;
  final DateTime date;
  final bool isNeeded;

  const Transaction({
    this.id,
    required this.title,
    required this.amount,
    required this.category,
    required this.date,
    required this.isNeeded,
  });

  Map<String, Object?> toMap() {
    return {
      'id': id,
      'title': title,
      'amount': amount,
      'category_id': category.id,
      'date': toDatabaseDate(date),
      'is_needed': isNeeded ? 1 : 0,
    };
  }

  factory Transaction.fromMap(Map<String, Object?> map, Category category) {
    return Transaction(
      id: map['id'] as int,
      title: map['title'] as String,
      amount: (map['amount'] as num).toDouble(),
      category: category,
      date: DateTime.parse(map['date'] as String),
      isNeeded: map['is_needed'] == 1,
    );
  }
}
