import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../core/router/app_router.dart';
import '../../../../core/utils/date_utils.dart';
import '../../../budgets/domain/entities/budget_progress.dart';
import '../../../budgets/presentation/providers/budget_provider.dart';
import '../../../categories/presentation/providers/category_provider.dart';
import '../../../settings/presentation/providers/settings_provider.dart';
import '../../domain/entities/expense.dart';
import '../providers/expense_provider.dart';
import '../widgets/budget_alert_banner.dart';
import '../widgets/empty_expenses_view.dart';
import '../widgets/expense_tile.dart';
import '../widgets/month_switcher.dart';
import '../widgets/monthly_summary_card.dart';

/// Primary dashboard showing monthly summary, alerts, and day-grouped expenses.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final monthKey = context.read<ExpenseProvider>().selectedMonthKey;
      context.read<BudgetProvider>().loadBudgets(monthKey);
    });
  }

  Future<void> _switchMonth(int delta) async {
    final expenseProvider = context.read<ExpenseProvider>();
    final budgetProvider = context.read<BudgetProvider>();
    if (delta < 0) {
      await expenseProvider.goToPreviousMonth();
    } else {
      await expenseProvider.goToNextMonth();
    }
    if (!mounted) return;
    await budgetProvider.loadBudgets(expenseProvider.selectedMonthKey);
  }

  Future<void> _deleteWithUndo(Expense expense) async {
    if (expense.id == null) return;
    final expenseProvider = context.read<ExpenseProvider>();
    final messenger = ScaffoldMessenger.of(context);
    final err = await expenseProvider.deleteExpense(expense.id!);
    if (!mounted) return;
    if (err != null) {
      messenger.showSnackBar(SnackBar(content: Text(err)));
      return;
    }
    messenger.clearSnackBars();
    messenger.showSnackBar(
      SnackBar(
        content: Text('Deleted "${expense.title}"'),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () {
            expenseProvider.undoDelete(expense);
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final expenseProvider = context.watch<ExpenseProvider>();
    final categoryProvider = context.watch<CategoryProvider>();
    final budgetProvider = context.watch<BudgetProvider>();
    final currency = context.watch<SettingsProvider>().currencySymbol;

    final overallProgress = budgetProvider.evaluateProgress(
      budget: budgetProvider.overallMonthlyBudget,
      spent: expenseProvider.monthTotal,
    );
    final insights = budgetProvider.buildInsights(
      monthKey: expenseProvider.selectedMonthKey,
      monthTotal: expenseProvider.monthTotal,
      previousMonthTotal: expenseProvider.previousMonthTotal,
      categoryTotals: expenseProvider.categoryTotals,
    );
    final alerts = _collectAlerts(
      budgetProvider,
      expenseProvider,
      overallProgress,
    );
    final grouped = expenseProvider.groupedMonthExpenses;
    final dateKeys = grouped.keys.toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('SpendWise'),
        actions: [
          IconButton(
            tooltip: 'Search & Filter',
            icon: const Icon(Icons.search),
            onPressed: () =>
                Navigator.pushNamed(context, AppRoutes.allExpenses),
          ),
        ],
      ),
      body: expenseProvider.isLoading && expenseProvider.monthExpenses.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
              children: [
                MonthSwitcher(
                  monthKey: expenseProvider.selectedMonthKey,
                  onPrevious: () => _switchMonth(-1),
                  onNext: () => _switchMonth(1),
                ),
                const SizedBox(height: 8),
                MonthlySummaryCard(
                  totalSpent: expenseProvider.monthTotal,
                  expenseCount: expenseProvider.monthExpenses.length,
                  currencySymbol: currency,
                  budgetProgress: overallProgress,
                  changePercent: insights.changePercent,
                ),
                if (alerts.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  BudgetAlertBanner(alerts: alerts),
                ],
                const SizedBox(height: 16),
                if (dateKeys.isEmpty)
                  EmptyExpensesView(
                    title: 'No expenses this month',
                    subtitle:
                        'Tap + to log your first expense for ${AppDateUtils.formatMonthYear(expenseProvider.selectedMonthKey)}.',
                    actionLabel: 'Add Expense',
                    onAction: () =>
                        Navigator.pushNamed(context, AppRoutes.addEditExpense),
                  )
                else
                  for (final dayKey in dateKeys) ...[
                    Padding(
                      padding: const EdgeInsets.only(top: 8, bottom: 4),
                      child: Text(
                        AppDateUtils.formatGroupHeader(dayKey),
                        style: Theme.of(context).textTheme.labelLarge?.copyWith(
                          color: Theme.of(context).colorScheme.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    Card(
                      child: Column(
                        children: [
                          for (final expense in grouped[dayKey]!)
                            ExpenseTile(
                              expense: expense,
                              category: categoryProvider.findById(
                                expense.categoryId,
                              ),
                              currencySymbol: currency,
                              onTap: () => Navigator.pushNamed(
                                context,
                                AppRoutes.addEditExpense,
                                arguments: expense,
                              ),
                              onDismissed: () => _deleteWithUndo(expense),
                            ),
                        ],
                      ),
                    ),
                  ],
              ],
            ),
    );
  }

  List<({String label, BudgetProgress progress})> _collectAlerts(
    BudgetProvider budgetProvider,
    ExpenseProvider expenseProvider,
    BudgetProgress overallProgress,
  ) {
    final alerts = <({String label, BudgetProgress progress})>[];
    if (overallProgress.status == BudgetStatus.warning ||
        overallProgress.status == BudgetStatus.exceeded) {
      alerts.add((label: 'Monthly Budget', progress: overallProgress));
    }
    for (final catTotal in expenseProvider.categoryTotals) {
      final catBudget = budgetProvider.budgetForCategory(catTotal.categoryId);
      if (catBudget == null) continue;
      final progress = budgetProvider.evaluateProgress(
        budget: catBudget,
        spent: catTotal.totalAmount,
      );
      if (progress.status == BudgetStatus.warning ||
          progress.status == BudgetStatus.exceeded) {
        alerts.add((label: catTotal.categoryName, progress: progress));
      }
    }
    return alerts;
  }
}
