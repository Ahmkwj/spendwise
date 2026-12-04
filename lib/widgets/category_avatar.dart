import 'package:flutter/material.dart';

import '../models/category.dart';

class CategoryAvatar extends StatelessWidget {
  final Category category;

  const CategoryAvatar({super.key, required this.category});

  @override
  Widget build(BuildContext context) {
    return CircleAvatar(
      backgroundColor: category.color,
      child: Icon(category.icon, color: Colors.white, size: 20),
    );
  }
}
