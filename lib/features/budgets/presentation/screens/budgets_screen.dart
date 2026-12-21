import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../categories/presentation/providers/category_provider.dart';
import '../../../categories/presentation/widgets/category_icon_badge.dart';
import '../../../expenses/presentation/providers/expense_provider.dart';
import '../../../expenses/presentation/widgets/month_switcher.dart';
import '../../../settings/presentation/providers/settings_provider.dart';
import '../../domain/entities/budget.dart';
import '../providers/budget_provider.dart';
import '../widgets/budget_amount_dialog.dart';
import '../widgets/budget_progress_card.dart';

/// Budgets screen for managing overall monthly and per-category spending limits.
class BudgetsScreen extends StatelessWidget {
  const BudgetsScreen({super.key});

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

  Future<void> _editBudget(
    BuildContext context, {
    required String title,
    required int? categoryId,
    required double? currentAmount,
  }) async {
    final currency = context.read<SettingsProvider>().currencySymbol;
    final amount = await showDialog<double>(
      context: context,
      builder: (_) => BudgetAmountDialog(
        title: title,
        currencySymbol: currency,
        initialAmount: currentAmount,
      ),
    );
    if (amount == null || !context.mounted) return;

    final monthKey = context.read<ExpenseProvider>().selectedMonthKey;
    final error = await context.read<BudgetProvider>().saveBudget(
      monthKey: monthKey,
      categoryId: categoryId,
      amount: amount,
    );
    if (!context.mounted) return;
    if (error != null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error)));
    }
  }

  Future<void> _deleteBudget(BuildContext context, Budget budget) async {
    if (budget.id == null) return;
    final monthKey = context.read<ExpenseProvider>().selectedMonthKey;
    final error = await context.read<BudgetProvider>().removeBudget(
      id: budget.id!,
      monthKey: monthKey,
    );
    if (!context.mounted) return;
    if (error != null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final expenseProvider = context.watch<ExpenseProvider>();
    final budgetProvider = context.watch<BudgetProvider>();
    final categories = context.watch<CategoryProvider>().categories;
    final currency = context.watch<SettingsProvider>().currencySymbol;

    final spentByCat = {
      for (final ct in expenseProvider.categoryTotals)
        ct.categoryId: ct.totalAmount,
    };
    final overallBudget = budgetProvider.overallMonthlyBudget;
    final overallProgress = budgetProvider.evaluateProgress(
      budget: overallBudget,
      spent: expenseProvider.monthTotal,
    );

    return Scaffold(
      appBar: AppBar(title: Text(l10n.budgets)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          MonthSwitcher(
            monthKey: expenseProvider.selectedMonthKey,
            onPrevious: () => _switchMonth(context, -1),
            onNext: () => _switchMonth(context, 1),
          ),
          const SizedBox(height: 12),
          Text(
            l10n.monthlyBudgetLabel,
            style: Theme.of(context).textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          BudgetProgressCard(
            title: l10n.overallMonthlyLimit,
            progress: overallProgress,
            currencySymbol: currency,
            onEdit: () => _editBudget(
              context,
              title: l10n.overallMonthlyBudget,
              categoryId: null,
              currentAmount: overallBudget?.amount,
            ),
            onDelete: overallBudget == null
                ? null
                : () => _deleteBudget(context, overallBudget),
          ),
          const SizedBox(height: 16),
          Text(
            l10n.categoryBudgets,
            style: Theme.of(context).textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          for (final cat in categories)
            Builder(
              builder: (context) {
                final catBudget = budgetProvider.budgetForCategory(cat.id!);
                final catSpent = spentByCat[cat.id!] ?? 0.0;
                final progress = budgetProvider.evaluateProgress(
                  budget: catBudget,
                  spent: catSpent,
                );
                final displayName = l10n.localizeCategoryName(
                  cat.name,
                  isDefault: cat.isDefault,
                );
                return BudgetProgressCard(
                  title: displayName,
                  progress: progress,
                  currencySymbol: currency,
                  leading: CategoryIconBadge(
                    iconKey: cat.iconKey,
                    colorValue: cat.colorValue,
                    size: 36,
                  ),
                  onEdit: () => _editBudget(
                    context,
                    title: l10n.categoryBudgetTitle(displayName),
                    categoryId: cat.id,
                    currentAmount: catBudget?.amount,
                  ),
                  onDelete: catBudget == null
                      ? null
                      : () => _deleteBudget(context, catBudget),
                );
              },
            ),
        ],
      ),
    );
  }
}
