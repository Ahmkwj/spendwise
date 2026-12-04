import '../utils/formatters.dart';
import 'category.dart';

class Expense {
  int? id;
  String title;
  double amount;
  Category category;
  DateTime date;
  bool isNeeded;

  Expense({
    this.id,
    required this.title,
    required this.amount,
    required this.category,
    required this.date,
    required this.isNeeded,
  });

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'amount': amount,
      'category_id': category.id,
      'date': toDatabaseDate(date),
      'is_needed': isNeeded ? 1 : 0,
    };
  }

  static Expense fromMap(Map<String, dynamic> map, Category category) {
    return Expense(
      id: map['id'],
      title: map['title'],
      amount: map['amount'],
      category: category,
      date: DateTime.parse(map['date']),
      isNeeded: map['is_needed'] == 1,
    );
  }
}
