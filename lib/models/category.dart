import 'package:flutter/material.dart';

import '../theme.dart';

class Category {
  int? id;
  String name;
  int iconIndex;
  int colorIndex;

  Category({
    this.id,
    required this.name,
    required this.iconIndex,
    required this.colorIndex,
  });

  IconData get icon => CategoryStyles.icons[iconIndex];

  Color get color => CategoryStyles.colors[colorIndex];

  Map<String, dynamic> toMap() {
    return {'name': name, 'icon': iconIndex, 'color': colorIndex};
  }

  static Category fromMap(Map<String, dynamic> map) {
    return Category(
      id: map['id'],
      name: map['name'],
      iconIndex: map['icon'],
      colorIndex: map['color'],
    );
  }
}

Category findCategory(List<Category> categories, int id) {
  for (Category category in categories) {
    if (category.id == id) {
      return category;
    }
  }
  return categories[0];
}
