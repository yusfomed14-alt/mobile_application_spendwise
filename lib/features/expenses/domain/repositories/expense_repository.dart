import '../../../../core/errors/result.dart';
import '../entities/category_total.dart';
import '../entities/expense.dart';
import '../entities/expense_filter.dart';

/// Contract for expense persistence and aggregation queries.
abstract class ExpenseRepository {
  Future<Result<Expense>> addExpense(Expense expense);

  Future<Result<Expense>> updateExpense(Expense expense);

  Future<Result<void>> deleteExpense(int id);

  Future<Result<List<Expense>>> getExpensesByMonth(String monthKey);

  Future<Result<double>> getMonthTotal(String monthKey);

  Future<Result<List<CategoryTotal>>> getCategoryTotals(String monthKey);

  Future<Result<List<Expense>>> searchExpenses(ExpenseFilter filter);

  Future<Result<List<Expense>>> getAllExpenses();
}
