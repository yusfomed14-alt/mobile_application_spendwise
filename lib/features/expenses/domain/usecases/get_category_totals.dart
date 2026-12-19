import '../../../../core/errors/result.dart';
import '../entities/category_total.dart';
import '../repositories/expense_repository.dart';

class GetCategoryTotals {
  const GetCategoryTotals(this._repository);

  final ExpenseRepository _repository;

  Future<Result<List<CategoryTotal>>> call(String monthKey) =>
      _repository.getCategoryTotals(monthKey);
}
