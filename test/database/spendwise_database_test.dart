import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:spendwise/core/constants/app_constants.dart';
import 'package:spendwise/core/database/spendwise_database.dart';
import 'package:spendwise/core/errors/failures.dart';
import 'package:spendwise/features/categories/data/datasources/category_local_datasource.dart';
import 'package:spendwise/features/categories/data/repositories/category_repository_impl.dart';
import 'package:spendwise/features/expenses/data/datasources/expense_local_datasource.dart';
import 'package:spendwise/features/expenses/data/models/expense_model.dart';
import 'package:spendwise/features/expenses/data/repositories/expense_repository_impl.dart';
import 'package:spendwise/features/expenses/domain/entities/expense.dart';
import 'package:spendwise/features/expenses/domain/entities/expense_filter.dart';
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

  test('seeds Iraqi Dinar as default currency in settings', () async {
    final rows = await db.query(
      'settings',
      where: 'key = ?',
      whereArgs: ['currency_symbol'],
    );
    expect(rows.single['value'], AppConstants.defaultCurrencySymbol);
    expect(rows.single['value'], 'IQD ');
  });

  test('upgrades legacy v1 USD currency setting to Iraqi Dinar', () async {
    final tempDir = Directory.systemTemp.createTempSync('spendwise_v1_test_');
    addTearDown(() => tempDir.deleteSync(recursive: true));
    final dbPath = '${tempDir.path}/legacy.db';

    final v1Db = await databaseFactoryFfi.openDatabase(
      dbPath,
      options: OpenDatabaseOptions(
        version: 1,
        onCreate: (legacyDb, _) async {
          await legacyDb.execute(
            'CREATE TABLE settings (key TEXT PRIMARY KEY, value TEXT NOT NULL)',
          );
          await legacyDb.insert('settings', {
            'key': 'currency_symbol',
            'value': r'$',
          });
        },
      ),
    );
    await v1Db.close();

    final upgraded = SpendWiseDatabase(
      factoryOverride: databaseFactoryFfi,
      customPath: dbPath,
    );
    final upgradedDb = await upgraded.database;
    final rows = await upgradedDb.query(
      'settings',
      where: 'key = ?',
      whereArgs: ['currency_symbol'],
    );
    expect(rows.single['value'], 'IQD ');
    await upgraded.close();
  });

  test(
    'clearAllData deletes expenses, budgets, and custom categories',
    () async {
      final customCat = (await categoryRepository.addCategory(
        name: 'Snacks',
        iconKey: 'fastfood',
        colorValue: 0xFFE65100,
      )).dataOrNull!;

      final now = DateTime(2026, 12, 12);
      await expenseRepository.addExpense(
        Expense(
          title: 'Chips',
          amount: 1500,
          categoryId: customCat.id!,
          date: now,
          createdAt: now,
          updatedAt: now,
        ),
      );
      await db.insert('budgets', {
        'month': '2026-12',
        'category_id': null,
        'amount': 500000.0,
        'created_at': now.toIso8601String(),
        'updated_at': now.toIso8601String(),
      });

      await spendWiseDb.clearAllData();

      expect((await db.query('expenses')).isEmpty, isTrue);
      expect((await db.query('budgets')).isEmpty, isTrue);
      final categories = await categoryDatasource.getCategories();
      expect(categories.length, 8);
      expect(categories.every((c) => c.isDefault), isTrue);
    },
  );

  test('searchExpenses filters by text/amount/category and sorts', () async {
    final now = DateTime(2026, 12, 12);
    await expenseRepository.addExpense(
      Expense(
        title: 'Taxi Ride',
        amount: 12000,
        categoryId: 2,
        date: DateTime(2026, 12, 10),
        createdAt: now,
        updatedAt: now,
      ),
    );
    await expenseRepository.addExpense(
      Expense(
        title: 'Alpha Coffee',
        amount: 4000,
        categoryId: 1,
        date: DateTime(2026, 12, 12),
        createdAt: now,
        updatedAt: now,
      ),
    );

    final byAmount = await expenseDatasource.searchExpenses(
      const ExpenseFilter(query: '12000'),
    );
    expect(byAmount.length, 1);
    expect(byAmount.first.title, 'Taxi Ride');

    final byCategory = await expenseDatasource.searchExpenses(
      const ExpenseFilter(query: 'Food'),
    );
    expect(byCategory.length, 1);
    expect(byCategory.first.title, 'Alpha Coffee');

    final sortedAsc = await expenseDatasource.searchExpenses(
      const ExpenseFilter(sortType: ExpenseSortType.amountAsc),
    );
    expect(sortedAsc.map((e) => e.title).toList(), [
      'Alpha Coffee',
      'Taxi Ride',
    ]);

    final sortedTitle = await expenseDatasource.searchExpenses(
      const ExpenseFilter(sortType: ExpenseSortType.titleAsc),
    );
    expect(sortedTitle.map((e) => e.title).toList(), [
      'Alpha Coffee',
      'Taxi Ride',
    ]);
  });

  test(
    'convertAllAmounts converts expenses, budgets, and currency symbol',
    () async {
      final now = DateTime(2026, 12, 12);
      await expenseRepository.addExpense(
        Expense(
          title: 'Dinner',
          amount: 26200,
          categoryId: 1,
          date: now,
          createdAt: now,
          updatedAt: now,
        ),
      );
      await db.insert('budgets', {
        'month': '2026-12',
        'category_id': null,
        'amount': 131000.0,
        'created_at': now.toIso8601String(),
        'updated_at': now.toIso8601String(),
      });

      await spendWiseDb.convertAllAmounts(
        rate: 1 / 1310.0,
        targetCurrencySymbol: r'$',
      );

      final expRows = await db.query('expenses');
      expect((expRows.single['amount'] as num).toDouble(), closeTo(20.0, 0.01));

      final budgetRows = await db.query('budgets');
      expect(
        (budgetRows.single['amount'] as num).toDouble(),
        closeTo(100.0, 0.01),
      );

      final settingsRows = await db.query(
        'settings',
        where: 'key = ?',
        whereArgs: ['currency_symbol'],
      );
      expect(settingsRows.single['value'], r'$');
    },
  );

  test(
    'convertAllAmounts converts expenses, budgets, and currency symbol',
    () async {
      final now = DateTime(2026, 12, 12);
      await expenseRepository.addExpense(
        Expense(
          title: 'Dinner',
          amount: 26200,
          categoryId: 1,
          date: now,
          createdAt: now,
          updatedAt: now,
        ),
      );
      await db.insert('budgets', {
        'month': '2026-12',
        'category_id': null,
        'amount': 131000.0,
        'created_at': now.toIso8601String(),
        'updated_at': now.toIso8601String(),
      });

      await spendWiseDb.convertAllAmounts(
        rate: 1 / 1310.0,
        targetCurrencySymbol: r'$',
      );

      final expRows = await db.query('expenses');
      expect((expRows.single['amount'] as num).toDouble(), closeTo(20.0, 0.01));

      final budgetRows = await db.query('budgets');
      expect(
        (budgetRows.single['amount'] as num).toDouble(),
        closeTo(100.0, 0.01),
      );

      final settingsRows = await db.query(
        'settings',
        where: 'key = ?',
        whereArgs: ['currency_symbol'],
      );
      expect(settingsRows.single['value'], r'$');
    },
  );
}
