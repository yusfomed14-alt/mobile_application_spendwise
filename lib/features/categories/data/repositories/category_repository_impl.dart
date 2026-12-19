import 'package:sqflite/sqflite.dart';

import '../../../../core/errors/failures.dart';
import '../../../../core/errors/result.dart';
import '../../domain/entities/category.dart';
import '../../domain/repositories/category_repository.dart';
import '../datasources/category_local_datasource.dart';
import '../models/category_model.dart';

class CategoryRepositoryImpl implements CategoryRepository {
  const CategoryRepositoryImpl(this._datasource);

  final CategoryLocalDatasource _datasource;

  @override
  Future<Result<List<Category>>> getCategories() async {
    try {
      final list = await _datasource.getCategories();
      return Success(list);
    } on DatabaseException catch (e) {
      return Failure(DatabaseFailure('Failed to load categories: $e'));
    }
  }

  @override
  Future<Result<Category>> addCategory({
    required String name,
    required String iconKey,
    required int colorValue,
  }) async {
    try {
      final model = CategoryModel(
        name: name,
        iconKey: iconKey,
        colorValue: colorValue,
        isDefault: false,
        createdAt: DateTime.now(),
      );
      final inserted = await _datasource.insertCategory(model);
      return Success(inserted);
    } on DatabaseException catch (e) {
      if (e.isUniqueConstraintError()) {
        return const Failure(
          ConflictFailure('A category with that name already exists.'),
        );
      }
      return Failure(DatabaseFailure('Failed to add category: $e'));
    }
  }

  @override
  Future<Result<Category>> updateCategory(Category category) async {
    try {
      final updated = await _datasource.updateCategory(
        CategoryModel.fromEntity(category),
      );
      return Success(updated);
    } on DatabaseException catch (e) {
      if (e.isUniqueConstraintError()) {
        return const Failure(
          ConflictFailure('A category with that name already exists.'),
        );
      }
      return Failure(DatabaseFailure('Failed to update category: $e'));
    }
  }

  @override
  Future<Result<void>> deleteCategory(int id) async {
    try {
      final existing = await _datasource.getCategoryById(id);
      if (existing == null) {
        return const Failure(NotFoundFailure('Category not found.'));
      }
      if (existing.isDefault) {
        return const Failure(
          ConflictFailure('Default categories cannot be deleted.'),
        );
      }
      final usageCount = await _datasource.countExpensesForCategory(id);
      if (usageCount > 0) {
        return Failure(
          ConflictFailure(
            'Cannot delete "${existing.name}" because it is used by $usageCount expense(s).',
          ),
        );
      }
      await _datasource.deleteCategory(id);
      return const Success(null);
    } on DatabaseException catch (e) {
      if (e.toString().contains('FOREIGN KEY')) {
        return const Failure(
          ConflictFailure('Cannot delete category because it is in use.'),
        );
      }
      return Failure(DatabaseFailure('Failed to delete category: $e'));
    }
  }
}
