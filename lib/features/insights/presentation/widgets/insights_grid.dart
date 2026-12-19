import 'package:material_ui/material_ui.dart';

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
    final safeDailyText = insights.safeDailySpend == null
        ? 'No budget'
        : '${MoneyFormatter.format(insights.safeDailySpend!, currencySymbol: currencySymbol)}/day';
    final changeText = insights.changePercent == null
        ? 'No prior data'
        : MoneyFormatter.formatSignedPercent(insights.changePercent!);
    final topCat = insights.topCategory;
    final topText = topCat == null
        ? 'No data'
        : '${topCat.categoryName} (${MoneyFormatter.format(topCat.totalAmount, currencySymbol: currencySymbol)})';

    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 10,
      mainAxisSpacing: 10,
      childAspectRatio: 1.55,
      children: [
        _InsightCard(
          icon: Icons.trending_up,
          label: 'Month Forecast',
          value: MoneyFormatter.format(
            insights.forecastTotal,
            currencySymbol: currencySymbol,
          ),
        ),
        _InsightCard(
          icon: Icons.savings_outlined,
          label: 'Safe Daily Spend',
          value: safeDailyText,
        ),
        _InsightCard(
          icon: Icons.compare_arrows,
          label: 'vs Last Month',
          value: changeText,
        ),
        _InsightCard(
          icon: Icons.star_outline,
          label: 'Top Category',
          value: topText,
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
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Icon(icon, size: 18, color: theme.colorScheme.primary),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    label,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            Text(
              value,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
