import '../../../../core/errors/failures.dart';
import '../../../../core/errors/result.dart';
import '../../../../core/utils/expense_validator.dart';
import '../entities/category.dart';
import '../repositories/category_repository.dart';

class UpdateCategory {
  const UpdateCategory(this._repository);

  final CategoryRepository _repository;

  Future<Result<Category>> call(Category category) async {
    if (category.id == null) {
      return const Failure(ValidationFailure('Category ID is required'));
    }
    final error = ExpenseValidator.validateCategoryName(category.name);
    if (error != null) {
      return Failure(ValidationFailure(error));
    }
    return _repository.updateCategory(
      category.copyWith(name: category.name.trim()),
    );
  }
}
