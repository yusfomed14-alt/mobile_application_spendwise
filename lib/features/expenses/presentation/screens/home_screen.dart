import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../core/l10n/app_localizations.dart';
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
import '../widgets/grouped_expense_list.dart';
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
    await (delta < 0
        ? expenseProvider.goToPreviousMonth()
        : expenseProvider.goToNextMonth());
    if (!mounted) return;
    await budgetProvider.loadBudgets(expenseProvider.selectedMonthKey);
  }

  Future<void> _deleteWithUndo(Expense expense) async {
    if (expense.id == null) return;
    final expenseProvider = context.read<ExpenseProvider>();
    final messenger = ScaffoldMessenger.of(context);
    final l10n = context.l10n;
    final err = await expenseProvider.deleteExpense(expense.id!);
    if (!mounted) return;
    if (err != null) {
      messenger.showSnackBar(SnackBar(content: Text(err)));
      return;
    }
    messenger.clearSnackBars();
    messenger.showSnackBar(
      SnackBar(
        content: Text(l10n.deletedItem(expense.title)),
        action: SnackBarAction(
          label: l10n.undo,
          onPressed: () => expenseProvider.undoDelete(expense),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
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
      l10n,
      categoryProvider,
      budgetProvider,
      expenseProvider,
      overallProgress,
    );
    final grouped = expenseProvider.groupedMonthExpenses;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.appName),
        actions: [
          IconButton(
            tooltip: l10n.searchAndFilterTooltip,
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
                if (grouped.isEmpty)
                  EmptyExpensesView(
                    title: l10n.noExpensesThisMonth,
                    subtitle: l10n.tapPlusToLog(
                      AppDateUtils.formatMonthYear(
                        expenseProvider.selectedMonthKey,
                        languageCode: l10n.languageCode,
                      ),
                    ),
                    actionLabel: l10n.addExpense,
                    onAction: () =>
                        Navigator.pushNamed(context, AppRoutes.addEditExpense),
                  )
                else
                  GroupedExpenseList(
                    groupedExpenses: grouped,
                    findCategory: categoryProvider.findById,
                    currencySymbol: currency,
                    onTapExpense: (expense) => Navigator.pushNamed(
                      context,
                      AppRoutes.addEditExpense,
                      arguments: expense,
                    ),
                    onDismissExpense: _deleteWithUndo,
                  ),
              ],
            ),
    );
  }

  List<({String label, BudgetProgress progress})> _collectAlerts(
    AppLocalizations l10n,
    CategoryProvider categoryProvider,
    BudgetProvider budgetProvider,
    ExpenseProvider expenseProvider,
    BudgetProgress overallProgress,
  ) {
    final alerts = <({String label, BudgetProgress progress})>[];
    if (overallProgress.status == BudgetStatus.warning ||
        overallProgress.status == BudgetStatus.exceeded) {
      alerts.add((label: l10n.monthlyBudgetLabel, progress: overallProgress));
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
        final cat = categoryProvider.findById(catTotal.categoryId);
        alerts.add((
          label: l10n.localizeCategoryName(
            catTotal.categoryName,
            isDefault: cat?.isDefault ?? true,
          ),
          progress: progress,
        ));
      }
    }
    return alerts;
  }
}
