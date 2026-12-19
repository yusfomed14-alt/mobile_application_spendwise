import '../../../../core/errors/result.dart';
import '../entities/budget.dart';

/// Contract for budget persistence operations.
abstract class BudgetRepository {
  Future<Result<List<Budget>>> getBudgetsByMonth(String monthKey);

  Future<Result<Budget?>> getMonthlyBudget(String monthKey);

  Future<Result<Budget>> upsertBudget({
    required String monthKey,
    int? categoryId,
    required double amount,
  });

  Future<Result<void>> deleteBudget(int id);
}
