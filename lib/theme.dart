import 'package:flutter/material.dart';

class AppColors {
  static const primary = Color(0xFF2563EB);
  static const background = Color(0xFFF8FAFC);
  static const warning = Color(0xFFF59E0B);
  static const warningContainer = Color(0xFFFEF3C7);
  static const warningText = Color(0xFFB45309);
  static const danger = Color(0xFFDC2626);
  static const success = Color(0xFF15803D);

  static const food = Color(0xFFF97316);
  static const transport = Color(0xFF0EA5E9);
  static const shopping = Color(0xFFA855F7);
  static const bills = Color(0xFF6366F1);
  static const entertainment = Color(0xFFEC4899);
  static const health = Color(0xFF10B981);
  static const other = Color(0xFF64748B);
}

final appTheme = ThemeData(
  fontFamily: 'Roboto',
  colorScheme: ColorScheme.fromSeed(
    seedColor: AppColors.primary,
    primary: AppColors.primary,
    surface: Colors.white,
    error: AppColors.danger,
  ),
  scaffoldBackgroundColor: AppColors.background,
  appBarTheme: const AppBarTheme(
    backgroundColor: AppColors.background,
    scrolledUnderElevation: 0,
  ),
  cardTheme: const CardThemeData(
    margin: EdgeInsets.zero,
    clipBehavior: Clip.antiAlias,
  ),
  inputDecorationTheme: const InputDecorationTheme(
    filled: true,
    fillColor: Colors.white,
    border: OutlineInputBorder(
      borderRadius: BorderRadius.all(Radius.circular(12)),
    ),
  ),
);

class CategoryStyles {
  static const icons = {
    'bills': Icons.receipt_long,
    'food': Icons.restaurant,
    'transport': Icons.directions_bus,
    'shopping': Icons.shopping_bag,
    'entertainment': Icons.movie,
    'health': Icons.favorite,
    'other': Icons.more_horiz,
    'fitness': Icons.fitness_center,
    'education': Icons.school,
    'travel': Icons.flight,
  };

  static const colors = [
    AppColors.bills,
    AppColors.food,
    AppColors.transport,
    AppColors.shopping,
    AppColors.entertainment,
    AppColors.health,
    AppColors.other,
  ];
}
