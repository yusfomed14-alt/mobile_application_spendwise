import '../../../../core/errors/result.dart';
import '../entities/category.dart';

/// Contract for category persistence operations.
abstract class CategoryRepository {
  Future<Result<List<Category>>> getCategories();

  Future<Result<Category>> addCategory({
    required String name,
    required String iconKey,
    required int colorValue,
  });

  Future<Result<Category>> updateCategory(Category category);

  Future<Result<void>> deleteCategory(int id);
}
