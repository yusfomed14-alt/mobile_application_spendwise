import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/utils/money_formatter.dart';
import '../../../expenses/domain/entities/category_total.dart';

/// Interactive donut chart visualizing category share of total monthly spend.
class CategoryDonutCard extends StatefulWidget {
  const CategoryDonutCard({
    super.key,
    required this.totals,
    required this.monthTotal,
    required this.currencySymbol,
  });

  final List<CategoryTotal> totals;
  final double monthTotal;
  final String currencySymbol;

  @override
  State<CategoryDonutCard> createState() => _CategoryDonutCardState();
}

class _CategoryDonutCardState extends State<CategoryDonutCard> {
  int? _selectedCategoryId;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    CategoryTotal? selected;
    for (final item in widget.totals) {
      if (item.categoryId == _selectedCategoryId) {
        selected = item;
        break;
      }
    }

    final centerTitle = selected == null
        ? l10n.totalLabel
        : l10n.localizeCategoryName(selected.categoryName);
    final centerAmount = selected?.totalAmount ?? widget.monthTotal;
    final centerSub = selected == null
        ? l10n.categoryCountLabel(widget.totals.length)
        : '${selected.percentage.toStringAsFixed(1)}%';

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
                Text(
                  l10n.spendingShare,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const Spacer(),
                if (selected != null)
                  TextButton(
                    onPressed: () => setState(() => _selectedCategoryId = null),
                    child: Text(l10n.all),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                SizedBox(
                  width: 148,
                  height: 148,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      CustomPaint(
                        size: const Size(148, 148),
                        painter: _DonutChartPainter(
                          totals: widget.totals,
                          selectedCategoryId: _selectedCategoryId,
                          trackColor: colors.surfaceContainerHighest,
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(26),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              centerTitle,
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: colors.onSurfaceVariant,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 2),
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                MoneyFormatter.format(
                                  centerAmount,
                                  currencySymbol: widget.currencySymbol,
                                ),
                                style: theme.textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ),
                            Text(
                              centerSub,
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: colors.primary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (final item in widget.totals.take(6))
                        InkWell(
                          borderRadius: BorderRadius.circular(8),
                          onTap: () {
                            setState(() {
                              _selectedCategoryId =
                                  _selectedCategoryId == item.categoryId
                                  ? null
                                  : item.categoryId;
                            });
                          },
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              vertical: 5,
                              horizontal: 4,
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 10,
                                  height: 10,
                                  decoration: BoxDecoration(
                                    color: Color(item.colorValue),
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    l10n.localizeCategoryName(
                                      item.categoryName,
                                    ),
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      fontWeight:
                                          _selectedCategoryId == item.categoryId
                                          ? FontWeight.w700
                                          : FontWeight.w500,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  '${item.percentage.toStringAsFixed(0)}%',
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: colors.onSurfaceVariant,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                    ],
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

class _DonutChartPainter extends CustomPainter {
  const _DonutChartPainter({
    required this.totals,
    required this.selectedCategoryId,
    required this.trackColor,
  });

  final List<CategoryTotal> totals;
  final int? selectedCategoryId;
  final Color trackColor;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (math.min(size.width, size.height) / 2) - 12;
    const strokeWidth = 18.0;

    if (totals.isEmpty) {
      final trackPaint = Paint()
        ..color = trackColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth;
      canvas.drawCircle(center, radius, trackPaint);
      return;
    }

    final totalSum = totals.fold<double>(
      0.0,
      (sum, item) => sum + item.totalAmount,
    );
    if (totalSum <= 0) return;

    var startAngle = -math.pi / 2;
    final gapAngle = totals.length > 1 ? 0.035 : 0.0;

    for (final item in totals) {
      final sweep = (item.totalAmount / totalSum) * (2 * math.pi);
      final drawSweep = math.max(0.02, sweep - gapAngle);
      final isSelected = selectedCategoryId == item.categoryId;
      final isDimmed = selectedCategoryId != null && !isSelected;

      final paint = Paint()
        ..color = Color(item.colorValue).withValues(alpha: isDimmed ? 0.3 : 1.0)
        ..style = PaintingStyle.stroke
        ..strokeWidth = isSelected ? strokeWidth + 4 : strokeWidth
        ..strokeCap = StrokeCap.butt;

      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle + gapAngle / 2,
        drawSweep,
        false,
        paint,
      );
      startAngle += sweep;
    }
  }

  @override
  bool shouldRepaint(covariant _DonutChartPainter oldDelegate) {
    return oldDelegate.totals != totals ||
        oldDelegate.selectedCategoryId != selectedCategoryId ||
        oldDelegate.trackColor != trackColor;
  }
}
