import '../../../../core/errors/result.dart';
import '../entities/budget.dart';
import '../repositories/budget_repository.dart';

class GetBudgetsByMonth {
  const GetBudgetsByMonth(this._repository);

  final BudgetRepository _repository;

  Future<Result<List<Budget>>> call(String monthKey) =>
      _repository.getBudgetsByMonth(monthKey);
}
