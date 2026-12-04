import 'category.dart';

class Budget {
  int? id;
  Category category;
  double monthlyLimit;

  Budget({this.id, required this.category, required this.monthlyLimit});

  Map<String, dynamic> toMap() {
    return {'category_id': category.id, 'monthly_limit': monthlyLimit};
  }

  static Budget fromMap(Map<String, dynamic> map, Category category) {
    return Budget(
      id: map['id'],
      category: category,
      monthlyLimit: map['monthly_limit'],
    );
  }
}
