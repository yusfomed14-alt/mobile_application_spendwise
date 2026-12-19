import 'package:material_ui/material_ui.dart';

import '../../domain/entities/category.dart';
import '../../domain/usecases/add_category.dart';
import '../../domain/usecases/delete_category.dart';
import '../../domain/usecases/get_categories.dart';
import '../../domain/usecases/update_category.dart';

/// Manages available expense categories and CRUD operations.
class CategoryProvider extends ChangeNotifier {
  CategoryProvider({
    required this._getCategories,
    required this._addCategory,
    required this._updateCategory,
    required this._deleteCategory,
  });

  final GetCategories _getCategories;
  final AddCategory _addCategory;
  final UpdateCategory _updateCategory;
  final DeleteCategory _deleteCategory;

  List<Category> _categories = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<Category> get categories => List.unmodifiable(_categories);
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Category? findById(int id) {
    for (final cat in _categories) {
      if (cat.id == id) return cat;
    }
    return null;
  }

  Future<void> loadCategories() async {
    _isLoading = true;
    notifyListeners();

    final result = await _getCategories();
    result.fold(
      onSuccess: (items) {
        _categories = items;
        _errorMessage = null;
      },
      onFailure: (failure) {
        _errorMessage = failure.message;
      },
    );

    _isLoading = false;
    notifyListeners();
  }

  Future<String?> addCategory({
    required String name,
    required String iconKey,
    required int colorValue,
  }) async {
    final result = await _addCategory(
      name: name,
      iconKey: iconKey,
      colorValue: colorValue,
    );
    return result.fold(
      onSuccess: (created) {
        _categories = [..._categories, created];
        _errorMessage = null;
        notifyListeners();
        return null;
      },
      onFailure: (failure) {
        _errorMessage = failure.message;
        notifyListeners();
        return failure.message;
      },
    );
  }

  Future<String?> updateCategory(Category category) async {
    final result = await _updateCategory(category);
    return result.fold(
      onSuccess: (updated) {
        _categories = _categories
            .map((c) => c.id == updated.id ? updated : c)
            .toList();
        _errorMessage = null;
        notifyListeners();
        return null;
      },
      onFailure: (failure) {
        _errorMessage = failure.message;
        notifyListeners();
        return failure.message;
      },
    );
  }

  Future<String?> deleteCategory(int id) async {
    final result = await _deleteCategory(id);
    return result.fold(
      onSuccess: (_) {
        _categories = _categories.where((c) => c.id != id).toList();
        _errorMessage = null;
        notifyListeners();
        return null;
      },
      onFailure: (failure) {
        _errorMessage = failure.message;
        notifyListeners();
        return failure.message;
      },
    );
  }
}
