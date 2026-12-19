import 'package:material_ui/material_ui.dart';

import '../../../../core/utils/money_formatter.dart';
import '../../../categories/presentation/widgets/category_icon_badge.dart';
import '../../../expenses/domain/entities/category_total.dart';

/// Displays horizontal category spending bars with totals and percentages.
class CategoryBreakdownList extends StatelessWidget {
  const CategoryBreakdownList({
    super.key,
    required this.totals,
    required this.currencySymbol,
  });

  final List<CategoryTotal> totals;
  final String currencySymbol;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        for (final item in totals)
          Card(
            margin: const EdgeInsets.only(bottom: 10),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                children: [
                  Row(
                    children: [
                      CategoryIconBadge(
                        iconKey: item.iconKey,
                        colorValue: item.colorValue,
                        size: 36,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.categoryName,
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              '${item.expenseCount} ${item.expenseCount == 1 ? 'item' : 'items'}',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            MoneyFormatter.format(
                              item.totalAmount,
                              currencySymbol: currencySymbol,
                            ),
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            '${item.percentage.toStringAsFixed(1)}%',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.primary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: LinearProgressIndicator(
                      value: (item.percentage / 100.0).clamp(0.0, 1.0),
                      minHeight: 8,
                      color: Color(item.colorValue),
                      backgroundColor: Color(item.colorValue)
                          .withValues(alpha: 0.15),
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
