import 'package:material_ui/material_ui.dart';

import '../../../../core/utils/date_utils.dart';

/// Horizontal month switcher with previous and next controls.
class MonthSwitcher extends StatelessWidget {
  const MonthSwitcher({
    super.key,
    required this.monthKey,
    required this.onPrevious,
    required this.onNext,
  });

  final String monthKey;
  final VoidCallback onPrevious;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        IconButton(
          onPressed: onPrevious,
          tooltip: 'Previous month',
          icon: const Icon(Icons.chevron_left),
        ),
        Text(
          AppDateUtils.formatMonthYear(monthKey),
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        IconButton(
          onPressed: onNext,
          tooltip: 'Next month',
          icon: const Icon(Icons.chevron_right),
        ),
      ],
    );
  }
}
