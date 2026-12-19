import '../../../../core/errors/result.dart';
import '../repositories/expense_repository.dart';

class GetMonthTotal {
  const GetMonthTotal(this._repository);

  final ExpenseRepository _repository;

  Future<Result<double>> call(String monthKey) =>
      _repository.getMonthTotal(monthKey);
}
