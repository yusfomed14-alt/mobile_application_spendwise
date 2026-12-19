import 'dart:math';

import 'package:flutter/foundation.dart';

import '../utils/date_utils.dart';
import 'spendwise_database.dart';

/// Debug-only helper to seed 5,000 synthetic expenses for performance testing.
class DebugExpenseSeeder {
  const DebugExpenseSeeder(this._database);

  final SpendWiseDatabase _database;

  static const List<String> _sampleTitles = [
    'Coffee',
    'Groceries',
    'Bus Ticket',
    'Lunch',
    'Electric Bill',
    'Book',
    'Movie Night',
    'Pharmacy',
    'Online Order',
    'Dinner',
  ];

  /// Inserts [count] (default 5,000) expenses in a single batch.
  /// Guarded with [kDebugMode] so it is a no-op in release builds.
  Future<int> seedExpenses({int count = 5000, DateTime? referenceDate}) async {
    if (!kDebugMode) return 0;

    final db = await _database.database;
    final catRows = await db.query('categories', columns: ['id']);
    if (catRows.isEmpty) return 0;

    final categoryIds = catRows.map((r) => r['id'] as int).toList();
    final rng = Random(42);
    final baseDate = referenceDate ?? DateTime.now();
    final nowIso = baseDate.toIso8601String();

    await db.transaction((txn) async {
      final batch = txn.batch();
      for (var i = 0; i < count; i++) {
        final daysBack = rng.nextInt(180);
        final date = baseDate.subtract(Duration(days: daysBack));
        final amount = ((rng.nextInt(9500) + 150) / 100.0);
        final title = _sampleTitles[i % _sampleTitles.length];
        final categoryId = categoryIds[rng.nextInt(categoryIds.length)];

        batch.insert('expenses', {
          'title': '$title #${i + 1}',
          'amount': amount,
          'category_id': categoryId,
          'date': AppDateUtils.dateKey(date),
          'note': i % 3 == 0 ? 'Debug seeded entry' : null,
          'created_at': nowIso,
          'updated_at': nowIso,
        });
      }
      await batch.commit(noResult: true);
    });

    return count;
  }
}
