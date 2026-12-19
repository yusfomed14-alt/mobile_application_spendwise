import 'package:sqflite/sqflite.dart';

import '../../../../core/database/spendwise_database.dart';
import '../models/category_model.dart';

/// Local SQLite datasource for categories.
class CategoryLocalDatasource {
  const CategoryLocalDatasource(this._database);

  final SpendWiseDatabase _database;

  Future<List<CategoryModel>> getCategories() async {
    final db = await _database.database;
    final rows = await db.query(
      'categories',
      orderBy: 'is_default DESC, id ASC',
    );
    return rows.map(CategoryModel.fromMap).toList();
  }

  Future<CategoryModel?> getCategoryById(int id) async {
    final db = await _database.database;
    final rows = await db.query(
      'categories',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return CategoryModel.fromMap(rows.first);
  }

  Future<CategoryModel> insertCategory(CategoryModel model) async {
    final db = await _database.database;
    final id = await db.insert(
      'categories',
      model.toMap(),
      conflictAlgorithm: ConflictAlgorithm.abort,
    );
    return CategoryModel(
      id: id,
      name: model.name,
      iconKey: model.iconKey,
      colorValue: model.colorValue,
      isDefault: model.isDefault,
      createdAt: model.createdAt,
    );
  }

  Future<CategoryModel> updateCategory(CategoryModel model) async {
    final db = await _database.database;
    await db.update(
      'categories',
      {
        'name': model.name,
        'icon_key': model.iconKey,
        'color_value': model.colorValue,
      },
      where: 'id = ?',
      whereArgs: [model.id],
      conflictAlgorithm: ConflictAlgorithm.abort,
    );
    return model;
  }

  Future<int> countExpensesForCategory(int categoryId) async {
    final db = await _database.database;
    final rows = await db.rawQuery(
      'SELECT COUNT(*) AS cnt FROM expenses WHERE category_id = ?',
      [categoryId],
    );
    return Sqflite.firstIntValue(rows) ?? 0;
  }

  Future<int> deleteCategory(int id) async {
    final db = await _database.database;
    return db.delete('categories', where: 'id = ?', whereArgs: [id]);
  }
}
