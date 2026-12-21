import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:spendwise/core/l10n/app_localizations.dart';
import 'package:spendwise/features/categories/domain/entities/category.dart';
import 'package:spendwise/features/expenses/domain/entities/expense.dart';
import 'package:spendwise/features/expenses/domain/entities/expense_filter.dart';
import 'package:spendwise/features/settings/data/services/arabic_kurdish_pdf_shaper.dart';
import 'package:spendwise/features/settings/data/services/file_share_platform_io.dart';
import 'package:spendwise/features/settings/data/services/pdf_export_service.dart';

pw.Font _loadTestFont(String path) {
  final bytes = File(path).readAsBytesSync();
  return pw.Font.ttf(ByteData.sublistView(bytes));
}

void main() {
  test('PdfExportService builds valid PDF bytes in EN, CKB, and AR', () async {
    final baseFont = _loadTestFont('assets/fonts/Roboto-Regular.ttf');
    final boldFont = _loadTestFont('assets/fonts/Roboto-Medium.ttf');
    final nrtRegular = _loadTestFont('assets/fonts/NRT-Regular.ttf');
    final nrtBold = _loadTestFont('assets/fonts/NRT-Bold.ttf');

    final now = DateTime(2026, 12, 19);
    final expenses = [
      Expense(
        id: 1,
        title: 'قاوە لەگەڵ هاوڕێ (Coffee)',
        amount: 5000,
        categoryId: 1,
        date: now,
        note: 'بەیانی هەڵبژاردە لە ڕاپۆرت',
        createdAt: now,
        updatedAt: now,
      ),
      Expense(
        id: 2,
        title: 'Groceries',
        amount: 25000,
        categoryId: 1,
        date: now.subtract(const Duration(days: 1)),
        createdAt: now,
        updatedAt: now,
      ),
    ];
    final categoriesById = {
      1: Category(
        id: 1,
        name: 'Food',
        iconKey: 'restaurant',
        colorValue: 0xFFE65100,
        isDefault: true,
        createdAt: now,
      ),
    };

    for (final code in ['en', 'ckb', 'ar']) {
      final bytes = await const PdfExportService().buildPdfBytes(
        expenses: expenses,
        categoriesById: categoriesById,
        currencySymbol: 'IQD ',
        sortType: ExpenseSortType.amountDesc,
        l10n: AppLocalizations(Locale(code)),
        scopeDescription: 'All expenses',
        categoryDescription: 'All categories',
        baseFontOverride: baseFont,
        boldFontOverride: boldFont,
        arabicFontOverride: nrtRegular,
        nrtBoldFontOverride: nrtBold,
      );

      expect(bytes.length, greaterThan(500));
      expect(String.fromCharCodes(bytes.take(5)), '%PDF-');
    }
  });

  test('ArabicKurdishPdfShaper maps all Kurdish and Arabic strings to glyphs in NRT fonts', () {
    final doc = pw.Document();
    final pdfCtx = pw.Context(document: doc.document);
    final nrtRegular = _loadTestFont('assets/fonts/NRT-Regular.ttf');
    final nrtBold = _loadTestFont('assets/fonts/NRT-Bold.ttf');
    final regularCmap =
        (nrtRegular.getFont(pdfCtx) as PdfTtfFont).font.charToGlyphIndexMap;
    final boldCmap =
        (nrtBold.getFont(pdfCtx) as PdfTtfFont).font.charToGlyphIndexMap;

    for (final code in ['ckb', 'ar']) {
      final l10n = AppLocalizations(Locale(code));
      final samples = <String>[
        l10n.expenseReportTitle,
        l10n.generatedOnLabel,
        l10n.dateRangeScopeLabel,
        l10n.scopeAllExpenses,
        l10n.scopeThisMonth,
        l10n.dateLabel,
        l10n.titleLabel,
        l10n.categoryLabel,
        l10n.amountLabel,
        l10n.noteOptionalLabel,
        l10n.sortByLabel,
        l10n.transactionsLabel,
        'هەڵبژاردە ڕاپۆرت پێناسە کۆگا ڵا لا (دڵخواز) قاوە لە Mall 2026-12-21',
      ];
      for (final sample in samples) {
        for (final token in sample.split(RegExp(r'\s+'))) {
          final visual = ArabicKurdishPdfShaper.containsArabicOrKurdish(token)
              ? ArabicKurdishPdfShaper.shapeRtlTokenToVisual(token)
              : token;
          for (final rune in visual.runes) {
            expect(
              regularCmap.containsKey(rune),
              isTrue,
              reason:
                  'NRT-Regular missing rune U+${rune.toRadixString(16)} for "$token"',
            );
            expect(
              boldCmap.containsKey(rune),
              isTrue,
              reason:
                  'NRT-Bold missing rune U+${rune.toRadixString(16)} for "$token"',
            );
          }
        }
      }
    }

    // Check mirrored parentheses, initial/medial ڵ, and ڵا ligature output.
    final shapedParens = ArabicKurdishPdfShaper.shapeRtlTokenToVisual(
      '(دڵخواز)',
    );
    expect(shapedParens.startsWith('('), isTrue);
    expect(shapedParens.endsWith(')'), isTrue);
    expect(
      shapedParens.codeUnits.contains(0xE008),
      isTrue,
    ); // initial ڵ after د

    final shapedMedialLla = ArabicKurdishPdfShaper.shapeRtlTokenToVisual('بڵێ');
    expect(shapedMedialLla.codeUnits.contains(0xE009), isTrue); // medial ـڵـ

    final shapedLla = ArabicKurdishPdfShaper.shapeRtlTokenToVisual('ڵا');
    expect(shapedLla.codeUnits, [0xE003]);
  });

  test('ExpenseFilter.sortList orders by all sort types', () {
    final d1 = DateTime(2026, 12, 10);
    final d2 = DateTime(2026, 12, 12);
    final items = [
      Expense(
        id: 1,
        title: 'Taxi',
        amount: 10000,
        categoryId: 2,
        date: d1,
        createdAt: d1,
        updatedAt: d1,
      ),
      Expense(
        id: 2,
        title: 'Bread',
        amount: 2000,
        categoryId: 1,
        date: d2,
        createdAt: d2,
        updatedAt: d2,
      ),
    ];

    expect(ExpenseFilter.sortList(items, ExpenseSortType.dateDesc).first.id, 2);
    expect(ExpenseFilter.sortList(items, ExpenseSortType.dateAsc).first.id, 1);
    expect(
      ExpenseFilter.sortList(items, ExpenseSortType.amountDesc).first.id,
      1,
    );
    expect(
      ExpenseFilter.sortList(items, ExpenseSortType.amountAsc).first.id,
      2,
    );
    expect(
      ExpenseFilter.sortList(items, ExpenseSortType.titleAsc).first.title,
      'Bread',
    );
  });

  test('saveFileBytes writes file to directory and creates unique filenames on conflict', () async {
    final tempDir = await Directory.systemTemp.createTemp('spendwise_pdf_');
    addTearDown(() => tempDir.delete(recursive: true));

    final sampleBytes = Uint8List.fromList('%PDF-1.4\n%%EOF'.codeUnits);

    final firstPath = await saveFileBytes(
      bytes: sampleBytes,
      fileName: 'spendwise_expenses_2026-12-21.pdf',
      mimeType: 'application/pdf',
      directoryPathOverride: tempDir.path,
    );
    final secondPath = await saveFileBytes(
      bytes: sampleBytes,
      fileName: 'spendwise_expenses_2026-12-21.pdf',
      mimeType: 'application/pdf',
      directoryPathOverride: tempDir.path,
    );

    expect(firstPath.endsWith('spendwise_expenses_2026-12-21.pdf'), isTrue);
    expect(
      secondPath.endsWith('spendwise_expenses_2026-12-21 (1).pdf'),
      isTrue,
    );
    expect(File(firstPath).readAsBytesSync(), sampleBytes);
    expect(File(secondPath).readAsBytesSync(), sampleBytes);
  });

  test('save-to-storage strings are localized for EN, CKB, and AR', () {
    for (final code in ['en', 'ckb', 'ar']) {
      final l10n = AppLocalizations(Locale(code));
      expect(l10n.saveToDeviceAction.trim(), isNotEmpty);
      expect(l10n.savedPdfSuccess('report.pdf'), contains('report.pdf'));
    }
  });
}
