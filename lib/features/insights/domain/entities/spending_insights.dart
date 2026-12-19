import '../../../budgets/domain/entities/budget_progress.dart';
import '../../../expenses/domain/entities/category_total.dart';

/// Domain summary of monthly spending analytics and smart insights.
class SpendingInsights {
  const SpendingInsights({
    required this.monthTotal,
    required this.forecastTotal,
    required this.safeDailySpend,
    required this.budgetStatus,
    required this.budgetPercentUsed,
    required this.changePercent,
    required this.topCategory,
  });

  final double monthTotal;
  final double forecastTotal;
  final double? safeDailySpend;
  final BudgetStatus budgetStatus;
  final double budgetPercentUsed;
  final double? changePercent;
  final CategoryTotal? topCategory;
}
