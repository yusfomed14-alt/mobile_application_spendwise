import 'budget.dart';

/// Budget threshold status for alerts at 80% and 100%.
enum BudgetStatus { noBudget, onTrack, warning, exceeded }

/// Calculated progress of spending against a budget.
class BudgetProgress {
  const BudgetProgress({
    this.budget,
    required this.spent,
    required this.limit,
    required this.remaining,
    required this.percentUsed,
    required this.status,
  });

  final Budget? budget;
  final double spent;
  final double limit;
  final double remaining;
  final double percentUsed;
  final BudgetStatus status;
}
