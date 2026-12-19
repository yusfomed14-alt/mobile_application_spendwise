import '../../../../core/database/spendwise_database.dart';
import '../models/budget_model.dart';

/// Local SQLite datasource for budgets.
class BudgetLocalDatasource {
  const BudgetLocalDatasource(this._database);

  final SpendWiseDatabase _database;

  Future<List<BudgetModel>> getBudgetsByMonth(String monthKey) async {
    final db = await _database.database;
    final rows = await db.query(
      'budgets',
      where: 'month = ?',
      whereArgs: [monthKey],
      orderBy: 'category_id IS NOT NULL, category_id ASC',
    );
    return rows.map(BudgetModel.fromMap).toList();
  }

  Future<BudgetModel?> getMonthlyBudget(String monthKey) async {
    final db = await _database.database;
    final rows = await db.query(
      'budgets',
      where: 'month = ? AND category_id IS NULL',
      whereArgs: [monthKey],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return BudgetModel.fromMap(rows.first);
  }

  Future<BudgetModel> upsertBudget({
    required String monthKey,
    int? categoryId,
    required double amount,
  }) async {
    final db = await _database.database;
    final now = DateTime.now();
    final nowIso = now.toIso8601String();

    return db.transaction((txn) async {
      final existing = categoryId == null
          ? await txn.query(
              'budgets',
              where: 'month = ? AND category_id IS NULL',
              whereArgs: [monthKey],
              limit: 1,
            )
          : await txn.query(
              'budgets',
              where: 'month = ? AND category_id = ?',
              whereArgs: [monthKey, categoryId],
              limit: 1,
            );

      if (existing.isNotEmpty) {
        final existingId = existing.first['id'] as int;
        final createdAt = DateTime.parse(
          existing.first['created_at'] as String,
        );
        await txn.update(
          'budgets',
          {'amount': amount, 'updated_at': nowIso},
          where: 'id = ?',
          whereArgs: [existingId],
        );
        return BudgetModel(
          id: existingId,
          month: monthKey,
          categoryId: categoryId,
          amount: amount,
          createdAt: createdAt,
          updatedAt: now,
        );
      }

      final id = await txn.insert('budgets', {
        'month': monthKey,
        'category_id': categoryId,
        'amount': amount,
        'created_at': nowIso,
        'updated_at': nowIso,
      });

      return BudgetModel(
        id: id,
        month: monthKey,
        categoryId: categoryId,
        amount: amount,
        createdAt: now,
        updatedAt: now,
      );
    });
  }

  Future<int> deleteBudget(int id) async {
    final db = await _database.database;
    return db.delete('budgets', where: 'id = ?', whereArgs: [id]);
  }
}
