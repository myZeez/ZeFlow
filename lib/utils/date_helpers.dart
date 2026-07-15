import 'dart:math' as math;
import '../models/expense.dart';

String makeMonthKey(DateTime value) {
  return '${value.year.toString().padLeft(4, '0')}-${value.month.toString().padLeft(2, '0')}';
}

String monthLabel(String monthKey) {
  const months = [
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
  final parts = monthKey.split('-');
  if (parts.length != 2) {
    return monthKey;
  }
  final month = int.tryParse(parts[1]) ?? 1;
  final year = parts[0];
  return '${months[(month - 1).clamp(0, 11)]} $year';
}

List<double> weeklyExpenseValues(
  List<Expense> expenses, {
  required String monthKey,
  required int week,
}) {
  final values = List<double>.filled(7, 0);
  final start = weekStartDay(week);
  final end = weekEndDay(monthKey, week);
  for (final expense in expenses) {
    if (makeMonthKey(expense.createdAt) != monthKey) {
      continue;
    }
    if (expense.createdAt.day < start || expense.createdAt.day > end) {
      continue;
    }
    values[expense.createdAt.weekday - 1] += expense.amount / 1000;
  }
  return values;
}

List<Expense> expensesForWeek(
  List<Expense> expenses, {
  required String monthKey,
  required int week,
}) {
  final start = weekStartDay(week);
  final end = weekEndDay(monthKey, week);
  return expenses.where((expense) {
    if (makeMonthKey(expense.createdAt) != monthKey) {
      return false;
    }
    return expense.createdAt.day >= start && expense.createdAt.day <= end;
  }).toList();
}

int currentWeekExpenseTotal(List<Expense> expenses) {
  final now = DateTime.now();
  final monthKey = makeMonthKey(now);
  final week = weekOfMonth(now.day);
  final start = weekStartDay(week);
  final end = weekEndDay(monthKey, week);

  return expenses.fold<int>(0, (total, expense) {
    if (makeMonthKey(expense.createdAt) != monthKey) {
      return total;
    }
    if (expense.createdAt.day < start || expense.createdAt.day > end) {
      return total;
    }
    return total + expense.amount;
  });
}

int defaultHistoryWeek(String monthKey, List<Expense> expenses) {
  final now = DateTime.now();
  if (makeMonthKey(now) == monthKey) {
    return weekOfMonth(now.day);
  }
  if (expenses.isEmpty) {
    return 1;
  }
  final latestExpense = expenses.reduce(
    (latest, expense) =>
        expense.createdAt.isAfter(latest.createdAt) ? expense : latest,
  );
  return math.min(
    weeksInMonth(monthKey),
    math.max(1, weekOfMonth(latestExpense.createdAt.day)),
  );
}

int weeksInMonth(String monthKey) {
  final monthStart = monthStartFromKey(monthKey);
  final lastDay = DateTime(monthStart.year, monthStart.month + 1, 0).day;
  return weekOfMonth(lastDay);
}

int weekOfMonth(int day) {
  return ((math.max(1, day) - 1) ~/ 7) + 1;
}

int weekStartDay(int week) {
  return ((math.max(1, week) - 1) * 7) + 1;
}

int weekEndDay(String monthKey, int week) {
  final monthStart = monthStartFromKey(monthKey);
  final lastDay = DateTime(monthStart.year, monthStart.month + 1, 0).day;
  return math.min(lastDay, math.max(1, week) * 7);
}

DateTime monthStartFromKey(String monthKey) {
  final parts = monthKey.split('-');
  if (parts.length != 2) {
    return DateTime(DateTime.now().year, DateTime.now().month);
  }
  final year = int.tryParse(parts[0]) ?? DateTime.now().year;
  final month = int.tryParse(parts[1]) ?? DateTime.now().month;
  return DateTime(year, math.min(12, math.max(1, month)));
}
