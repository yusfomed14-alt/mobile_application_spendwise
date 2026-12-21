import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/utils/money_formatter.dart';
import '../../domain/entities/spending_insights.dart';

/// Displays smart spending insights (forecast, safe daily spend, change %, top category).
class InsightsGrid extends StatelessWidget {
  const InsightsGrid({
    super.key,
    required this.insights,
    required this.currencySymbol,
  });

  final SpendingInsights insights;
  final String currencySymbol;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final safeDailyText = insights.safeDailySpend == null
        ? l10n.noBudget
        : l10n.perDay(
            MoneyFormatter.format(
              insights.safeDailySpend!,
              currencySymbol: currencySymbol,
            ),
          );
    final changeText = insights.changePercent == null
        ? l10n.noPriorData
        : MoneyFormatter.formatSignedPercent(insights.changePercent!);
    final topCat = insights.topCategory;
    final topText = topCat == null
        ? l10n.noData
        : l10n.localizeCategoryName(topCat.categoryName);
    final topSubtitle = topCat == null
        ? l10n.addExpensesToSeeLeader
        : '${MoneyFormatter.format(topCat.totalAmount, currencySymbol: currencySymbol)} (${topCat.percentage.toStringAsFixed(0)}%)';

    return Column(
      children: [
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: _InsightCard(
                  icon: Icons.trending_up_rounded,
                  label: l10n.monthForecast,
                  value: MoneyFormatter.format(
                    insights.forecastTotal,
                    currencySymbol: currencySymbol,
                  ),
                  subtitle: l10n.projectedMonthEnd,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _InsightCard(
                  icon: Icons.savings_outlined,
                  label: l10n.safeDailySpend,
                  value: safeDailyText,
                  subtitle: insights.safeDailySpend == null
                      ? l10n.setMonthlyBudgetHint
                      : l10n.remainingAllowance,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: _InsightCard(
                  icon: Icons.compare_arrows_rounded,
                  label: l10n.vsLastMonth,
                  value: changeText,
                  subtitle: insights.changePercent == null
                      ? l10n.needsPriorMonth
                      : (insights.changePercent! <= 0
                            ? l10n.lowerThanLastMonth
                            : l10n.higherThanLastMonth),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _InsightCard(
                  icon: Icons.workspace_premium_outlined,
                  label: l10n.topCategory,
                  value: topText,
                  subtitle: topSubtitle,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _InsightCard extends StatelessWidget {
  const _InsightCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.subtitle,
  });

  final IconData icon;
  final String label;
  final String value;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: colors.outlineVariant.withValues(alpha: 0.6)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: colors.primaryContainer.withValues(alpha: 0.65),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(icon, size: 16, color: colors.primary),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    label,
                    maxLines: 2,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: colors.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
