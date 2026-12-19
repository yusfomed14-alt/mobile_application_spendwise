import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../budgets/presentation/providers/budget_provider.dart';
import '../../../expenses/presentation/providers/expense_provider.dart';
import '../../../expenses/presentation/widgets/empty_expenses_view.dart';
import '../../../expenses/presentation/widgets/month_switcher.dart';
import '../../../settings/presentation/providers/settings_provider.dart';
import '../widgets/category_breakdown_list.dart';
import '../widgets/insights_grid.dart';

/// Statistics screen showing smart insights and category breakdown bars.
class StatisticsScreen extends StatelessWidget {
  const StatisticsScreen({super.key});

  Future<void> _switchMonth(BuildContext context, int delta) async {
    final expenseProvider = context.read<ExpenseProvider>();
    final budgetProvider = context.read<BudgetProvider>();
    if (delta < 0) {
      await expenseProvider.goToPreviousMonth();
    } else {
      await expenseProvider.goToNextMonth();
    }
    if (!context.mounted) return;
    await budgetProvider.loadBudgets(expenseProvider.selectedMonthKey);
  }

  @override
  Widget build(BuildContext context) {
    final expenseProvider = context.watch<ExpenseProvider>();
    final budgetProvider = context.watch<BudgetProvider>();
    final currency = context.watch<SettingsProvider>().currencySymbol;

    final insights = budgetProvider.buildInsights(
      monthKey: expenseProvider.selectedMonthKey,
      monthTotal: expenseProvider.monthTotal,
      previousMonthTotal: expenseProvider.previousMonthTotal,
      categoryTotals: expenseProvider.categoryTotals,
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Statistics')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          MonthSwitcher(
            monthKey: expenseProvider.selectedMonthKey,
            onPrevious: () => _switchMonth(context, -1),
            onNext: () => _switchMonth(context, 1),
          ),
          const SizedBox(height: 12),
          InsightsGrid(insights: insights, currencySymbol: currency),
          const SizedBox(height: 20),
          Text(
            'Category Breakdown',
            style: Theme.of(context).textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 10),
          if (expenseProvider.categoryTotals.isEmpty)
            const EmptyExpensesView(
              title: 'No spending data yet',
              subtitle: 'Add expenses for this month to see category percentages and charts.',
            )
          else
            CategoryBreakdownList(
              totals: expenseProvider.categoryTotals,
              currencySymbol: currency,
            ),
        ],
      ),
    );
  }
}
