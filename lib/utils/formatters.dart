const List<String> monthNames = [
  'January',
  'February',
  'March',
  'April',
  'May',
  'June',
  'July',
  'August',
  'September',
  'October',
  'November',
  'December',
];

const List<String> shortMonthNames = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];

const List<String> dayNames = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

DateTime today() {
  DateTime now = DateTime.now();
  return DateTime(now.year, now.month, now.day);
}

String toDatabaseDate(DateTime date) {
  return date.toString().substring(0, 10);
}

String formatNumber(double value) {
  if (value == value.toInt()) {
    return value.toInt().toString();
  }
  return value.toStringAsFixed(2);
}

String formatQar(double amount) {
  return 'QAR ${formatNumber(amount)}';
}

String shortDate(DateTime date) {
  return '${shortMonthNames[date.month - 1]} ${date.day}';
}

String fullDate(DateTime date) {
  return '${shortDate(date)}, ${date.year}';
}

bool isSameDay(DateTime a, DateTime b) {
  return a.year == b.year && a.month == b.month && a.day == b.day;
}

String dayLabel(DateTime date) {
  DateTime now = today();
  if (isSameDay(date, now)) return 'Today';
  if (isSameDay(date, DateTime(now.year, now.month, now.day - 1))) {
    return 'Yesterday';
  }
  return '${dayNames[date.weekday - 1]}, ${shortDate(date)}';
}
