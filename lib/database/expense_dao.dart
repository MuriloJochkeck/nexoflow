import 'package:sqflite/sqflite.dart';
import '../database/db.dart';
import '../models/expense.dart';

class ExpenseDao {
  final dbHelper = DatabaseHelper.instance;

  Future<int> insert(Expense expense) async {
    final db = await dbHelper.database;
    return db.insert('expenses', expense.toMap());
  }

  Future<int> update(Expense expense) async {
    final db = await dbHelper.database;
    return db.update(
      'expenses',
      expense.toMap(),
      where: 'id = ?',
      whereArgs: [expense.id],
    );
  }

  Future<int> delete(int id) async {
    final db = await dbHelper.database;
    return db.delete('expenses', where: 'id = ?', whereArgs: [id]);
  }

  Future<int> updateCategory(String oldName, String newName) async {
    final db = await dbHelper.database;
    return db.update(
      'expenses',
      {'category': newName},
      where: 'category = ?',
      whereArgs: [oldName],
    );
  }

  Future<List<Expense>> getAll() async {
    final db = await dbHelper.database;
    final result = await db.query('expenses', orderBy: 'date DESC');
    return result.map((map) => Expense.fromMap(map)).toList();
  }
}

class CustomCategoryDao {
  final dbHelper = DatabaseHelper.instance;

  Future<void> insert(String name) async {
    final db = await dbHelper.database;
    await db.insert(
      'custom_categories',
      {'name': name},
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );
  }

  Future<void> update(String oldName, String newName) async {
    final db = await dbHelper.database;
    await db.update(
      'custom_categories',
      {'name': newName},
      where: 'name = ?',
      whereArgs: [oldName],
    );
  }

  Future<void> delete(String name) async {
    final db = await dbHelper.database;
    await db.delete('custom_categories', where: 'name = ?', whereArgs: [name]);
  }

  Future<List<String>> getAll() async {
    final db = await dbHelper.database;
    final result = await db.query('custom_categories');
    return result.map((map) => map['name'] as String).toList();
  }
}