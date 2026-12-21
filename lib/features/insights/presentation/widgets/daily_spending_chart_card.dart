import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/utils/date_utils.dart';
import '../../../../core/utils/money_formatter.dart';
import '../../../expenses/domain/entities/expense.dart';

/// Displays a daily spending bar chart across the selected month with tap inspection.
class DailySpendingChartCard extends StatefulWidget {
  const DailySpendingChartCard({
    super.key,
    required this.monthKey,
    required this.expenses,
    required this.currencySymbol,
  });

  final String monthKey;
  final List<Expense> expenses;
  final String currencySymbol;

  @override
  State<DailySpendingChartCard> createState() => _DailySpendingChartCardState();
}

class _DailySpendingChartCardState extends State<DailySpendingChartCard> {
  int? _selectedDay;

  @override
  void didUpdateWidget(covariant DailySpendingChartCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.monthKey != widget.monthKey) {
      _selectedDay = null;
    }
  }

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
    for (final e in widget.expenses) {
      final idx = e.date.day - 1;
      if (idx >= 0 && idx < daysInMonth) {
        dailyTotals[idx] += e.amount;
        dailyCounts[idx] += 1;
      }
    }

    var peakDay = 1;
    var peakAmount = 0.0;
    for (var i = 0; i < daysInMonth; i++) {
      if (dailyTotals[i] > peakAmount) {
        peakAmount = dailyTotals[i];
        peakDay = i + 1;
      }
    }

    final inspectedDay =
        (_selectedDay != null &&
            _selectedDay! >= 1 &&
            _selectedDay! <= daysInMonth)
        ? _selectedDay!
        : peakDay;
    final inspectedAmount = dailyTotals[inspectedDay - 1];
    final inspectedCount = dailyCounts[inspectedDay - 1];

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
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.dailySpendingTrend,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        peakAmount <= 0
                            ? l10n.noDailyActivity
                            : l10n.dayInspectionLine(
                                isSelected: _selectedDay != null,
                                day: inspectedDay,
                                formattedAmount: MoneyFormatter.format(
                                  inspectedAmount,
                                  currencySymbol: widget.currencySymbol,
                                ),
                                count: inspectedCount,
                              ),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                if (_selectedDay != null)
                  TextButton(
                    onPressed: () => setState(() => _selectedDay = null),
                    child: Text(l10n.reset),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            Directionality(
              textDirection: TextDirection.ltr,
              child: Column(
                children: [
                  SizedBox(
                    height: 140,
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        return GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTapDown: (details) {
                            if (constraints.maxWidth <= 0) return;
                            final ratio =
                                (details.localPosition.dx /
                                        constraints.maxWidth)
                                    .clamp(0.0, 0.9999);
                            final tappedDay = (ratio * daysInMonth).floor() + 1;
                            setState(() {
                              _selectedDay = _selectedDay == tappedDay
                                  ? null
                                  : tappedDay;
                            });
                          },
                          child: CustomPaint(
                            size: Size(constraints.maxWidth, 140),
                            painter: _DailyBarChartPainter(
                              dailyTotals: dailyTotals,
                              maxTotal: math.max(peakAmount, 1.0),
                              selectedDay: inspectedDay,
                              hasExplicitSelection: _selectedDay != null,
                              barColor: colors.primary.withValues(alpha: 0.45),
                              highlightColor: colors.primary,
                              gridColor: colors.outlineVariant.withValues(
                                alpha: 0.45,
                              ),
                              labelColor: colors.onSurfaceVariant,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '1',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                      Text(
                        '${(daysInMonth / 3).round()}',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                      Text(
                        '${((daysInMonth * 2) / 3).round()}',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                      Text(
                        '$daysInMonth',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DailyBarChartPainter extends CustomPainter {
  const _DailyBarChartPainter({
    required this.dailyTotals,
    required this.maxTotal,
    required this.selectedDay,
    required this.hasExplicitSelection,
    required this.barColor,
    required this.highlightColor,
    required this.gridColor,
    required this.labelColor,
  });

  final List<double> dailyTotals;
  final double maxTotal;
  final int selectedDay;
  final bool hasExplicitSelection;
  final Color barColor;
  final Color highlightColor;
  final Color gridColor;
  final Color labelColor;

  @override
  void paint(Canvas canvas, Size size) {
    final gridPaint = Paint()
      ..color = gridColor
      ..strokeWidth = 1;

    for (final fraction in [0.0, 0.5, 1.0]) {
      final y = size.height - (size.height * fraction);
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    final count = dailyTotals.length;
    if (count == 0) return;

    final slotWidth = size.width / count;
    final barWidth = math.max(3.0, slotWidth * 0.62);

    for (var i = 0; i < count; i++) {
      final amount = dailyTotals[i];
      final normalized = (amount / maxTotal).clamp(0.0, 1.0);
      final barHeight = amount <= 0
          ? 2.0
          : math.max(4.0, normalized * (size.height - 6));
      final left = (i * slotWidth) + (slotWidth - barWidth) / 2;
      final top = size.height - barHeight;

      final isHighlighted = (i + 1) == selectedDay && amount > 0;
      final paint = Paint()
        ..color = amount <= 0
            ? gridColor
            : isHighlighted
            ? highlightColor
            : (hasExplicitSelection
                  ? barColor.withValues(alpha: 0.25)
                  : barColor);

      final rect = RRect.fromRectAndCorners(
        Rect.fromLTWH(left, top, barWidth, barHeight),
        topLeft: const Radius.circular(4),
        topRight: const Radius.circular(4),
      );
      canvas.drawRRect(rect, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _DailyBarChartPainter oldDelegate) {
    return oldDelegate.dailyTotals != dailyTotals ||
        oldDelegate.maxTotal != maxTotal ||
        oldDelegate.selectedDay != selectedDay ||
        oldDelegate.hasExplicitSelection != hasExplicitSelection ||
        oldDelegate.barColor != barColor ||
        oldDelegate.highlightColor != highlightColor;
  }
}
