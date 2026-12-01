import 'category.dart';

class Budget {
  final int? id;
  final Category category;
  final double monthlyLimit;

  const Budget({this.id, required this.category, required this.monthlyLimit});

  Map<String, Object?> toMap() {
    return {
      'id': id,
      'category_id': category.id,
      'monthly_limit': monthlyLimit,
    };
  }

  factory Budget.fromMap(Map<String, Object?> map, Category category) {
    return Budget(
      id: map['id'] as int,
      category: category,
      monthlyLimit: (map['monthly_limit'] as num).toDouble(),
    );
  }
}
