import 'package:flutter/material.dart';
import '../constants/expense_categories.dart';
import '../database/expense_dao.dart';
import '../models/expense.dart';

/// Gerenciador de estado principal da aplicação, utilizando o padrão Provider.
/// Estende [ChangeNotifier] para poder notificar os widgets ouvintes sobre mudanças.
class AppProvider with ChangeNotifier {
  // Instâncias dos DAOs para comunicação com o banco de dados
  final ExpenseDao _expenseDao = ExpenseDao();
  final CustomCategoryDao _customCategoryDao = CustomCategoryDao();

  // Variáveis de estado privadas
  List<Expense> _expenses = [];
  List<String> _customCategories = [];
  bool _isDarkMode = false;
  bool _isLoading = true;

  /// Retorna a lista de todas as despesas cadastradas em memória.
  List<Expense> get expenses => _expenses;

  /// Retorna a lista de categorias personalizadas cadastradas pelo usuário.
  /// Retorna uma lista não modificável para garantir que as alterações sejam
  /// feitas apenas através dos métodos apropriados do Provider.
  List<String> get customCategories => List.unmodifiable(_customCategories);

  /// Retorna todas as categorias disponíveis, unindo as predefinidas com as personalizadas.
  List<String> get allCategories => ExpenseCategories.allAvailable(_customCategories);

  /// Indica se o tema escuro está ativado.
  bool get isDarkMode => _isDarkMode;

  /// Indica se o aplicativo ainda está carregando os dados iniciais do banco.
  bool get isLoading => _isLoading;

  /// Construtor: inicia o carregamento dos dados ao instanciar o Provider.
  AppProvider() {
    _loadData();
  }

  /// Carrega as despesas e as categorias personalizadas do banco de dados SQLite.
  Future<void> _loadData() async {
    _expenses = await _expenseDao.getAll();
    _customCategories = await _customCategoryDao.getAll();
    _isLoading = false;
    notifyListeners(); // Avisa a interface que o carregamento terminou
  }

  /// Adiciona uma nova categoria personalizada.
  /// Se a categoria já for predefinida ou já existir, a ação é ignorada.
  Future<void> addCustomCategory(String name) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;
    if (ExpenseCategories.isPredefined(trimmed) || _customCategories.contains(trimmed)) return;

    await _customCategoryDao.insert(trimmed);
    _customCategories.add(trimmed);
    notifyListeners();
  }

  /// Renomeia uma categoria personalizada existente.
  /// 
  /// Além de atualizar a tabela de categorias personalizadas, também atualiza
  /// a categoria associada em todas as despesas já cadastradas.
  Future<void> editCustomCategory(String oldName, String newName) async {
    final trimmedOld = oldName.trim();
    final trimmedNew = newName.trim();
    if (trimmedOld == trimmedNew || trimmedNew.isEmpty) return;
    
    // Impede renomear para um nome já reservado ou existente
    if (ExpenseCategories.isPredefined(trimmedNew) || _customCategories.contains(trimmedNew)) return;

    // Atualiza no banco de dados
    await _customCategoryDao.update(trimmedOld, trimmedNew);
    await _expenseDao.updateCategory(trimmedOld, trimmedNew);
    
    // Atualiza a lista de categorias em memória
    final index = _customCategories.indexOf(trimmedOld);
    if (index != -1) {
      _customCategories[index] = trimmedNew;
    }
    
    // Atualiza as despesas carregadas em memória
    for (int i = 0; i < _expenses.length; i++) {
      if (_expenses[i].category == trimmedOld) {
        _expenses[i] = _expenses[i].copyWith(category: trimmedNew);
      }
    }
    notifyListeners();
  }

  /// Remove uma categoria personalizada do banco e da memória.
  Future<void> deleteCustomCategory(String name) async {
    await _customCategoryDao.delete(name);
    _customCategories.remove(name);
    notifyListeners();
  }

  /// Adiciona uma nova despesa ao banco de dados e à lista em memória.
  /// Se a categoria informada não for predefinida, também a salva como categoria personalizada.
  Future<void> addExpense(Expense expense) async {
    final id = await _expenseDao.insert(expense);
    _expenses.add(expense.copyWith(id: id));

    if (!ExpenseCategories.isPredefined(expense.category)) {
      await addCustomCategory(expense.category);
    }
    notifyListeners();
  }

  /// Atualiza os dados de uma despesa existente.
  Future<void> updateExpense(Expense currentExpense, Expense updatedExpense) async {
    final index = _expenses.indexWhere((e) => e.id == currentExpense.id);
    if (index == -1) return;

    final toSave = updatedExpense.copyWith(id: currentExpense.id);
    await _expenseDao.update(toSave);
    _expenses[index] = toSave;

    // Se mudou para uma categoria nova e não predefinida, adiciona nas customizadas
    if (!ExpenseCategories.isPredefined(toSave.category)) {
      await addCustomCategory(toSave.category);
    }
    notifyListeners();
  }

  /// Remove uma despesa do banco de dados e da memória.
  Future<void> removeExpense(Expense expense) async {
    if (expense.id != null) {
      await _expenseDao.delete(expense.id!);
    }
    _expenses.removeWhere((e) => e.id == expense.id);
    notifyListeners();
  }

  /// Retorna as despesas ocorridas apenas no mês atual, ordenadas da mais recente para a mais antiga.
  List<Expense> get expensesThisMonth {
    final now = DateTime.now();
    final monthlyExpenses = _expenses
        .where((e) => e.date.year == now.year && e.date.month == now.month)
        .toList()
      ..sort((a, b) => b.date.compareTo(a.date));
    return monthlyExpenses;
  }

  /// Alterna entre o modo de tema claro e escuro.
  void toggleTheme() {
    _isDarkMode = !_isDarkMode;
    notifyListeners();
  }

  /// Calcula o valor total de todas as despesas do mês atual.
  double get totalExpensesThisMonth {
    final now = DateTime.now();
    return _expenses
        .where((e) => e.date.year == now.year && e.date.month == now.month)
        .fold(0.0, (sum, e) => sum + e.value);
  }

  /// Calcula o valor total de todas as despesas do mês anterior.
  double get totalExpensesLastMonth {
    final now = DateTime.now();
    final lastMonth = DateTime(now.year, now.month - 1, 1);
    return _expenses
        .where((e) => e.date.year == lastMonth.year && e.date.month == lastMonth.month)
        .fold(0.0, (sum, e) => sum + e.value);
  }

  /// Retorna um mapa contendo o total gasto no mês atual, agrupado por categoria.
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

  /// Determina qual foi a categoria com maior gasto no mês atual.
  String get biggestExpenseCategory {
    final byCategory = expensesByCategory;
    if (byCategory.isEmpty) return 'Nenhum';
    return byCategory.entries.reduce((a, b) => a.value > b.value ? a : b).key;
  }

  /// Calcula o percentual de aumento (ou diminuição) das despesas 
  /// em relação ao mês passado.
  double get expenseIncreasePercentage {
    final thisMonth = totalExpensesThisMonth;
    final lastMonth = totalExpensesLastMonth;
    if (lastMonth == 0) return 0; // Evita divisão por zero
    return ((thisMonth - lastMonth) / lastMonth) * 100;
  }

  /// Gera um insight financeiro simples comparando os gastos entre
  /// dias úteis e finais de semana (sábado e domingo).
  String get financialInsight {
    final byCategory = expensesByCategory;
    if (byCategory.isEmpty) return 'Adicione gastos para ver insights.';

    final weekendExpenses = _expenses
        .where((e) => e.date.weekday >= 6) // 6 = Sábado, 7 = Domingo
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