import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_localizations.dart';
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
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        IconButton(
          onPressed: onPrevious,
          tooltip: l10n.previousMonthTooltip,
          icon: Icon(l10n.isRtl ? Icons.chevron_right : Icons.chevron_left),
        ),
        Expanded(
          child: Text(
            AppDateUtils.formatMonthYear(
              monthKey,
              languageCode: l10n.languageCode,
            ),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        IconButton(
          onPressed: onNext,
          tooltip: l10n.nextMonthTooltip,
          icon: Icon(l10n.isRtl ? Icons.chevron_left : Icons.chevron_right),
        ),
      ],
    );
  }
}
