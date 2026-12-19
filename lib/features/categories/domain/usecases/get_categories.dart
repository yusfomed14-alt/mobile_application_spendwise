import '../../../../core/errors/result.dart';
import '../entities/category.dart';
import '../repositories/category_repository.dart';

class GetCategories {
  const GetCategories(this._repository);

  final CategoryRepository _repository;

  Future<Result<List<Category>>> call() => _repository.getCategories();
}
