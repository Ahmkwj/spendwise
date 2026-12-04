import 'package:flutter/material.dart';

import '../database/database_helper.dart';
import '../models/category.dart';
import '../theme.dart';

class CategoryFormScreen extends StatefulWidget {
  final Category? category;

  const CategoryFormScreen({super.key, this.category});

  @override
  State<CategoryFormScreen> createState() => _CategoryFormScreenState();
}

class _CategoryFormScreenState extends State<CategoryFormScreen> {
  final nameController = TextEditingController();

  int colorIndex = 0;

  int iconIndex = 0;

  @override
  void initState() {
    super.initState();

    if (widget.category != null) {
      nameController.text = widget.category!.name;
      colorIndex = widget.category!.colorIndex;
      iconIndex = widget.category!.iconIndex;
    }
  }

  @override
  void dispose() {
    nameController.dispose();

    super.dispose();
  }

  List<DropdownMenuItem<int>> colorItems() {
    List<DropdownMenuItem<int>> items = [];
    for (int i = 0; i < CategoryStyles.colors.length; i++) {
      items.add(
        DropdownMenuItem(
          value: i,
          child: Row(
            children: [
              CircleAvatar(
                radius: 10,
                backgroundColor: CategoryStyles.colors[i],
              ),
              const SizedBox(width: 12),
              Text(CategoryStyles.colorNames[i]),
            ],
          ),
        ),
      );
    }
    return items;
  }

  List<DropdownMenuItem<int>> iconItems() {
    List<DropdownMenuItem<int>> items = [];
    for (int i = 0; i < CategoryStyles.icons.length; i++) {
      items.add(
        DropdownMenuItem(
          value: i,
          child: Row(
            children: [
              Icon(CategoryStyles.icons[i]),
              const SizedBox(width: 12),
              Text(CategoryStyles.iconNames[i]),
            ],
          ),
        ),
      );
    }
    return items;
  }

  Future<void> saveCategory() async {
    String name = nameController.text.trim();

    if (name.isEmpty) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Enter a category name')));
      return;
    }

    Category category = Category(
      name: name,
      iconIndex: iconIndex,
      colorIndex: colorIndex,
    );

    if (widget.category == null) {
      category.id = await DatabaseHelper.instance.insertCategory(category);
    } else {
      category.id = widget.category!.id;
      await DatabaseHelper.instance.updateCategory(category.id!, category);
    }

    if (!mounted) return;

    Navigator.pop(context, category);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.category == null ? 'New category' : 'Edit category'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            controller: nameController,
            decoration: const InputDecoration(
              labelText: 'Name',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          const Text('Color', style: TextStyle(fontWeight: FontWeight.bold)),
          DropdownButton<int>(
            value: colorIndex,
            isExpanded: true,
            items: colorItems(),
            onChanged: (value) {
              setState(() {
                colorIndex = value!;
              });
            },
          ),
          const SizedBox(height: 16),
          const Text('Icon', style: TextStyle(fontWeight: FontWeight.bold)),
          DropdownButton<int>(
            value: iconIndex,
            isExpanded: true,
            items: iconItems(),
            onChanged: (value) {
              setState(() {
                iconIndex = value!;
              });
            },
          ),
          const SizedBox(height: 24),
          Center(
            child: CircleAvatar(
              radius: 30,
              backgroundColor: CategoryStyles.colors[colorIndex],
              child: Icon(
                CategoryStyles.icons[iconIndex],
                color: Colors.white,
                size: 30,
              ),
            ),
          ),
          const SizedBox(height: 24),
          ElevatedButton(onPressed: saveCategory, child: const Text('Save')),
        ],
      ),
    );
  }
}
