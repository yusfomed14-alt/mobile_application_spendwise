import 'package:material_ui/material_ui.dart';

import '../../../../core/utils/date_utils.dart';
import '../../../expenses/domain/entities/category_total.dart';
import '../../../insights/domain/entities/spending_insights.dart';
import '../../../insights/domain/usecases/calculate_insights.dart';
import '../../domain/entities/budget.dart';
import '../../domain/entities/budget_progress.dart';
import '../../domain/usecases/delete_budget.dart';
import '../../domain/usecases/get_budgets_by_month.dart';
import '../../domain/usecases/upsert_budget.dart';

/// Manages monthly & category budgets, alerts, and smart insights.
class BudgetProvider extends ChangeNotifier {
  BudgetProvider({
    required this._getBudgetsByMonth,
    required this._upsertBudget,
    required this._deleteBudget,
    required this._calculateInsights,
  });

  final GetBudgetsByMonth _getBudgetsByMonth;
  final UpsertBudget _upsertBudget;
  final DeleteBudget _deleteBudget;
  final CalculateInsights _calculateInsights;

  List<Budget> _budgets = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<Budget> get budgets => List.unmodifiable(_budgets);
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Budget? get overallMonthlyBudget {
    for (final b in _budgets) {
      if (b.isMonthlyOverall) return b;
    }
    return null;
  }

  Budget? budgetForCategory(int categoryId) {
    for (final b in _budgets) {
      if (b.categoryId == categoryId) return b;
    }
    return null;
  }

  Future<void> loadBudgets(String monthKey) async {
    if (_budgets.isEmpty && !_isLoading) {
      _isLoading = true;
      notifyListeners();
    }

    final result = await _getBudgetsByMonth(monthKey);
    result.fold(
      onSuccess: (items) {
        _budgets = items;
        _errorMessage = null;
      },
      onFailure: (failure) {
        _errorMessage = failure.message;
      },
    );

    _isLoading = false;
    notifyListeners();
  }

  Future<String?> saveBudget({
    required String monthKey,
    int? categoryId,
    required double amount,
  }) async {
    final result = await _upsertBudget(
      monthKey: monthKey,
      categoryId: categoryId,
      amount: amount,
    );
    return result.fold(
      onSuccess: (_) async {
        await loadBudgets(monthKey);
        return null;
      },
      onFailure: (failure) {
        _errorMessage = failure.message;
        notifyListeners();
        return failure.message;
      },
    );
  }

  Future<String?> removeBudget({
    required int id,
    required String monthKey,
  }) async {
    final result = await _deleteBudget(id);
    return result.fold(
      onSuccess: (_) async {
        await loadBudgets(monthKey);
        return null;
      },
      onFailure: (failure) {
        _errorMessage = failure.message;
        notifyListeners();
        return failure.message;
      },
    );
  }

  BudgetProgress evaluateProgress({
    required Budget? budget,
    required double spent,
  }) {
    final eval = _calculateInsights.evaluateBudgetStatus(
      budgetAmount: budget?.amount,
      spentSoFar: spent,
    );
    final limit = budget?.amount ?? 0.0;
    return BudgetProgress(
      budget: budget,
      spent: spent,
      limit: limit,
      remaining: limit - spent,
      percentUsed: eval.percentUsed,
      status: eval.status,
    );
  }

  SpendingInsights buildInsights({
    required String monthKey,
    required double monthTotal,
    required double previousMonthTotal,
    required List<CategoryTotal> categoryTotals,
    DateTime? now,
  }) {
    final reference = now ?? DateTime.now();
    final monthDate = AppDateUtils.parseMonthKey(monthKey);
    final daysInMonth = AppDateUtils.daysInMonth(
      monthDate.year,
      monthDate.month,
    );
    final currentMonthKey = AppDateUtils.monthKey(reference);
    final isCurrentMonth = monthKey == currentMonthKey;
    final isPastMonth = monthDate.isBefore(
      DateTime(reference.year, reference.month, 1),
    );

    final currentDay = isCurrentMonth
        ? reference.day
        : (isPastMonth ? daysInMonth : 1);

    return _calculateInsights(
      monthTotal: monthTotal,
      currentDay: currentDay,
      daysInMonth: daysInMonth,
      monthlyBudget: overallMonthlyBudget?.amount,
      previousMonthTotal: previousMonthTotal > 0 ? previousMonthTotal : null,
      categoryTotals: categoryTotals,
      isCompletedMonth: isPastMonth,
    );
  }
}
