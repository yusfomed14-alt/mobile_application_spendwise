import '../../../../core/errors/result.dart';
import '../entities/expense.dart';
import '../entities/expense_filter.dart';
import '../repositories/expense_repository.dart';

class SearchExpenses {
  const SearchExpenses(this._repository);

  final ExpenseRepository _repository;

  Future<Result<List<Expense>>> call(ExpenseFilter filter) =>
      _repository.searchExpenses(filter);
}
