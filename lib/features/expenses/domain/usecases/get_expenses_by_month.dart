import '../../../../core/errors/result.dart';
import '../entities/expense.dart';
import '../repositories/expense_repository.dart';

class GetExpensesByMonth {
  const GetExpensesByMonth(this._repository);

  final ExpenseRepository _repository;

  Future<Result<List<Expense>>> call(String monthKey) =>
      _repository.getExpensesByMonth(monthKey);
}
