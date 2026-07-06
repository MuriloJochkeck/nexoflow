import 'package:flutter/material.dart';
import '../constants/expense_categories.dart';
import '../database/expense_dao.dart';
import '../models/expense.dart';

class AppProvider with ChangeNotifier {
  final ExpenseDao _expenseDao = ExpenseDao();
  final CustomCategoryDao _customCategoryDao = CustomCategoryDao();

  List<Expense> _expenses = [];
  List<String> _customCategories = [];
  bool _isDarkMode = false;
  bool _isLoading = true;

  List<Expense> get expenses => _expenses;
  List<String> get customCategories => List.unmodifiable(_customCategories);
  List<String> get allCategories => ExpenseCategories.allAvailable(_customCategories);
  bool get isDarkMode => _isDarkMode;
  bool get isLoading => _isLoading;

  AppProvider() {
    _loadData();
  }

  Future<void> _loadData() async {
    _expenses = await _expenseDao.getAll();
    _customCategories = await _customCategoryDao.getAll();
    _isLoading = false;
    notifyListeners();
  }

  Future<void> addCustomCategory(String name) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;
    if (ExpenseCategories.isPredefined(trimmed) || _customCategories.contains(trimmed)) return;

    await _customCategoryDao.insert(trimmed);
    _customCategories.add(trimmed);
    notifyListeners();
  }

  Future<void> editCustomCategory(String oldName, String newName) async {
    final trimmedOld = oldName.trim();
    final trimmedNew = newName.trim();
    if (trimmedOld == trimmedNew || trimmedNew.isEmpty) return;
    if (ExpenseCategories.isPredefined(trimmedNew) || _customCategories.contains(trimmedNew)) return;

    await _customCategoryDao.update(trimmedOld, trimmedNew);
    await _expenseDao.updateCategory(trimmedOld, trimmedNew);
    
    final index = _customCategories.indexOf(trimmedOld);
    if (index != -1) {
      _customCategories[index] = trimmedNew;
    }
    
    for (int i = 0; i < _expenses.length; i++) {
      if (_expenses[i].category == trimmedOld) {
        _expenses[i] = _expenses[i].copyWith(category: trimmedNew);
      }
    }
    notifyListeners();
  }

  Future<void> deleteCustomCategory(String name) async {
    await _customCategoryDao.delete(name);
    _customCategories.remove(name);
    notifyListeners();
  }

  Future<void> addExpense(Expense expense) async {
    final id = await _expenseDao.insert(expense);
    _expenses.add(expense.copyWith(id: id));

    if (!ExpenseCategories.isPredefined(expense.category)) {
      await addCustomCategory(expense.category);
    }
    notifyListeners();
  }

  Future<void> updateExpense(Expense currentExpense, Expense updatedExpense) async {
    final index = _expenses.indexWhere((e) => e.id == currentExpense.id);
    if (index == -1) return;

    final toSave = updatedExpense.copyWith(id: currentExpense.id);
    await _expenseDao.update(toSave);
    _expenses[index] = toSave;

    if (!ExpenseCategories.isPredefined(toSave.category)) {
      await addCustomCategory(toSave.category);
    }
    notifyListeners();
  }

  Future<void> removeExpense(Expense expense) async {
    if (expense.id != null) {
      await _expenseDao.delete(expense.id!);
    }
    _expenses.removeWhere((e) => e.id == expense.id);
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