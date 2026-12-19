import '../constants/app_constants.dart';

/// Input validation rules for expenses, categories, and budgets.
class ExpenseValidator {
  ExpenseValidator._();

  static String? validateAmount(String? rawValue) {
    if (rawValue == null || rawValue.trim().isEmpty) {
      return 'Amount is required';
    }
    final normalized = rawValue.trim().replaceAll(',', '.');
    final parsed = double.tryParse(normalized);
    if (parsed == null) {
      return 'Enter a valid number';
    }
    if (parsed <= 0) {
      return 'Amount must be greater than 0';
    }
    if (parsed > AppConstants.maxExpenseAmount) {
      return 'Amount cannot exceed ${AppConstants.maxExpenseAmount.toStringAsFixed(0)}';
    }
    return null;
  }

  static String? validateTitle(String? rawValue) {
    if (rawValue == null || rawValue.trim().isEmpty) {
      return 'Title is required';
    }
    if (rawValue.trim().length > AppConstants.maxTitleLength) {
      return 'Title cannot exceed ${AppConstants.maxTitleLength} characters';
    }
    return null;
  }

  static String? validateNote(String? rawValue) {
    if (rawValue == null) return null;
    if (rawValue.trim().length > AppConstants.maxNoteLength) {
      return 'Note cannot exceed ${AppConstants.maxNoteLength} characters';
    }
    return null;
  }

  static String? validateCategory(int? categoryId) {
    if (categoryId == null || categoryId <= 0) {
      return 'Please select a category';
    }
    return null;
  }

  static String? validateCategoryName(String? rawValue) {
    if (rawValue == null || rawValue.trim().isEmpty) {
      return 'Category name is required';
    }
    if (rawValue.trim().length > AppConstants.maxCategoryNameLength) {
      return 'Name cannot exceed ${AppConstants.maxCategoryNameLength} characters';
    }
    return null;
  }

  static String? validateBudgetAmount(String? rawValue) {
    if (rawValue == null || rawValue.trim().isEmpty) {
      return 'Budget amount is required';
    }
    final normalized = rawValue.trim().replaceAll(',', '.');
    final parsed = double.tryParse(normalized);
    if (parsed == null) {
      return 'Enter a valid number';
    }
    if (parsed < 0) {
      return 'Budget cannot be negative';
    }
    if (parsed > AppConstants.maxExpenseAmount) {
      return 'Budget cannot exceed ${AppConstants.maxExpenseAmount.toStringAsFixed(0)}';
    }
    return null;
  }
}
