import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/utils/money_formatter.dart';
import '../../../budgets/domain/entities/budget_progress.dart';
import '../../domain/entities/spending_insights.dart';

/// Executive summary card showing monthly total, transaction averages, and budget health.
class SpendingOverviewCard extends StatelessWidget {
  const SpendingOverviewCard({
    super.key,
    required this.insights,
    required this.currencySymbol,
    required this.expenseCount,
    required this.elapsedDays,
    this.monthlyBudgetAmount,
  });

  final SpendingInsights insights;
  final String currencySymbol;
  final int expenseCount;
  final int elapsedDays;
  final double? monthlyBudgetAmount;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final avgPerExpense = expenseCount > 0
        ? insights.monthTotal / expenseCount
        : 0.0;
    final dailyAvg = elapsedDays > 0 ? insights.monthTotal / elapsedDays : 0.0;
    final hasBudget =
        insights.budgetStatus != BudgetStatus.noBudget &&
        monthlyBudgetAmount != null;

    return Card(
      elevation: 0,
      color: colors.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: colors.outlineVariant.withValues(alpha: 0.6)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  l10n.monthlySpending,
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: colors.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const Spacer(),
                if (insights.changePercent != null)
                  _DeltaPill(changePercent: insights.changePercent!),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              MoneyFormatter.format(
                insights.monthTotal,
                currencySymbol: currencySymbol,
              ),
              textDirection: TextDirection.ltr,
              style: theme.textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.w800,
                letterSpacing: -0.5,
              ),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: colors.surface,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: colors.outlineVariant.withValues(alpha: 0.45),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: _MiniMetric(
                      label: l10n.transactionsLabel,
                      value: '$expenseCount',
                    ),
                  ),
                  _VerticalDivider(color: colors.outlineVariant),
                  Expanded(
                    child: _MiniMetric(
                      label: l10n.dailyAvgLabel,
                      value: MoneyFormatter.format(
                        dailyAvg,
                        currencySymbol: currencySymbol,
                      ),
                    ),
                  ),
                  _VerticalDivider(color: colors.outlineVariant),
                  Expanded(
                    child: _MiniMetric(
                      label: l10n.avgPerItemLabel,
                      value: MoneyFormatter.format(
                        avgPerExpense,
                        currencySymbol: currencySymbol,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            if (hasBudget) ...[
              const SizedBox(height: 16),
              Row(
                children: [
                  Text(
                    l10n.budgetUtilization,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: colors.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const Spacer(),
                  _BudgetStatusChip(
                    status: insights.budgetStatus,
                    percentUsed: insights.budgetPercentUsed,
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: (insights.budgetPercentUsed / 100.0).clamp(0.0, 1.0),
                  minHeight: 8,
                  backgroundColor: colors.surfaceContainerHighest,
                  color: switch (insights.budgetStatus) {
                    BudgetStatus.exceeded => colors.error,
                    BudgetStatus.warning => Colors.orange.shade700,
                    _ => colors.primary,
                  },
                ),
              ),
              const SizedBox(height: 6),
              Text(
                l10n.limitLine(
                  MoneyFormatter.format(
                    monthlyBudgetAmount!,
                    currencySymbol: currencySymbol,
                  ),
                ),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _DeltaPill extends StatelessWidget {
  const _DeltaPill({required this.changePercent});

  final double changePercent;

  @override
  Widget build(BuildContext context) {
    final isIncrease = changePercent > 0;
    final isZero = changePercent == 0;
    final bgColor = isZero
        ? Theme.of(context).colorScheme.surfaceContainerHighest
        : isIncrease
        ? Theme.of(context).colorScheme.errorContainer
        : Colors.green.withValues(alpha: 0.14);
    final fgColor = isZero
        ? Theme.of(context).colorScheme.onSurfaceVariant
        : isIncrease
        ? Theme.of(context).colorScheme.onErrorContainer
        : Colors.green.shade800;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isZero
                ? Icons.remove
                : isIncrease
                ? Icons.arrow_upward
                : Icons.arrow_downward,
            size: 14,
            color: fgColor,
          ),
          const SizedBox(width: 4),
          Text(
            context.l10n.deltaVsLastMonthShort(
              MoneyFormatter.formatSignedPercent(changePercent),
            ),
            style: Theme.of(context).textTheme.labelSmall
                ?.copyWith(color: fgColor, fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}

class _BudgetStatusChip extends StatelessWidget {
  const _BudgetStatusChip({required this.status, required this.percentUsed});

  final BudgetStatus status;
  final double percentUsed;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = Theme.of(context).colorScheme;
    final pct = percentUsed.toStringAsFixed(0);
    final (label, color) = switch (status) {
      BudgetStatus.exceeded => (l10n.budgetStatusExceeded(pct), colors.error),
      BudgetStatus.warning => (
        l10n.budgetStatusWarning(pct),
        Colors.orange.shade800,
      ),
      _ => (l10n.budgetStatusOnTrack(pct), colors.primary),
    };

    return Text(
      label,
      style: Theme.of(context).textTheme.labelMedium
          ?.copyWith(color: color, fontWeight: FontWeight.w700),
    );
  }
}

class _MiniMetric extends StatelessWidget {
  const _MiniMetric({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: theme.textTheme.labelSmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w700,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }
}

class _VerticalDivider extends StatelessWidget {
  const _VerticalDivider({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1,
      height: 28,
      margin: const EdgeInsets.symmetric(horizontal: 10),
      color: color.withValues(alpha: 0.4),
    );
  }
}
