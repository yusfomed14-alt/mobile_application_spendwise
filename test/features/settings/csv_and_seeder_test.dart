import 'package:flutter_test/flutter_test.dart';
import 'package:spendwise/core/database/debug_expense_seeder.dart';
import 'package:spendwise/core/database/spendwise_database.dart';
import 'package:spendwise/features/categories/domain/entities/category.dart';
import 'package:spendwise/features/expenses/domain/entities/expense.dart';
import 'package:spendwise/features/settings/data/services/csv_export_service.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
  });

  test(
    'CsvExportService builds RFC-4180 CSV with escaped commas and quotes',
    () {
      final now = DateTime(2026, 12, 12);
      final csv = const CsvExportService().buildCsv(
        expenses: [
          Expense(
            id: 1,
            title: 'Lunch, Team',
            amount: 23.70,
            categoryId: 1,
            date: now,
            note: 'With "Alice"',
            createdAt: now,
            updatedAt: now,
          ),
        ],
        categoriesById: {
          1: Category(
            id: 1,
            name: 'Food',
            iconKey: 'restaurant',
            colorValue: 0xFFE65100,
            isDefault: true,
            createdAt: now,
          ),
        },
      );

      expect(csv, contains('id,date,title,category,amount,note'));
      expect(
        csv,
        contains('1,2026-12-12,"Lunch, Team",Food,23.70,"With ""Alice"""'),
      );
    },
  );

  test('DebugExpenseSeeder seeds 5,000 expenses in debug mode', () async {
    final dbWrapper = SpendWiseDatabase(
      factoryOverride: databaseFactoryFfi,
      customPath: inMemoryDatabasePath,
    );
    final db = await dbWrapper.database;
    final seeder = DebugExpenseSeeder(dbWrapper);

    final seeded = await seeder.seedExpenses(
      count: 5000,
      referenceDate: DateTime(2026, 12, 12),
    );
    expect(seeded, 5000);

    final countRow = await db.rawQuery('SELECT COUNT(*) AS cnt FROM expenses');
    expect(Sqflite.firstIntValue(countRow), 5000);

    // Insert a real user expense and verify clearSeededExpenses only deletes seeded rows.
    await db.insert('expenses', {
      'title': 'Coffee',
      'amount': 3500.0,
      'category_id': 1,
      'date': '2026-12-12',
      'note': 'Morning espresso',
      'created_at': '2026-12-12T08:00:00.000',
      'updated_at': '2026-12-12T08:00:00.000',
    });

    final removed = await seeder.clearSeededExpenses();
    expect(removed, 5000);

    final remainingRows = await db.query('expenses');
    expect(remainingRows.length, 1);
    expect(remainingRows.single['title'], 'Coffee');

    await dbWrapper.close();
  });
}
