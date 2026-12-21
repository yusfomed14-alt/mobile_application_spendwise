import 'package:flutter/services.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/utils/date_utils.dart';
import '../../../../core/utils/money_formatter.dart';
import '../../../categories/domain/entities/category.dart';
import '../../../expenses/domain/entities/expense.dart';
import '../../../expenses/domain/entities/expense_filter.dart';
import 'file_share_platform_io.dart'
    if (dart.library.js_interop) 'file_share_platform_web.dart'
    as platform_share;

/// Generates formatted PDF expense reports with filtering and sort support.
class PdfExportService {
  const PdfExportService();

  static const String _robotoRegularAsset = 'assets/fonts/Roboto-Regular.ttf';
  static const String _robotoMediumAsset = 'assets/fonts/Roboto-Medium.ttf';
  static const String _arabicRegularAsset =
      'assets/fonts/NotoNaskhArabic-Regular.ttf';

  Future<Uint8List> buildPdfBytes({
    required List<Expense> expenses,
    required Map<int, Category> categoriesById,
    required String currencySymbol,
    required ExpenseSortType sortType,
    required AppLocalizations l10n,
    String? scopeDescription,
    String? categoryDescription,
    pw.Font? baseFontOverride,
    pw.Font? boldFontOverride,
    pw.Font? arabicFontOverride,
  }) async {
    final baseFont = baseFontOverride ?? await _loadFont(_robotoRegularAsset);
    final boldFont = boldFontOverride ?? await _loadFont(_robotoMediumAsset);
    final arabicFont =
        arabicFontOverride ?? await _loadFont(_arabicRegularAsset);

    final sorted = ExpenseFilter.sortList(expenses, sortType);
    final total = sorted.fold<double>(0.0, (sum, e) => sum + e.amount);
    final isRtl = l10n.isRtl;

    final theme = pw.ThemeData.withFont(
      base: baseFont,
      bold: boldFont,
      fontFallback: [arabicFont, baseFont],
    );

    final doc = pw.Document(theme: theme);
    final teal = PdfColor.fromHex('#00695C');
    final softBg = PdfColor.fromHex('#F2F7F6');
    final borderGrey = PdfColor.fromHex('#D5DFDD');

    final headers = <String>[
      '#',
      l10n.dateLabel,
      l10n.titleLabel,
      l10n.categoryLabel,
      l10n.amountLabel,
      l10n.noteOptionalLabel,
    ];

    final rows = <List<String>>[
      for (var i = 0; i < sorted.length; i++)
        () {
          final e = sorted[i];
          final cat = categoriesById[e.categoryId];
          final catName = cat == null
              ? l10n.categoryLabel
              : l10n.localizeCategoryName(cat.name, isDefault: cat.isDefault);
          return [
            '${i + 1}',
            AppDateUtils.dateKey(e.date),
            e.title,
            catName,
            MoneyFormatter.format(e.amount, currencySymbol: currencySymbol),
            e.note ?? '-',
          ];
        }(),
    ];

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        textDirection: isRtl ? pw.TextDirection.rtl : pw.TextDirection.ltr,
        margin: const pw.EdgeInsets.all(28),
        header: (context) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.stretch,
          children: [
            pw.Container(
              padding: const pw.EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 14,
              ),
              decoration: pw.BoxDecoration(
                color: teal,
                borderRadius: pw.BorderRadius.circular(8),
              ),
              child: pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text(
                    l10n.expenseReportTitle,
                    style: pw.TextStyle(
                      color: PdfColors.white,
                      fontSize: 16,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                  pw.Text(
                    MoneyFormatter.format(
                      total,
                      currencySymbol: currencySymbol,
                    ),
                    textDirection: pw.TextDirection.ltr,
                    style: pw.TextStyle(
                      color: PdfColors.white,
                      fontSize: 15,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            pw.SizedBox(height: 10),
          ],
        ),
        footer: (context) => pw.Align(
          alignment: pw.Alignment.centerRight,
          child: pw.Text(
            '${context.pageNumber} / ${context.pagesCount}',
            style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey700),
          ),
        ),
        build: (context) => [
          pw.Container(
            padding: const pw.EdgeInsets.all(12),
            decoration: pw.BoxDecoration(
              color: softBg,
              borderRadius: pw.BorderRadius.circular(6),
              border: pw.Border.all(color: borderGrey),
            ),
            child: pw.Wrap(
              spacing: 18,
              runSpacing: 6,
              children: [
                _metaChip(
                  l10n.generatedOnLabel,
                  AppDateUtils.dateKey(DateTime.now()),
                ),
                if (scopeDescription != null)
                  _metaChip(l10n.dateRangeScopeLabel, scopeDescription),
                if (categoryDescription != null)
                  _metaChip(l10n.categoryLabel, categoryDescription),
                _metaChip(l10n.sortByLabel, l10n.sortTypeLabel(sortType.name)),
                _metaChip(l10n.transactionsLabel, '${sorted.length}'),
              ],
            ),
          ),
          pw.SizedBox(height: 14),
          pw.TableHelper.fromTextArray(
            headers: headers,
            data: rows,
            headerStyle: pw.TextStyle(
              fontWeight: pw.FontWeight.bold,
              fontSize: 9.5,
              color: PdfColors.white,
            ),
            headerDecoration: pw.BoxDecoration(color: teal),
            cellStyle: const pw.TextStyle(fontSize: 9),
            cellPadding: const pw.EdgeInsets.symmetric(
              horizontal: 6,
              vertical: 5,
            ),
            oddRowDecoration: pw.BoxDecoration(color: softBg),
            border: pw.TableBorder.all(color: borderGrey, width: 0.5),
            columnWidths: {
              0: const pw.FixedColumnWidth(24),
              1: const pw.FixedColumnWidth(66),
              2: const pw.FlexColumnWidth(2.2),
              3: const pw.FlexColumnWidth(1.4),
              4: const pw.FixedColumnWidth(76),
              5: const pw.FlexColumnWidth(1.8),
            },
          ),
        ],
      ),
    );

    return doc.save();
  }

  pw.Widget _metaChip(String label, String value) {
    return pw.Text(
      '$label: $value',
      style: const pw.TextStyle(fontSize: 9.5, color: PdfColors.grey800),
    );
  }

  Future<pw.Font> _loadFont(String assetPath) async {
    final data = await rootBundle.load(assetPath);
    return pw.Font.ttf(data);
  }

  Future<String> exportAndShare({
    required List<Expense> expenses,
    required Map<int, Category> categoriesById,
    required String currencySymbol,
    required ExpenseSortType sortType,
    required AppLocalizations l10n,
    String? scopeDescription,
    String? categoryDescription,
    Rect? sharePositionOrigin,
  }) async {
    final bytes = await buildPdfBytes(
      expenses: expenses,
      categoriesById: categoriesById,
      currencySymbol: currencySymbol,
      sortType: sortType,
      l10n: l10n,
      scopeDescription: scopeDescription,
      categoryDescription: categoryDescription,
    );
    final fileName =
        'spendwise_expenses_${AppDateUtils.dateKey(DateTime.now())}.pdf';

    return platform_share.shareFileBytes(
      bytes: bytes,
      fileName: fileName,
      mimeType: 'application/pdf',
      subject: l10n.expenseReportTitle,
      sharePositionOrigin: sharePositionOrigin,
    );
  }
}
