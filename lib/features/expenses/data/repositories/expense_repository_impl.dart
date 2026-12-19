import 'package:sqflite/sqflite.dart';

import '../../../../core/errors/failures.dart';
import '../../../../core/errors/result.dart';
import '../../domain/entities/category_total.dart';
import '../../domain/entities/expense.dart';
import '../../domain/entities/expense_filter.dart';
import '../../domain/repositories/expense_repository.dart';
import '../datasources/expense_local_datasource.dart';
import '../models/expense_model.dart';

class ExpenseRepositoryImpl implements ExpenseRepository {
  const ExpenseRepositoryImpl(this._datasource);

  final ExpenseLocalDatasource _datasource;

  @override
  Future<Result<Expense>> addExpense(Expense expense) async {
    try {
      final now = DateTime.now();
      final model = ExpenseModel(
        title: expense.title,
        amount: expense.amount,
        categoryId: expense.categoryId,
        date: expense.date,
        note: expense.note,
        createdAt: now,
        updatedAt: now,
      );
      final inserted = await _datasource.insertExpense(model);
      return Success(inserted);
    } on DatabaseException catch (e) {
      return Failure(DatabaseFailure('Failed to save expense: $e'));
    }
  }

  @override
  Future<Result<Expense>> updateExpense(Expense expense) async {
    try {
      final model = ExpenseModel.fromEntity(
        expense.copyWith(updatedAt: DateTime.now()),
      );
      final updated = await _datasource.updateExpense(model);
      return Success(updated);
    } on DatabaseException catch (e) {
      return Failure(DatabaseFailure('Failed to update expense: $e'));
    }
  }

  @override
  Future<Result<void>> deleteExpense(int id) async {
    try {
      final deletedCount = await _datasource.deleteExpense(id);
      if (deletedCount == 0) {
        return const Failure(NotFoundFailure('Expense not found.'));
      }
      return const Success(null);
    } on DatabaseException catch (e) {
      return Failure(DatabaseFailure('Failed to delete expense: $e'));
    }
  }

  @override
  Future<Result<List<Expense>>> getExpensesByMonth(String monthKey) async {
    try {
      final items = await _datasource.getExpensesByMonth(monthKey);
      return Success(items);
    } on DatabaseException catch (e) {
      return Failure(DatabaseFailure('Failed to load expenses: $e'));
    }
  }

  @override
  Future<Result<double>> getMonthTotal(String monthKey) async {
    try {
      final total = await _datasource.getMonthTotal(monthKey);
      return Success(total);
    } on DatabaseException catch (e) {
      return Failure(DatabaseFailure('Failed to calculate month total: $e'));
    }
  }

  @override
  Future<Result<List<CategoryTotal>>> getCategoryTotals(String monthKey) async {
    try {
      final totals = await _datasource.getCategoryTotals(monthKey);
      return Success(totals);
    } on DatabaseException catch (e) {
      return Failure(DatabaseFailure('Failed to load category totals: $e'));
    }
  }

  @override
  Future<Result<List<Expense>>> searchExpenses(ExpenseFilter filter) async {
    try {
      final items = await _datasource.searchExpenses(filter);
      return Success(items);
    } on DatabaseException catch (e) {
      return Failure(DatabaseFailure('Failed to search expenses: $e'));
    }
  }

  @override
  Future<Result<List<Expense>>> getAllExpenses() async {
    try {
      final items = await _datasource.getAllExpenses();
      return Success(items);
    } on DatabaseException catch (e) {
      return Failure(DatabaseFailure('Failed to load all expenses: $e'));
    }
  }
}
