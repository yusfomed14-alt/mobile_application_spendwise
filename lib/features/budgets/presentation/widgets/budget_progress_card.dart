import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/utils/money_formatter.dart';
import '../../domain/entities/budget_progress.dart';

/// Card showing budget limit, spent, remaining, progress bar, and alert chip.
class BudgetProgressCard extends StatelessWidget {
  const BudgetProgressCard({
    super.key,
    required this.title,
    required this.progress,
    required this.currencySymbol,
    required this.onEdit,
    this.leading,
    this.onDelete,
  });

  final String title;
  final BudgetProgress progress;
  final String currencySymbol;
  final VoidCallback onEdit;
  final Widget? leading;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final hasBudget = progress.status != BudgetStatus.noBudget;

    final barColor = switch (progress.status) {
      BudgetStatus.exceeded => colors.error,
      BudgetStatus.warning => Colors.orange.shade700,
      _ => colors.primary,
    };

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                if (leading != null) ...[leading!, const SizedBox(width: 12)],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        hasBudget
                            ? l10n.budgetSpentOfLimit(
                                MoneyFormatter.format(
                                  progress.spent,
                                  currencySymbol: currencySymbol,
                                ),
                                MoneyFormatter.format(
                                  progress.limit,
                                  currencySymbol: currencySymbol,
                                ),
                              )
                            : l10n.budgetSpentNoBudget(
                                MoneyFormatter.format(
                                  progress.spent,
                                  currencySymbol: currencySymbol,
                                ),
                              ),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                if (hasBudget && onDelete != null)
                  IconButton(
                    tooltip: l10n.removeBudgetTooltip,
                    icon: const Icon(Icons.delete_outline, size: 20),
                    onPressed: onDelete,
                  ),
                IconButton(
                  tooltip: hasBudget
                      ? l10n.editBudgetTooltip
                      : l10n.setBudgetTooltip,
                  icon: Icon(
                    hasBudget ? Icons.edit_outlined : Icons.add_circle_outline,
                  ),
                  onPressed: onEdit,
                ),
              ],
            ),
            if (hasBudget) ...[
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: LinearProgressIndicator(
                  value: (progress.percentUsed / 100.0).clamp(0.0, 1.0),
                  minHeight: 8,
                  color: barColor,
                  backgroundColor: barColor.withValues(alpha: 0.15),
                ),
              ),
              const SizedBox(height: 6),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    progress.remaining >= 0
                        ? l10n.budgetLeft(
                            MoneyFormatter.format(
                              progress.remaining,
                              currencySymbol: currencySymbol,
                            ),
                          )
                        : l10n.budgetOver(
                            MoneyFormatter.format(
                              progress.remaining.abs(),
                              currencySymbol: currencySymbol,
                            ),
                          ),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: progress.remaining < 0
                          ? colors.error
                          : colors.onSurfaceVariant,
                    ),
                  ),
                  Text(
                    '${progress.percentUsed.toStringAsFixed(0)}%',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: barColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
