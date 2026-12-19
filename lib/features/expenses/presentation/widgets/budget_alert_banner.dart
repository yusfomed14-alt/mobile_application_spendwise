import 'package:material_ui/material_ui.dart';

import '../../../budgets/domain/entities/budget_progress.dart';

/// Displays 80% warning or 100% exceeded budget alerts.
class BudgetAlertBanner extends StatelessWidget {
  const BudgetAlertBanner({super.key, required this.alerts});

  final List<({String label, BudgetProgress progress})> alerts;

  @override
  Widget build(BuildContext context) {
    if (alerts.isEmpty) return const SizedBox.shrink();

    final hasExceeded = alerts.any(
      (a) => a.progress.status == BudgetStatus.exceeded,
    );
    final colors = Theme.of(context).colorScheme;
    final bgColor = hasExceeded
        ? colors.errorContainer
        : Colors.orange.shade100;
    final fgColor = hasExceeded
        ? colors.onErrorContainer
        : Colors.orange.shade900;

    return Card(
      color: bgColor,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  hasExceeded ? Icons.error_outline : Icons.warning_amber,
                  color: fgColor,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Text(
                  hasExceeded ? 'Budget Exceeded' : 'Budget Alert',
                  style: Theme.of(context).textTheme.titleSmall
                      ?.copyWith(color: fgColor, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 6),
            for (final item in alerts)
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Text(
                  '${item.label}: ${item.progress.percentUsed.toStringAsFixed(0)}% of budget used',
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: fgColor),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
