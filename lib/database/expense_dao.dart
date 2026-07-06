import 'package:sqflite/sqflite.dart';
import '../database/db.dart';
import '../models/expense.dart';

/// Data Access Object (DAO) responsável por abstrair as operações de banco de dados
/// relacionadas às Despesas (Expenses).
class ExpenseDao {
  /// Referência para a instância singleton do ajudante de banco de dados.
  final dbHelper = DatabaseHelper.instance;

  /// Insere uma nova [expense] no banco de dados.
  /// 
  /// Retorna o ID do registro inserido.
  Future<int> insert(Expense expense) async {
    final db = await dbHelper.database;
    return db.insert('expenses', expense.toMap());
  }

  /// Atualiza os dados de uma [expense] existente no banco de dados.
  /// A identificação do registro a ser atualizado é feita pelo `id` da despesa.
  /// 
  /// Retorna o número de linhas afetadas.
  Future<int> update(Expense expense) async {
    final db = await dbHelper.database;
    return db.update(
      'expenses',
      expense.toMap(),
      where: 'id = ?',
      whereArgs: [expense.id],
    );
  }

  /// Remove uma despesa do banco de dados baseada no seu [id].
  /// 
  /// Retorna o número de linhas afetadas.
  Future<int> delete(int id) async {
    final db = await dbHelper.database;
    return db.delete('expenses', where: 'id = ?', whereArgs: [id]);
  }

  /// Atualiza o nome de uma categoria em todos os registros de despesas existentes.
  /// Útil quando o usuário renomeia uma categoria personalizada.
  /// 
  /// [oldName] Nome atual da categoria.
  /// [newName] Novo nome da categoria.
  Future<int> updateCategory(String oldName, String newName) async {
    final db = await dbHelper.database;
    return db.update(
      'expenses',
      {'category': newName},
      where: 'category = ?',
      whereArgs: [oldName],
    );
  }

  /// Busca todas as despesas cadastradas no banco de dados.
  /// 
  /// Retorna uma lista de objetos [Expense] ordenados pela data de forma decrescente (mais recentes primeiro).
  Future<List<Expense>> getAll() async {
    final db = await dbHelper.database;
    final result = await db.query('expenses', orderBy: 'date DESC');
    return result.map((map) => Expense.fromMap(map)).toList();
  }
}

/// Data Access Object (DAO) responsável pelas operações de banco de dados
/// relacionadas às Categorias Personalizadas criadas pelo usuário.
class CustomCategoryDao {
  /// Referência para a instância singleton do ajudante de banco de dados.
  final dbHelper = DatabaseHelper.instance;

  /// Insere uma nova categoria personalizada com o [name] especificado.
  /// Caso a categoria já exista, o conflito é ignorado (`ConflictAlgorithm.ignore`).
  Future<void> insert(String name) async {
    final db = await dbHelper.database;
    await db.insert(
      'custom_categories',
      {'name': name},
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );
  }

  /// Atualiza o nome de uma categoria personalizada existente.
  /// 
  /// [oldName] Nome atual da categoria a ser alterada.
  /// [newName] Novo nome para a categoria.
  Future<void> update(String oldName, String newName) async {
    final db = await dbHelper.database;
    await db.update(
      'custom_categories',
      {'name': newName},
      where: 'name = ?',
      whereArgs: [oldName],
    );
  }

  /// Remove uma categoria personalizada do banco de dados pelo seu [name].
  Future<void> delete(String name) async {
    final db = await dbHelper.database;
    await db.delete('custom_categories', where: 'name = ?', whereArgs: [name]);
  }

  /// Busca todas as categorias personalizadas salvas.
  /// 
  /// Retorna uma lista de strings com os nomes das categorias.
  Future<List<String>> getAll() async {
    final db = await dbHelper.database;
    final result = await db.query('custom_categories');
    return result.map((map) => map['name'] as String).toList();
  }
}