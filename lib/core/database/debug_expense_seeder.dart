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
        final amount = ((rng.nextInt(200) + 4) * 250).toDouble();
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

  static final RegExp _seededTitlePattern = RegExp(
    r'^(Coffee|Groceries|Bus Ticket|Lunch|Electric Bill|Book|Movie Night|Pharmacy|Online Order|Dinner) #\d+$',
  );

  /// Deletes expenses previously inserted by [seedExpenses].
  /// Guarded with [kDebugMode] so it is a no-op in release builds.
  Future<int> clearSeededExpenses() async {
    if (!kDebugMode) return 0;

    final db = await _database.database;
    final candidates = await db.query(
      'expenses',
      columns: ['id', 'title', 'note'],
      where: "note = ? OR title LIKE ?",
      whereArgs: ['Debug seeded entry', '% #%'],
    );

    final idsToDelete = <int>[];
    for (final row in candidates) {
      final id = row['id'] as int?;
      final title = row['title'] as String? ?? '';
      final note = row['note'] as String?;
      if (id != null &&
          (note == 'Debug seeded entry' ||
              _seededTitlePattern.hasMatch(title))) {
        idsToDelete.add(id);
      }
    }

    if (idsToDelete.isEmpty) return 0;

    await db.transaction((txn) async {
      const chunkSize = 500;
      for (var i = 0; i < idsToDelete.length; i += chunkSize) {
        final chunk = idsToDelete.sublist(
          i,
          (i + chunkSize).clamp(0, idsToDelete.length),
        );
        final placeholders = List.filled(chunk.length, '?').join(',');
        await txn.delete(
          'expenses',
          where: 'id IN ($placeholders)',
          whereArgs: chunk,
        );
      }
    });

    return idsToDelete.length;
  }
}
