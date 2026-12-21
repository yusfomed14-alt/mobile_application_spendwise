import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/utils/date_utils.dart';
import '../../../budgets/presentation/providers/budget_provider.dart';
import '../../../expenses/presentation/providers/expense_provider.dart';
import '../../../expenses/presentation/widgets/empty_expenses_view.dart';
import '../../../expenses/presentation/widgets/month_switcher.dart';
import '../../../settings/presentation/providers/settings_provider.dart';
import '../widgets/category_breakdown_list.dart';
import '../widgets/category_donut_card.dart';
import '../widgets/daily_breakdown_card.dart';
import '../widgets/daily_spending_chart_card.dart';
import '../widgets/insights_grid.dart';
import '../widgets/spending_overview_card.dart';

/// Executive Statistics & Insights dashboard for the selected month.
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

  int _elapsedDaysForMonth(String monthKey) {
    final now = DateTime.now();
    final monthDate = AppDateUtils.parseMonthKey(monthKey);
    final daysInMonth = AppDateUtils.daysInMonth(
      monthDate.year,
      monthDate.month,
    );
    if (monthKey == AppDateUtils.monthKey(now)) {
      return now.day;
    }
    if (monthDate.isBefore(DateTime(now.year, now.month, 1))) {
      return daysInMonth;
    }
    return 1;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final expenseProvider = context.watch<ExpenseProvider>();
    final budgetProvider = context.watch<BudgetProvider>();
    final currency = context.watch<SettingsProvider>().currencySymbol;
    final monthKey = expenseProvider.selectedMonthKey;

    final insights = budgetProvider.buildInsights(
      monthKey: monthKey,
      monthTotal: expenseProvider.monthTotal,
      previousMonthTotal: expenseProvider.previousMonthTotal,
      categoryTotals: expenseProvider.categoryTotals,
    );

    return Scaffold(
      appBar: AppBar(title: Text(l10n.statistics)),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 840),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            children: [
              MonthSwitcher(
                monthKey: monthKey,
                onPrevious: () => _switchMonth(context, -1),
                onNext: () => _switchMonth(context, 1),
              ),
              const SizedBox(height: 12),
              SpendingOverviewCard(
                insights: insights,
                currencySymbol: currency,
                expenseCount: expenseProvider.monthExpenses.length,
                elapsedDays: _elapsedDaysForMonth(monthKey),
                monthlyBudgetAmount:
                    budgetProvider.overallMonthlyBudget?.amount,
              ),
              const SizedBox(height: 16),
              InsightsGrid(insights: insights, currencySymbol: currency),
              const SizedBox(height: 16),
              if (expenseProvider.categoryTotals.isEmpty)
                EmptyExpensesView(
                  title: l10n.noSpendingDataYet,
                  subtitle: l10n.noSpendingDataSubtitle,
                )
              else ...[
                DailySpendingChartCard(
                  monthKey: monthKey,
                  expenses: expenseProvider.monthExpenses,
                  currencySymbol: currency,
                ),
                const SizedBox(height: 16),
                DailyBreakdownCard(
                  monthKey: monthKey,
                  expenses: expenseProvider.monthExpenses,
                  currencySymbol: currency,
                ),
                const SizedBox(height: 16),
                CategoryDonutCard(
                  totals: expenseProvider.categoryTotals,
                  monthTotal: expenseProvider.monthTotal,
                  currencySymbol: currency,
                ),
                const SizedBox(height: 20),
                Text(
                  l10n.categoryBreakdown,
                  style: Theme.of(context).textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 10),
                CategoryBreakdownList(
                  totals: expenseProvider.categoryTotals,
                  currencySymbol: currency,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
