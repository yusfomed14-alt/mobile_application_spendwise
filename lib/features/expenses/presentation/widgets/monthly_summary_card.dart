import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/utils/money_formatter.dart';
import '../../../budgets/domain/entities/budget_progress.dart';

/// Card summarizing monthly total spend, transaction count, and budget bar.
class MonthlySummaryCard extends StatelessWidget {
  const MonthlySummaryCard({
    super.key,
    required this.totalSpent,
    required this.expenseCount,
    required this.currencySymbol,
    required this.budgetProgress,
    this.changePercent,
  });

  final double totalSpent;
  final int expenseCount;
  final String currencySymbol;
  final BudgetProgress budgetProgress;
  final double? changePercent;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final hasBudget = budgetProgress.status != BudgetStatus.noBudget;

    return Card(
      color: colors.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  l10n.totalSpent,
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: colors.onPrimaryContainer.withValues(alpha: 0.8),
                  ),
                ),
                Text(
                  l10n.expenseCountLabel(expenseCount),
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: colors.onPrimaryContainer.withValues(alpha: 0.8),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              MoneyFormatter.format(totalSpent, currencySymbol: currencySymbol),
              textDirection: TextDirection.ltr,
              style: theme.textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: colors.onPrimaryContainer,
              ),
            ),
            if (changePercent != null) ...[
              const SizedBox(height: 4),
              Text(
                l10n.vsLastMonthValue(
                  MoneyFormatter.formatSignedPercent(changePercent!),
                ),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colors.onPrimaryContainer.withValues(alpha: 0.85),
                ),
              ),
            ],
            if (hasBudget) ...[
              const SizedBox(height: 14),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: (budgetProgress.percentUsed / 100).clamp(0.0, 1.0),
                  minHeight: 8,
                  backgroundColor: colors.onPrimaryContainer.withValues(
                    alpha: 0.15,
                  ),
                  color: switch (budgetProgress.status) {
                    BudgetStatus.exceeded => colors.error,
                    BudgetStatus.warning => Colors.orange.shade700,
                    _ => colors.primary,
                  },
                ),
              ),
              const SizedBox(height: 6),
              Text(
                l10n.budgetLine(
                  MoneyFormatter.format(
                    budgetProgress.limit,
                    currencySymbol: currencySymbol,
                  ),
                  budgetProgress.percentUsed.toStringAsFixed(0),
                ),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colors.onPrimaryContainer,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
