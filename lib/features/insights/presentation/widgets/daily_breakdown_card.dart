import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/utils/date_utils.dart';
import '../../../../core/utils/money_formatter.dart';
import '../../../expenses/domain/entities/expense.dart';

/// Displays a day-by-day spending breakdown for the selected month,
/// with a toggle between active spending days and all days of the month.
class DailyBreakdownCard extends StatefulWidget {
  const DailyBreakdownCard({
    super.key,
    required this.monthKey,
    required this.expenses,
    required this.currencySymbol,
  });

  final String monthKey;
  final List<Expense> expenses;
  final String currencySymbol;

  @override
  State<DailyBreakdownCard> createState() => _DailyBreakdownCardState();
}

class _DailyBreakdownCardState extends State<DailyBreakdownCard> {
  bool _showAllDays = false;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    final monthDate = AppDateUtils.parseMonthKey(widget.monthKey);
    final daysInMonth = AppDateUtils.daysInMonth(
      monthDate.year,
      monthDate.month,
    );

    final dailyTotals = List<double>.filled(daysInMonth, 0.0);
    final dailyCounts = List<int>.filled(daysInMonth, 0);
    var maxLoggedDay = 0;
    for (final e in widget.expenses) {
      final day = e.date.day;
      if (day >= 1 && day <= daysInMonth) {
        dailyTotals[day - 1] += e.amount;
        dailyCounts[day - 1] += 1;
        if (day > maxLoggedDay) maxLoggedDay = day;
      }
    }

    var peakAmount = 0.0;
    var peakDay = 0;
    for (var i = 0; i < daysInMonth; i++) {
      if (dailyTotals[i] > peakAmount) {
        peakAmount = dailyTotals[i];
        peakDay = i + 1;
      }
    }

    final now = DateTime.now();
    final isCurrentMonth = widget.monthKey == AppDateUtils.monthKey(now);
    final upperDay = isCurrentMonth
        ? math.max(now.day, maxLoggedDay).clamp(1, daysInMonth)
        : daysInMonth;

    final visibleDays = <int>[
      for (var day = upperDay; day >= 1; day--)
        if (_showAllDays || dailyCounts[day - 1] > 0) day,
    ];

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: colors.outlineVariant.withValues(alpha: 0.6)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: double.infinity,
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 8,
                runSpacing: 8,
                children: [
                  Text(
                    l10n.dailyBreakdownTitle,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  SegmentedButton<bool>(
                    showSelectedIcon: false,
                    style: const ButtonStyle(
                      visualDensity: VisualDensity.compact,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    segments: [
                      ButtonSegment<bool>(
                        value: false,
                        label: Text(l10n.activeDaysOnly),
                      ),
                      ButtonSegment<bool>(
                        value: true,
                        label: Text(l10n.allDaysOfMonth),
                      ),
                    ],
                    selected: {_showAllDays},
                    onSelectionChanged: (selection) {
                      setState(() => _showAllDays = selection.first);
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            for (var i = 0; i < visibleDays.length; i++) ...[
              if (i > 0)
                Divider(
                  height: 14,
                  color: colors.outlineVariant.withValues(alpha: 0.35),
                ),
              _DaySpendRow(
                date: DateTime(monthDate.year, monthDate.month, visibleDays[i]),
                total: dailyTotals[visibleDays[i] - 1],
                count: dailyCounts[visibleDays[i] - 1],
                peakAmount: peakAmount,
                isPeak: visibleDays[i] == peakDay && peakAmount > 0,
                currencySymbol: widget.currencySymbol,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _DaySpendRow extends StatelessWidget {
  const _DaySpendRow({
    required this.date,
    required this.total,
    required this.count,
    required this.peakAmount,
    required this.isPeak,
    required this.currencySymbol,
  });

  final DateTime date;
  final double total;
  final int count;
  final double peakAmount;
  final bool isPeak;
  final String currencySymbol;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final dateKey = AppDateUtils.dateKey(date);
    final ratio = peakAmount > 0 ? (total / peakAmount).clamp(0.0, 1.0) : 0.0;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 34,
                height: 34,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: isPeak
                      ? colors.primaryContainer
                      : colors.surfaceContainerHighest.withValues(alpha: 0.7),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  '${date.day}',
                  style: theme.textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: isPeak
                        ? colors.onPrimaryContainer
                        : colors.onSurfaceVariant,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppDateUtils.formatGroupHeader(
                        dateKey,
                        languageCode: l10n.languageCode,
                      ),
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: count > 0
                            ? FontWeight.w600
                            : FontWeight.w400,
                      ),
                    ),
                    Text(
                      count > 0
                          ? l10n.itemCountLabel(count)
                          : l10n.noSpendingDay,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(
                MoneyFormatter.format(total, currencySymbol: currencySymbol),
                textDirection: TextDirection.ltr,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: count > 0 ? FontWeight.w700 : FontWeight.w500,
                  color: count > 0 ? colors.onSurface : colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
          if (count > 0) ...[
            const SizedBox(height: 6),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: ratio,
                minHeight: 5,
                color: isPeak
                    ? colors.primary
                    : colors.primary.withValues(alpha: 0.65),
                backgroundColor: colors.surfaceContainerHighest.withValues(
                  alpha: 0.5,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
