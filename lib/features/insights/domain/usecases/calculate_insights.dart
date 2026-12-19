import '../../../../core/constants/app_constants.dart';
import '../../../budgets/domain/entities/budget_progress.dart';
import '../../../expenses/domain/entities/category_total.dart';
import '../entities/spending_insights.dart';

/// Pure-domain calculator for SpendWise smart spending insights.
class CalculateInsights {
  const CalculateInsights();

  SpendingInsights call({
    required double monthTotal,
    required int currentDay,
    required int daysInMonth,
    required double? monthlyBudget,
    required double? previousMonthTotal,
    required List<CategoryTotal> categoryTotals,
    bool isCompletedMonth = false,
  }) {
    final effectiveDay = isCompletedMonth ? daysInMonth : currentDay;
    final forecast = calculateForecast(
      spentSoFar: monthTotal,
      currentDay: effectiveDay,
      daysInMonth: daysInMonth,
    );
    final safeDaily = isCompletedMonth
        ? (monthlyBudget == null
              ? null
              : _round2(
                  (monthlyBudget - monthTotal).clamp(0.0, double.infinity),
                ))
        : calculateSafeDailySpend(
            budgetAmount: monthlyBudget,
            spentSoFar: monthTotal,
            currentDay: effectiveDay,
            daysInMonth: daysInMonth,
          );
    final budgetEval = evaluateBudgetStatus(
      budgetAmount: monthlyBudget,
      spentSoFar: monthTotal,
    );
    final changePct = calculateChangePercent(
      currentTotal: monthTotal,
      previousMonthTotal: previousMonthTotal,
    );
    final topCat = findTopCategory(categoryTotals);

    return SpendingInsights(
      monthTotal: _round2(monthTotal),
      forecastTotal: forecast,
      safeDailySpend: safeDaily,
      budgetStatus: budgetEval.status,
      budgetPercentUsed: budgetEval.percentUsed,
      changePercent: changePct,
      topCategory: topCat,
    );
  }

  /// Projects month-end spending: `(spentSoFar / currentDay) * daysInMonth`.
  double calculateForecast({
    required double spentSoFar,
    required int currentDay,
    required int daysInMonth,
  }) {
    if (spentSoFar <= 0 || daysInMonth <= 0) return 0.0;
    final safeDay = currentDay < 1
        ? 1
        : (currentDay > daysInMonth ? daysInMonth : currentDay);
    return _round2((spentSoFar / safeDay) * daysInMonth);
  }

  /// Computes safe daily spend for remaining days of the month.
  /// Returns `null` if no budget is set, and `0.0` if budget is 0 or exceeded.
  double? calculateSafeDailySpend({
    required double? budgetAmount,
    required double spentSoFar,
    required int currentDay,
    required int daysInMonth,
  }) {
    if (budgetAmount == null) return null;
    if (budgetAmount <= 0) return 0.0;

    final remaining = budgetAmount - spentSoFar;
    if (remaining <= 0) return 0.0;

    final safeDay = currentDay < 1 ? 1 : currentDay;
    final remainingDays = daysInMonth - safeDay;
    if (remainingDays <= 0) {
      return _round2(remaining);
    }
    return _round2(remaining / remainingDays);
  }

  /// Evaluates budget status against 80% warning and 100% exceeded thresholds.
  ({BudgetStatus status, double percentUsed}) evaluateBudgetStatus({
    required double? budgetAmount,
    required double spentSoFar,
  }) {
    if (budgetAmount == null) {
      return (status: BudgetStatus.noBudget, percentUsed: 0.0);
    }
    if (budgetAmount <= 0) {
      if (spentSoFar > 0) {
        return (status: BudgetStatus.exceeded, percentUsed: 100.0);
      }
      return (status: BudgetStatus.onTrack, percentUsed: 0.0);
    }

    final percent = (spentSoFar / budgetAmount) * 100.0;
    final roundedPercent = _round1(percent);

    if (percent >= AppConstants.exceededThresholdPercent) {
      return (status: BudgetStatus.exceeded, percentUsed: roundedPercent);
    }
    if (percent >= AppConstants.warningThresholdPercent) {
      return (status: BudgetStatus.warning, percentUsed: roundedPercent);
    }
    return (status: BudgetStatus.onTrack, percentUsed: roundedPercent);
  }

  /// Month-over-month percentage change. Returns `null` when there is no prior data.
  double? calculateChangePercent({
    required double currentTotal,
    required double? previousMonthTotal,
  }) {
    if (previousMonthTotal == null || previousMonthTotal <= 0) {
      return null;
    }
    final pct =
        ((currentTotal - previousMonthTotal) / previousMonthTotal) * 100.0;
    return _round1(pct);
  }

  /// Returns the highest-spend category, or `null` if [categoryTotals] is empty.
  CategoryTotal? findTopCategory(List<CategoryTotal> categoryTotals) {
    if (categoryTotals.isEmpty) return null;
    return categoryTotals.reduce(
      (best, current) =>
          current.totalAmount > best.totalAmount ? current : best,
    );
  }

  double _round2(double value) => (value * 100).round() / 100.0;
  double _round1(double value) => (value * 10).round() / 10.0;
}
