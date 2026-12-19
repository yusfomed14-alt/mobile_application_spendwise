import '../../../../core/errors/failures.dart';
import '../../../../core/errors/result.dart';
import '../../../../core/utils/expense_validator.dart';
import '../entities/category.dart';
import '../repositories/category_repository.dart';

class AddCategory {
  const AddCategory(this._repository);

  final CategoryRepository _repository;

  Future<Result<Category>> call({
    required String name,
    required String iconKey,
    required int colorValue,
  }) async {
    final error = ExpenseValidator.validateCategoryName(name);
    if (error != null) {
      return Failure(ValidationFailure(error));
    }
    return _repository.addCategory(
      name: name.trim(),
      iconKey: iconKey,
      colorValue: colorValue,
    );
  }
}
