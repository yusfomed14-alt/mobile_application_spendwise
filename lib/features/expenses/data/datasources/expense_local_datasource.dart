import 'package:sqflite/sqflite.dart';

import '../../../../core/database/spendwise_database.dart';
import '../../../../core/utils/date_utils.dart';
import '../../domain/entities/category_total.dart';
import '../../domain/entities/expense_filter.dart';
import '../models/expense_model.dart';

/// Local SQLite datasource for expenses and aggregations.
class ExpenseLocalDatasource {
  const ExpenseLocalDatasource(this._database);

  final SpendWiseDatabase _database;

  Future<ExpenseModel> insertExpense(ExpenseModel model) async {
    final db = await _database.database;
    final map = model.toMap()..remove('id');
    final id = await db.insert(
      'expenses',
      map,
      conflictAlgorithm: ConflictAlgorithm.abort,
    );
    return ExpenseModel(
      id: id,
      title: model.title,
      amount: model.amount,
      categoryId: model.categoryId,
      date: model.date,
      note: model.note,
      createdAt: model.createdAt,
      updatedAt: model.updatedAt,
    );
  }

  Future<ExpenseModel> updateExpense(ExpenseModel model) async {
    final db = await _database.database;
    await db.update(
      'expenses',
      {
        'title': model.title,
        'amount': model.amount,
        'category_id': model.categoryId,
        'date': AppDateUtils.dateKey(model.date),
        'note': model.note,
        'updated_at': model.updatedAt.toIso8601String(),
      },
      where: 'id = ?',
      whereArgs: [model.id],
    );
    return model;
  }

  Future<int> deleteExpense(int id) async {
    final db = await _database.database;
    return db.delete('expenses', where: 'id = ?', whereArgs: [id]);
  }

  Future<List<ExpenseModel>> getExpensesByMonth(String monthKey) async {
    final db = await _database.database;
    final bounds = AppDateUtils.monthBounds(monthKey);
    final rows = await db.query(
      'expenses',
      where: 'date >= ? AND date <= ?',
      whereArgs: [bounds.start, bounds.end],
      orderBy: 'date DESC, id DESC',
    );
    return rows.map(ExpenseModel.fromMap).toList();
  }

  Future<double> getMonthTotal(String monthKey) async {
    final db = await _database.database;
    final bounds = AppDateUtils.monthBounds(monthKey);
    final rows = await db.rawQuery(
      'SELECT COALESCE(SUM(amount), 0.0) AS total FROM expenses WHERE date >= ? AND date <= ?',
      [bounds.start, bounds.end],
    );
    return (rows.first['total'] as num?)?.toDouble() ?? 0.0;
  }

  Future<List<CategoryTotal>> getCategoryTotals(String monthKey) async {
    final db = await _database.database;
    final bounds = AppDateUtils.monthBounds(monthKey);
    final rows = await db.rawQuery(
      '''
      SELECT c.id AS category_id,
             c.name AS category_name,
             c.icon_key,
             c.color_value,
             COALESCE(SUM(e.amount), 0.0) AS total_amount,
             COUNT(e.id) AS expense_count
      FROM expenses e
      INNER JOIN categories c ON c.id = e.category_id
      WHERE e.date >= ? AND e.date <= ?
      GROUP BY c.id, c.name, c.icon_key, c.color_value
      ORDER BY total_amount DESC, c.name ASC
      ''',
      [bounds.start, bounds.end],
    );

    final monthTotal = rows.fold<double>(
      0.0,
      (sum, row) => sum + ((row['total_amount'] as num?)?.toDouble() ?? 0.0),
    );

    return rows.map((row) {
      final totalAmount = (row['total_amount'] as num?)?.toDouble() ?? 0.0;
      final pct = monthTotal > 0 ? (totalAmount / monthTotal) * 100.0 : 0.0;
      return CategoryTotal(
        categoryId: row['category_id'] as int,
        categoryName: row['category_name'] as String,
        iconKey: row['icon_key'] as String,
        colorValue: row['color_value'] as int,
        totalAmount: totalAmount,
        expenseCount: (row['expense_count'] as num?)?.toInt() ?? 0,
        percentage: pct,
      );
    }).toList();
  }

  Future<List<ExpenseModel>> searchExpenses(ExpenseFilter filter) async {
    final db = await _database.database;
    final clauses = <String>[];
    final args = <Object?>[];

    final q = filter.query?.trim();
    if (q != null && q.isNotEmpty) {
      clauses.add(
        '(LOWER(title) LIKE ? OR LOWER(COALESCE(note, \'\')) LIKE ?)',
      );
      final pattern = '%${q.toLowerCase()}%';
      args.add(pattern);
      args.add(pattern);
    }
    if (filter.categoryId != null) {
      clauses.add('category_id = ?');
      args.add(filter.categoryId);
    }
    if (filter.startDate != null) {
      clauses.add('date >= ?');
      args.add(AppDateUtils.dateKey(filter.startDate!));
    }
    if (filter.endDate != null) {
      clauses.add('date <= ?');
      args.add(AppDateUtils.dateKey(filter.endDate!));
    }

    final rows = await db.query(
      'expenses',
      where: clauses.isEmpty ? null : clauses.join(' AND '),
      whereArgs: args.isEmpty ? null : args,
      orderBy: 'date DESC, id DESC',
    );
    return rows.map(ExpenseModel.fromMap).toList();
  }

  Future<List<ExpenseModel>> getAllExpenses() async {
    final db = await _database.database;
    final rows = await db.query('expenses', orderBy: 'date DESC, id DESC');
    return rows.map(ExpenseModel.fromMap).toList();
  }
}
