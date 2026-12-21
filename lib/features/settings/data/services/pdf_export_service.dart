import 'package:flutter/services.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/utils/date_utils.dart';
import '../../../../core/utils/money_formatter.dart';
import '../../../categories/domain/entities/category.dart';
import '../../../expenses/domain/entities/expense.dart';
import '../../../expenses/domain/entities/expense_filter.dart';
import 'arabic_kurdish_pdf_shaper.dart';
import 'file_share_platform_io.dart'
    if (dart.library.js_interop) 'file_share_platform_web.dart'
    as platform_share;

/// Destination action when exporting a PDF report.
enum PdfExportAction { saveToDevice, share }

/// Generates formatted PDF expense reports with filtering and sort support.
class PdfExportService {
  const PdfExportService();

  static const String _robotoRegularAsset = 'assets/fonts/Roboto-Regular.ttf';
  static const String _robotoMediumAsset = 'assets/fonts/Roboto-Medium.ttf';
  static const String _nrtRegularAsset = 'assets/fonts/NRT-Regular.ttf';
  static const String _nrtBoldAsset = 'assets/fonts/NRT-Bold.ttf';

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
    pw.Font? nrtBoldFontOverride,
  }) async {
    final robotoRegular =
        baseFontOverride ?? await _loadFont(_robotoRegularAsset);
    final robotoBold = boldFontOverride ?? await _loadFont(_robotoMediumAsset);
    final nrtRegular = arabicFontOverride ?? await _loadFont(_nrtRegularAsset);
    final nrtBold =
        nrtBoldFontOverride ??
        arabicFontOverride ??
        await _loadFont(_nrtBoldAsset);

    final sorted = ExpenseFilter.sortList(expenses, sortType);
    final total = sorted.fold<double>(0.0, (sum, e) => sum + e.amount);
    final isRtl = l10n.isRtl;

    final theme = isRtl
        ? pw.ThemeData.withFont(
            base: nrtRegular,
            bold: nrtBold,
            fontFallback: [robotoRegular, nrtRegular],
          )
        : pw.ThemeData.withFont(
            base: robotoRegular,
            bold: robotoBold,
            fontFallback: [nrtRegular, robotoRegular],
          );

    final doc = pw.Document(theme: theme);
    final teal = PdfColor.fromHex('#00695C');
    final softBg = PdfColor.fromHex('#F2F7F6');
    final borderGrey = PdfColor.fromHex('#D5DFDD');

    final headerBaseStyle = pw.TextStyle(
      fontWeight: pw.FontWeight.bold,
      fontSize: 10,
      color: PdfColors.white,
    );
    final headerRtlStyle = headerBaseStyle.copyWith(font: nrtBold);
    final cellBaseStyle = const pw.TextStyle(fontSize: 10);
    final cellRtlStyle = cellBaseStyle.copyWith(font: nrtRegular);
    final metaBaseStyle = const pw.TextStyle(
      fontSize: 9.5,
      color: PdfColors.grey800,
    );
    final metaRtlStyle = metaBaseStyle.copyWith(font: nrtRegular);

    final columns = <_PdfColumnDef>[
      _PdfColumnDef(
        width: const pw.FixedColumnWidth(24),
        header: '#',
        alignment: pw.Alignment.center,
        valueBuilder: (index, expense, catName) => '${index + 1}',
      ),
      _PdfColumnDef(
        width: const pw.FixedColumnWidth(68),
        header: l10n.dateLabel,
        alignment: isRtl ? pw.Alignment.centerRight : pw.Alignment.centerLeft,
        valueBuilder: (index, expense, catName) =>
            AppDateUtils.dateKey(expense.date),
      ),
      _PdfColumnDef(
        width: const pw.FlexColumnWidth(2.2),
        header: l10n.titleLabel,
        alignment: isRtl ? pw.Alignment.centerRight : pw.Alignment.centerLeft,
        valueBuilder: (index, expense, catName) => expense.title,
      ),
      _PdfColumnDef(
        width: const pw.FlexColumnWidth(1.4),
        header: l10n.categoryLabel,
        alignment: isRtl ? pw.Alignment.centerRight : pw.Alignment.centerLeft,
        valueBuilder: (index, expense, catName) => catName,
      ),
      _PdfColumnDef(
        width: const pw.FixedColumnWidth(78),
        header: l10n.amountLabel,
        alignment: isRtl ? pw.Alignment.centerLeft : pw.Alignment.centerRight,
        valueBuilder: (index, expense, catName) => MoneyFormatter.format(
          expense.amount,
          currencySymbol: currencySymbol,
        ),
      ),
      _PdfColumnDef(
        width: const pw.FlexColumnWidth(1.8),
        header: l10n.noteOptionalLabel,
        alignment: isRtl ? pw.Alignment.centerRight : pw.Alignment.centerLeft,
        valueBuilder: (index, expense, catName) =>
            (expense.note == null || expense.note!.trim().isEmpty)
            ? '-'
            : expense.note!,
      ),
    ];

    final orderedColumns = isRtl ? columns.reversed.toList() : columns;
    final columnWidths = <int, pw.TableColumnWidth>{
      for (var c = 0; c < orderedColumns.length; c++)
        c: orderedColumns[c].width,
    };

    final tableRows = <pw.TableRow>[
      pw.TableRow(
        repeat: true,
        decoration: pw.BoxDecoration(color: teal),
        children: [
          for (final col in orderedColumns)
            pw.Container(
              alignment: col.alignment,
              padding: const pw.EdgeInsets.symmetric(
                horizontal: 7,
                vertical: 7,
              ),
              child: ArabicKurdishPdfShaper.buildText(
                col.header,
                isRtlDocument: isRtl,
                style: headerBaseStyle,
                rtlFontStyle: headerRtlStyle,
                rtlWrapAlignment: _wrapAlignFor(col.alignment),
                ltrTextAlign: _textAlignFor(col.alignment),
              ),
            ),
        ],
      ),
      for (var i = 0; i < sorted.length; i++)
        () {
          final expense = sorted[i];
          final cat = categoriesById[expense.categoryId];
          final catName = cat == null
              ? l10n.categoryLabel
              : l10n.localizeCategoryName(cat.name, isDefault: cat.isDefault);
          return pw.TableRow(
            decoration: i.isOdd ? pw.BoxDecoration(color: softBg) : null,
            children: [
              for (final col in orderedColumns)
                pw.Container(
                  alignment: col.alignment,
                  padding: const pw.EdgeInsets.symmetric(
                    horizontal: 7,
                    vertical: 6.5,
                  ),
                  child: ArabicKurdishPdfShaper.buildText(
                    col.valueBuilder(i, expense, catName),
                    isRtlDocument: isRtl,
                    style: cellBaseStyle,
                    rtlFontStyle: cellRtlStyle,
                    rtlWrapAlignment: _wrapAlignFor(col.alignment),
                    ltrTextAlign: _textAlignFor(col.alignment),
                  ),
                ),
            ],
          );
        }(),
    ];

    final bannerTitleStyle = pw.TextStyle(
      color: PdfColors.white,
      fontSize: 17,
      fontWeight: pw.FontWeight.bold,
      font: isRtl ? nrtBold : robotoBold,
    );
    final bannerTitleWidget = pw.Expanded(
      child: pw.Align(
        alignment: isRtl ? pw.Alignment.centerRight : pw.Alignment.centerLeft,
        child: ArabicKurdishPdfShaper.buildText(
          l10n.expenseReportTitle,
          isRtlDocument: isRtl,
          style: bannerTitleStyle,
          rtlFontStyle: bannerTitleStyle.copyWith(font: nrtBold),
          rtlWrapAlignment: pw.WrapAlignment.start,
        ),
      ),
    );
    final bannerTotalWidget = pw.Text(
      MoneyFormatter.format(total, currencySymbol: currencySymbol),
      textDirection: pw.TextDirection.ltr,
      style: pw.TextStyle(
        color: PdfColors.white,
        fontSize: 15.5,
        fontWeight: pw.FontWeight.bold,
      ),
    );

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        textDirection: isRtl ? pw.TextDirection.rtl : pw.TextDirection.ltr,
        margin: const pw.EdgeInsets.all(24),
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
                crossAxisAlignment: pw.CrossAxisAlignment.center,
                children: [
                  bannerTitleWidget,
                  pw.SizedBox(width: 12),
                  bannerTotalWidget,
                ],
              ),
            ),
            pw.SizedBox(height: 10),
          ],
        ),
        footer: (context) => pw.Align(
          alignment: isRtl ? pw.Alignment.centerLeft : pw.Alignment.centerRight,
          child: pw.Text(
            '${context.pageNumber} / ${context.pagesCount}',
            textDirection: pw.TextDirection.ltr,
            style: const pw.TextStyle(fontSize: 9.5, color: PdfColors.grey700),
          ),
        ),
        build: (context) => [
          pw.Container(
            width: double.infinity,
            padding: const pw.EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 11,
            ),
            decoration: pw.BoxDecoration(
              color: softBg,
              borderRadius: pw.BorderRadius.circular(6),
              border: pw.Border.all(color: borderGrey),
            ),
            child: pw.Wrap(
              direction: pw.Axis.horizontal,
              alignment: pw.WrapAlignment.start,
              spacing: 14,
              runSpacing: 6,
              children: [
                _metaChip(
                  l10n.generatedOnLabel,
                  AppDateUtils.dateKey(DateTime.now()),
                  isRtl: isRtl,
                  style: metaBaseStyle,
                  rtlStyle: metaRtlStyle,
                ),
                if (scopeDescription != null)
                  _metaChip(
                    l10n.dateRangeScopeLabel,
                    scopeDescription,
                    isRtl: isRtl,
                    style: metaBaseStyle,
                    rtlStyle: metaRtlStyle,
                  ),
                if (categoryDescription != null)
                  _metaChip(
                    l10n.categoryLabel,
                    categoryDescription,
                    isRtl: isRtl,
                    style: metaBaseStyle,
                    rtlStyle: metaRtlStyle,
                  ),
                _metaChip(
                  l10n.sortByLabel,
                  l10n.sortTypeLabel(sortType.name),
                  isRtl: isRtl,
                  style: metaBaseStyle,
                  rtlStyle: metaRtlStyle,
                ),
                _metaChip(
                  l10n.transactionsLabel,
                  '${sorted.length}',
                  isRtl: isRtl,
                  style: metaBaseStyle,
                  rtlStyle: metaRtlStyle,
                ),
              ],
            ),
          ),
          pw.SizedBox(height: 14),
          pw.Table(
            border: pw.TableBorder.all(color: borderGrey, width: 0.5),
            columnWidths: columnWidths,
            defaultVerticalAlignment: pw.TableCellVerticalAlignment.middle,
            children: tableRows,
          ),
        ],
      ),
    );

    return doc.save();
  }

  pw.WrapAlignment _wrapAlignFor(pw.Alignment alignment) {
    if (alignment == pw.Alignment.center) {
      return pw.WrapAlignment.center;
    }
    return pw.WrapAlignment.start;
  }

  pw.TextAlign _textAlignFor(pw.Alignment alignment) {
    if (alignment == pw.Alignment.center) {
      return pw.TextAlign.center;
    }
    if (alignment == pw.Alignment.centerRight) {
      return pw.TextAlign.right;
    }
    return pw.TextAlign.left;
  }

  pw.Widget _metaChip(
    String label,
    String value, {
    required bool isRtl,
    required pw.TextStyle style,
    required pw.TextStyle rtlStyle,
  }) {
    return ArabicKurdishPdfShaper.buildText(
      '$label: $value',
      isRtlDocument: isRtl,
      style: style,
      rtlFontStyle: rtlStyle,
    );
  }

  Future<pw.Font> _loadFont(String assetPath) async {
    final data = await rootBundle.load(assetPath);
    return pw.Font.ttf(data);
  }

  /// Builds and either saves or shares the PDF expense report.
  Future<String> exportPdf({
    required List<Expense> expenses,
    required Map<int, Category> categoriesById,
    required String currencySymbol,
    required ExpenseSortType sortType,
    required AppLocalizations l10n,
    PdfExportAction action = PdfExportAction.share,
    String? scopeDescription,
    String? categoryDescription,
    Rect? sharePositionOrigin,
    String? saveDirectoryOverride,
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

    if (action == PdfExportAction.saveToDevice) {
      return platform_share.saveFileBytes(
        bytes: bytes,
        fileName: fileName,
        mimeType: 'application/pdf',
        directoryPathOverride: saveDirectoryOverride,
      );
    }

    return platform_share.shareFileBytes(
      bytes: bytes,
      fileName: fileName,
      mimeType: 'application/pdf',
      subject: l10n.expenseReportTitle,
      sharePositionOrigin: sharePositionOrigin,
    );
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
  }) {
    return exportPdf(
      expenses: expenses,
      categoriesById: categoriesById,
      currencySymbol: currencySymbol,
      sortType: sortType,
      l10n: l10n,
      action: PdfExportAction.share,
      scopeDescription: scopeDescription,
      categoryDescription: categoryDescription,
      sharePositionOrigin: sharePositionOrigin,
    );
  }
}

class _PdfColumnDef {
  const _PdfColumnDef({
    required this.width,
    required this.header,
    required this.alignment,
    required this.valueBuilder,
  });

  final pw.TableColumnWidth width;
  final String header;
  final pw.Alignment alignment;
  final String Function(int index, Expense expense, String catName)
  valueBuilder;
}
