import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

DateTime today() => DateUtils.dateOnly(DateTime.now());

String formatNumber(double amount, {bool cents = false}) {
  return NumberFormat(cents ? '#,##0.00' : '#,##0').format(amount);
}

String formatQar(double amount, {bool cents = false}) {
  return 'QAR ${formatNumber(amount, cents: cents)}';
}

double? parseAmount(String text) {
  return double.tryParse(text.replaceAll(',', '').trim());
}

String toDatabaseDate(DateTime date) => DateFormat('yyyy-MM-dd').format(date);

String dayLabel(DateTime date) {
  final now = today();
  if (DateUtils.isSameDay(date, now)) return 'Today';
  if (DateUtils.isSameDay(date, now.subtract(const Duration(days: 1)))) {
    return 'Yesterday';
  }
  return DateFormat('EEE, MMM d').format(date);
}

String dateFieldLabel(DateTime date) {
  if (DateUtils.isSameDay(date, today())) {
    return 'Today, ${DateFormat('MMM d').format(date)}';
  }
  return DateFormat('MMM d, y').format(date);
}
