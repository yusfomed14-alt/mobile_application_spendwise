import '../../../../core/errors/result.dart';
import '../entities/expense.dart';
import '../repositories/expense_repository.dart';

class GetAllExpenses {
  const GetAllExpenses(this._repository);

  final ExpenseRepository _repository;

  Future<Result<List<Expense>>> call() => _repository.getAllExpenses();
}
