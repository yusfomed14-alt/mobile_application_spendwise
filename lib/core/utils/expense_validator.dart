import 'package:flutter/widgets.dart';

import '../constants/app_constants.dart';
import '../l10n/app_localizations.dart';

/// Input validation rules for expenses, categories, and budgets.
class ExpenseValidator {
  ExpenseValidator._();

  static const AppLocalizations _fallbackL10n = AppLocalizations(Locale('en'));

  static String? validateAmount(String? rawValue, {AppLocalizations? l10n}) {
    final t = l10n ?? _fallbackL10n;
    if (rawValue == null || rawValue.trim().isEmpty) {
      return t.amountRequired;
    }
    final normalized = rawValue.trim().replaceAll(',', '.');
    final parsed = double.tryParse(normalized);
    if (parsed == null) {
      return t.enterValidNumber;
    }
    if (parsed <= 0) {
      return t.amountGreaterThanZero;
    }
    if (parsed > AppConstants.maxExpenseAmount) {
      return t.amountExceedsMax(
        AppConstants.maxExpenseAmount.toStringAsFixed(0),
      );
    }
    return null;
  }

  static String? validateTitle(String? rawValue, {AppLocalizations? l10n}) {
    final t = l10n ?? _fallbackL10n;
    if (rawValue == null || rawValue.trim().isEmpty) {
      return t.titleRequired;
    }
    if (rawValue.trim().length > AppConstants.maxTitleLength) {
      return t.titleExceedsMax(AppConstants.maxTitleLength);
    }
    return null;
  }

  static String? validateNote(String? rawValue, {AppLocalizations? l10n}) {
    final t = l10n ?? _fallbackL10n;
    if (rawValue == null) return null;
    if (rawValue.trim().length > AppConstants.maxNoteLength) {
      return t.noteExceedsMax(AppConstants.maxNoteLength);
    }
    return null;
  }

  static String? validateCategory(int? categoryId, {AppLocalizations? l10n}) {
    final t = l10n ?? _fallbackL10n;
    if (categoryId == null || categoryId <= 0) {
      return t.selectCategoryError;
    }
    return null;
  }

  static String? validateCategoryName(
    String? rawValue, {
    AppLocalizations? l10n,
  }) {
    final t = l10n ?? _fallbackL10n;
    if (rawValue == null || rawValue.trim().isEmpty) {
      return t.categoryNameRequired;
    }
    if (rawValue.trim().length > AppConstants.maxCategoryNameLength) {
      return t.categoryNameExceedsMax(AppConstants.maxCategoryNameLength);
    }
    return null;
  }

  static String? validateBudgetAmount(
    String? rawValue, {
    AppLocalizations? l10n,
  }) {
    final t = l10n ?? _fallbackL10n;
    if (rawValue == null || rawValue.trim().isEmpty) {
      return t.budgetRequired;
    }
    final normalized = rawValue.trim().replaceAll(',', '.');
    final parsed = double.tryParse(normalized);
    if (parsed == null) {
      return t.enterValidNumber;
    }
    if (parsed < 0) {
      return t.budgetNegative;
    }
    if (parsed > AppConstants.maxExpenseAmount) {
      return t.budgetExceedsMax(
        AppConstants.maxExpenseAmount.toStringAsFixed(0),
      );
    }
    return null;
  }
}
