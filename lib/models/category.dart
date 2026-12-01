import 'package:flutter/material.dart';

import '../theme.dart';

class Category {
  final int? id;
  final String name;
  final String iconName;
  final int colorValue;

  const Category({
    this.id,
    required this.name,
    required this.iconName,
    required this.colorValue,
  });

  IconData get icon => CategoryStyles.icons[iconName] ?? Icons.label;

  Color get color => Color(colorValue);

  Category withId(int newId) {
    return Category(
      id: newId,
      name: name,
      iconName: iconName,
      colorValue: colorValue,
    );
  }

  Map<String, Object?> toMap() {
    return {'id': id, 'name': name, 'icon': iconName, 'color': colorValue};
  }

  factory Category.fromMap(Map<String, Object?> map) {
    return Category(
      id: map['id'] as int,
      name: map['name'] as String,
      iconName: map['icon'] as String,
      colorValue: map['color'] as int,
    );
  }

  @override
  bool operator ==(Object other) => other is Category && other.id == id;

  @override
  int get hashCode => id.hashCode;
}
