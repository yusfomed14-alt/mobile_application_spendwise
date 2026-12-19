import '../../../../core/errors/failures.dart';
import '../../../../core/errors/result.dart';
import '../../../../core/utils/expense_validator.dart';
import '../entities/expense.dart';
import '../repositories/expense_repository.dart';

class UpdateExpense {
  const UpdateExpense(this._repository);

  final ExpenseRepository _repository;

  Future<Result<Expense>> call(Expense expense) async {
    if (expense.id == null) {
      return const Failure(ValidationFailure('Expense ID is required'));
    }
    final titleErr = ExpenseValidator.validateTitle(expense.title);
    if (titleErr != null) {
      return Failure(ValidationFailure(titleErr));
    }
    if (expense.amount <= 0) {
      return const Failure(ValidationFailure('Amount must be greater than 0'));
    }
    final catErr = ExpenseValidator.validateCategory(expense.categoryId);
    if (catErr != null) {
      return Failure(ValidationFailure(catErr));
    }
    final noteErr = ExpenseValidator.validateNote(expense.note);
    if (noteErr != null) {
      return Failure(ValidationFailure(noteErr));
    }
    final trimmedNote = expense.note?.trim();
    return _repository.updateExpense(
      expense.copyWith(
        title: expense.title.trim(),
        note: (trimmedNote == null || trimmedNote.isEmpty) ? null : trimmedNote,
        clearNote: trimmedNote == null || trimmedNote.isEmpty,
      ),
    );
  }
}
