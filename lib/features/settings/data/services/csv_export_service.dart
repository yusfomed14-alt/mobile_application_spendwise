import 'dart:io';
import 'dart:ui';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../../../core/utils/date_utils.dart';
import '../../../categories/domain/entities/category.dart';
import '../../../expenses/domain/entities/expense.dart';

/// Builds and shares RFC-4180 CSV exports of expenses offline.
class CsvExportService {
  const CsvExportService();

  String buildCsv({
    required List<Expense> expenses,
    required Map<int, Category> categoriesById,
  }) {
    final buffer = StringBuffer('id,date,title,category,amount,note\n');
    for (final e in expenses) {
      final categoryName = categoriesById[e.categoryId]?.name ?? 'Unknown';
      buffer.writeln(
        [
          e.id ?? '',
          AppDateUtils.dateKey(e.date),
          _escapeCsv(e.title),
          _escapeCsv(categoryName),
          e.amount.toStringAsFixed(2),
          _escapeCsv(e.note ?? ''),
        ].join(','),
      );
    }
    return buffer.toString();
  }

  Future<String> exportAndShare({
    required List<Expense> expenses,
    required Map<int, Category> categoriesById,
    Rect? sharePositionOrigin,
  }) async {
    final csv = buildCsv(expenses: expenses, categoriesById: categoriesById);
    final dir = await getTemporaryDirectory();
    final fileName =
        'spendwise_expenses_${AppDateUtils.dateKey(DateTime.now())}.csv';
    final file = File(p.join(dir.path, fileName));
    await file.writeAsString(csv);

    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(file.path, mimeType: 'text/csv')],
        subject: 'SpendWise Expenses Export',
        sharePositionOrigin: sharePositionOrigin,
      ),
    );
    return file.path;
  }

  String _escapeCsv(String value) {
    final needsQuotes =
        value.contains(',') || value.contains('"') || value.contains('\n');
    if (!needsQuotes) return value;
    return '"${value.replaceAll('"', '""')}"';
  }
}
