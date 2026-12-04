import '../models/category.dart';
import '../models/expense.dart';

class CategoryTotal {
  Category category;
  double amount;

  CategoryTotal(this.category, this.amount);
}

List<Expense> expensesBetween(
  List<Expense> expenses,
  DateTime start,
  DateTime end,
) {
  List<Expense> result = [];
  for (Expense expense in expenses) {
    if (!expense.date.isBefore(start) && expense.date.isBefore(end)) {
      result.add(expense);
    }
  }
  return result;
}

List<Expense> expensesThisMonth(List<Expense> expenses, DateTime now) {
  DateTime start = DateTime(now.year, now.month, 1);
  DateTime end = DateTime(now.year, now.month + 1, 1);
  return expensesBetween(expenses, start, end);
}

List<Expense> notNeededExpenses(List<Expense> expenses) {
  List<Expense> result = [];
  for (Expense expense in expenses) {
    if (!expense.isNeeded) {
      result.add(expense);
    }
  }
  return result;
}

double totalOf(List<Expense> expenses) {
  double total = 0;
  for (Expense expense in expenses) {
    total += expense.amount;
  }
  return total;
}

double totalForCategory(List<Expense> expenses, int categoryId) {
  double total = 0;
  for (Expense expense in expenses) {
    if (expense.category.id == categoryId) {
      total += expense.amount;
    }
  }
  return total;
}

List<CategoryTotal> categoryTotals(
  List<Expense> expenses,
  List<Category> categories,
) {
  List<CategoryTotal> result = [];
  for (Category category in categories) {
    double total = totalForCategory(expenses, category.id!);
    if (total > 0) {
      int index = 0;
      while (index < result.length && result[index].amount >= total) {
        index++;
      }
      result.insert(index, CategoryTotal(category, total));
    }
  }
  return result;
}
