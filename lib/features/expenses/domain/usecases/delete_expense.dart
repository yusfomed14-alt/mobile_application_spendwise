import '../../../../core/errors/result.dart';
import '../repositories/expense_repository.dart';

class DeleteExpense {
  const DeleteExpense(this._repository);

  final ExpenseRepository _repository;

  Future<Result<void>> call(int id) => _repository.deleteExpense(id);
}
