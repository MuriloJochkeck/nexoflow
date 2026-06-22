import 'package:flutter/material.dart';
import '../constants/expense_categories.dart';
import '../models/expense.dart';

class AppProvider with ChangeNotifier {
  final List<Expense> _expenses = [
    Expense(value: 50.0, category: 'Alimentação', date: DateTime.now(), description: 'Jantar'),
    Expense(value: 20.0, category: 'Transporte', date: DateTime.now(), description: 'Ônibus'),
    Expense(value: 100.0, category: 'Lazer', date: DateTime.now().subtract(const Duration(days: 2)), description: 'Cinema'),
  ];
  final List<String> _customCategories = [];
  bool _isDarkMode = false;

  List<Expense> get expenses => _expenses;
  List<String> get customCategories => List.unmodifiable(_customCategories);
  List<String> get allCategories => ExpenseCategories.allAvailable(_customCategories);
  bool get isDarkMode => _isDarkMode;

  void addCustomCategory(String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;
    if (ExpenseCategories.isPredefined(trimmed) || _customCategories.contains(trimmed)) return;
    _customCategories.add(trimmed);
    notifyListeners();
  }

  void addExpense(Expense expense) {
    _expenses.add(expense);
    if (!ExpenseCategories.isPredefined(expense.category)) {
      addCustomCategory(expense.category);
    }
    notifyListeners();
  }

  void updateExpense(Expense currentExpense, Expense updatedExpense) {
    final index = _expenses.indexOf(currentExpense);
    if (index == -1) return;

    _expenses[index] = updatedExpense;
    if (!ExpenseCategories.isPredefined(updatedExpense.category)) {
      addCustomCategory(updatedExpense.category);
    }
    notifyListeners();
  }

  void removeExpense(Expense expense) {
    _expenses.remove(expense);
    notifyListeners();
  }

  List<Expense> get expensesThisMonth {
    final now = DateTime.now();
    final monthlyExpenses = _expenses
        .where((e) => e.date.year == now.year && e.date.month == now.month)
        .toList()
      ..sort((a, b) => b.date.compareTo(a.date));
    return monthlyExpenses;
  }

  void toggleTheme() {
    _isDarkMode = !_isDarkMode;
    notifyListeners();
  }

  double get totalExpensesThisMonth {
    final now = DateTime.now();
    return _expenses
        .where((e) => e.date.year == now.year && e.date.month == now.month)
        .fold(0.0, (sum, e) => sum + e.value);
  }

  double get totalExpensesLastMonth {
    final now = DateTime.now();
    final lastMonth = DateTime(now.year, now.month - 1, 1);
    return _expenses
        .where((e) => e.date.year == lastMonth.year && e.date.month == lastMonth.month)
        .fold(0.0, (sum, e) => sum + e.value);
  }

  Map<String, double> get expensesByCategory {
    final now = DateTime.now();
    final monthlyExpenses = _expenses
        .where((e) => e.date.year == now.year && e.date.month == now.month);
    final map = <String, double>{};
    for (var e in monthlyExpenses) {
      map[e.category] = (map[e.category] ?? 0) + e.value;
    }
    return map;
  }

  String get biggestExpenseCategory {
    final byCategory = expensesByCategory;
    if (byCategory.isEmpty) return 'Nenhum';
    return byCategory.entries.reduce((a, b) => a.value > b.value ? a : b).key;
  }

  double get expenseIncreasePercentage {
    final thisMonth = totalExpensesThisMonth;
    final lastMonth = totalExpensesLastMonth;
    if (lastMonth == 0) return 0;
    return ((thisMonth - lastMonth) / lastMonth) * 100;
  }

  String get financialInsight {
    final byCategory = expensesByCategory;
    if (byCategory.isEmpty) return 'Adicione gastos para ver insights.';

    final weekendExpenses = _expenses
        .where((e) => e.date.weekday >= 6)
        .fold(0.0, (sum, e) => sum + e.value);
    final weekdayExpenses = _expenses
        .where((e) => e.date.weekday < 6)
        .fold(0.0, (sum, e) => sum + e.value);

    if (weekendExpenses > weekdayExpenses) {
      return 'Você gasta mais aos finais de semana.';
    } else {
      return 'Seus gastos são maiores durante a semana.';
    }
  }
}
