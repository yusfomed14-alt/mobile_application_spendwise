import 'package:flutter_test/flutter_test.dart';
import 'package:spendwise/core/database/spendwise_database.dart';
import 'package:spendwise/core/errors/failures.dart';
import 'package:spendwise/features/categories/data/datasources/category_local_datasource.dart';
import 'package:spendwise/features/categories/data/repositories/category_repository_impl.dart';
import 'package:spendwise/features/expenses/data/datasources/expense_local_datasource.dart';
import 'package:spendwise/features/expenses/data/models/expense_model.dart';
import 'package:spendwise/features/expenses/data/repositories/expense_repository_impl.dart';
import 'package:spendwise/features/expenses/domain/entities/expense.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  late SpendWiseDatabase spendWiseDb;
  late Database db;
  late CategoryLocalDatasource categoryDatasource;
  late CategoryRepositoryImpl categoryRepository;
  late ExpenseLocalDatasource expenseDatasource;
  late ExpenseRepositoryImpl expenseRepository;

  setUpAll(() {
    sqfliteFfiInit();
  });

  setUp(() async {
    spendWiseDb = SpendWiseDatabase(
      factoryOverride: databaseFactoryFfi,
      customPath: inMemoryDatabasePath,
    );
    db = await spendWiseDb.database;
    categoryDatasource = CategoryLocalDatasource(spendWiseDb);
    categoryRepository = CategoryRepositoryImpl(categoryDatasource);
    expenseDatasource = ExpenseLocalDatasource(spendWiseDb);
    expenseRepository = ExpenseRepositoryImpl(expenseDatasource);
  });

  tearDown(() async {
    await spendWiseDb.close();
  });

  test(
    'creates required tables, indexes, foreign_keys=ON, and 8 categories',
    () async {
      final fkResult = await db.rawQuery('PRAGMA foreign_keys');
      expect(fkResult.first['foreign_keys'], 1);

      final tables = await db.rawQuery(
        "SELECT name FROM sqlite_master WHERE type = 'table' AND name NOT LIKE 'sqlite_%'",
      );
      final tableNames = tables.map((r) => r['name'] as String).toSet();
      expect(
        tableNames,
        containsAll(['categories', 'expenses', 'budgets', 'settings']),
      );

      final indexes = await db.rawQuery(
        "SELECT name FROM sqlite_master WHERE type = 'index' AND name LIKE 'idx_%'",
      );
      final indexNames = indexes.map((r) => r['name'] as String).toSet();
      expect(
        indexNames,
        containsAll(['idx_expenses_date', 'idx_expenses_category_id']),
      );

      final categories = await categoryDatasource.getCategories();
      expect(categories.length, 8);
      expect(
        categories.map((c) => c.name),
        containsAll([
          'Food',
          'Transport',
          'Bills',
          'Shopping',
          'Entertainment',
          'Health',
          'Education',
          'Other',
        ]),
      );
    },
  );

  test(
    'sample month SUM and GROUP BY totals match Section 5.5 numbers',
    () async {
      final categories = await categoryDatasource.getCategories();
      final byName = {for (final c in categories) c.name: c.id!};
      final now = DateTime(2026, 12, 12);

      final sampleExpenses = [
        (title: 'Groceries', amount: 34.50, cat: 'Food', day: 2),
        (title: 'Lunch', amount: 23.70, cat: 'Food', day: 8),
        (title: 'Internet Bill', amount: 45.00, cat: 'Bills', day: 4),
        (title: 'Bus Pass', amount: 18.50, cat: 'Transport', day: 6),
        (title: 'Cinema', amount: 11.00, cat: 'Entertainment', day: 9),
        (title: 'Course Book', amount: 9.30, cat: 'Education', day: 11),
      ];

      for (final item in sampleExpenses) {
        await expenseDatasource.insertExpense(
          ExpenseModel(
            title: item.title,
            amount: item.amount,
            categoryId: byName[item.cat]!,
            date: DateTime(2026, 12, item.day),
            createdAt: now,
            updatedAt: now,
          ),
        );
      }

      final monthTotal = await expenseDatasource.getMonthTotal('2026-12');
      expect(monthTotal, closeTo(142.00, 0.001));

      final categoryTotals = await expenseDatasource.getCategoryTotals(
        '2026-12',
      );
      final totalMap = {
        for (final ct in categoryTotals) ct.categoryName: ct.totalAmount,
      };

      expect(totalMap['Food'], closeTo(58.20, 0.001));
      expect(totalMap['Bills'], closeTo(45.00, 0.001));
      expect(totalMap['Transport'], closeTo(18.50, 0.001));
      expect(totalMap['Entertainment'], closeTo(11.00, 0.001));
      expect(totalMap['Education'], closeTo(9.30, 0.001));
      expect(categoryTotals.length, 5);
    },
  );

  test('enforces foreign key RESTRICT when deleting category in use', () async {
    final addedCat = (await categoryRepository.addCategory(
      name: 'Coffee',
      iconKey: 'coffee',
      colorValue: 0xFF6D4C41,
    )).dataOrNull!;

    final now = DateTime(2026, 12, 12);
    await expenseRepository.addExpense(
      Expense(
        title: 'Espresso',
        amount: 4.50,
        categoryId: addedCat.id!,
        date: now,
        createdAt: now,
        updatedAt: now,
      ),
    );

    // Direct SQLite delete fails with FK constraint error.
    await expectLater(
      () => db.delete('categories', where: 'id = ?', whereArgs: [addedCat.id]),
      throwsA(isA<DatabaseException>()),
    );

    // Repository delete returns ConflictFailure.
    final deleteRes = await categoryRepository.deleteCategory(addedCat.id!);
    expect(deleteRes.isFailure, isTrue);
    expect(deleteRes.failureOrNull, isA<ConflictFailure>());
  });

  test('allows deleting unused custom category', () async {
    final addedCat = (await categoryRepository.addCategory(
      name: 'Pets',
      iconKey: 'pets',
      colorValue: 0xFF43A047,
    )).dataOrNull!;

    final deleteRes = await categoryRepository.deleteCategory(addedCat.id!);
    expect(deleteRes.isSuccess, isTrue);
  });
}
