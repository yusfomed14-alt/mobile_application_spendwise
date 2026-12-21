import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:spendwise/core/l10n/app_localizations.dart';
import 'package:spendwise/features/categories/domain/entities/category.dart';
import 'package:spendwise/features/expenses/domain/entities/expense.dart';
import 'package:spendwise/features/expenses/domain/entities/expense_filter.dart';
import 'package:spendwise/features/settings/data/services/pdf_export_service.dart';

pw.Font _loadTestFont(String path) {
  final bytes = File(path).readAsBytesSync();
  return pw.Font.ttf(ByteData.sublistView(bytes));
}

void main() {
  test('PdfExportService builds valid PDF bytes in EN, CKB, and AR', () async {
    final baseFont = _loadTestFont('assets/fonts/Roboto-Regular.ttf');
    final boldFont = _loadTestFont('assets/fonts/Roboto-Medium.ttf');
    final arabicFont = _loadTestFont(
      'assets/fonts/NotoNaskhArabic-Regular.ttf',
    );

    final now = DateTime(2026, 12, 19);
    final expenses = [
      Expense(
        id: 1,
        title: 'قاوە',
        amount: 5000,
        categoryId: 1,
        date: now,
        note: 'بەیانی',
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
        arabicFontOverride: arabicFont,
      );

      expect(bytes.length, greaterThan(500));
      expect(String.fromCharCodes(bytes.take(5)), '%PDF-');
    }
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
}
