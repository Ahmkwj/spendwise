import '../utils/formatters.dart';
import 'category.dart';

class RecurringPayment {
  int? id;
  String name;
  double amount;
  Category category;
  bool isMonthly;
  DateTime nextDate;

  RecurringPayment({
    this.id,
    required this.name,
    required this.amount,
    required this.category,
    required this.isMonthly,
    required this.nextDate,
  });

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'amount': amount,
      'category_id': category.id,
      'is_monthly': isMonthly ? 1 : 0,
      'next_date': toDatabaseDate(nextDate),
    };
  }

  static RecurringPayment fromMap(Map<String, dynamic> map, Category category) {
    return RecurringPayment(
      id: map['id'],
      name: map['name'],
      amount: map['amount'],
      category: category,
      isMonthly: map['is_monthly'] == 1,
      nextDate: DateTime.parse(map['next_date']),
    );
  }
}
