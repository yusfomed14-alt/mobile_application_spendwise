import 'package:sqflite/sqflite.dart';

import '../../../../core/errors/failures.dart';
import '../../../../core/errors/result.dart';
import '../../domain/entities/budget.dart';
import '../../domain/repositories/budget_repository.dart';
import '../datasources/budget_local_datasource.dart';

class BudgetRepositoryImpl implements BudgetRepository {
  const BudgetRepositoryImpl(this._datasource);

  final BudgetLocalDatasource _datasource;

  @override
  Future<Result<List<Budget>>> getBudgetsByMonth(String monthKey) async {
    try {
      final list = await _datasource.getBudgetsByMonth(monthKey);
      return Success(list);
    } on DatabaseException catch (e) {
      return Failure(DatabaseFailure('Failed to load budgets: $e'));
    }
  }

  @override
  Future<Result<Budget?>> getMonthlyBudget(String monthKey) async {
    try {
      final budget = await _datasource.getMonthlyBudget(monthKey);
      return Success(budget);
    } on DatabaseException catch (e) {
      return Failure(DatabaseFailure('Failed to load monthly budget: $e'));
    }
  }

  @override
  Future<Result<Budget>> upsertBudget({
    required String monthKey,
    int? categoryId,
    required double amount,
  }) async {
    try {
      final budget = await _datasource.upsertBudget(
        monthKey: monthKey,
        categoryId: categoryId,
        amount: amount,
      );
      return Success(budget);
    } on DatabaseException catch (e) {
      return Failure(DatabaseFailure('Failed to save budget: $e'));
    }
  }

  @override
  Future<Result<void>> deleteBudget(int id) async {
    try {
      final count = await _datasource.deleteBudget(id);
      if (count == 0) {
        return const Failure(NotFoundFailure('Budget not found.'));
      }
      return const Success(null);
    } on DatabaseException catch (e) {
      return Failure(DatabaseFailure('Failed to delete budget: $e'));
    }
  }
}
