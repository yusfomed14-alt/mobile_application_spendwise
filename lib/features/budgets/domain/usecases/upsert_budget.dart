import '../../../../core/errors/failures.dart';
import '../../../../core/errors/result.dart';
import '../entities/budget.dart';
import '../repositories/budget_repository.dart';

class UpsertBudget {
  const UpsertBudget(this._repository);

  final BudgetRepository _repository;

  Future<Result<Budget>> call({
    required String monthKey,
    int? categoryId,
    required double amount,
  }) async {
    if (amount < 0) {
      return const Failure(ValidationFailure('Budget cannot be negative'));
    }
    return _repository.upsertBudget(
      monthKey: monthKey,
      categoryId: categoryId,
      amount: amount,
    );
  }
}
