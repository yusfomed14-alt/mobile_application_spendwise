import 'package:flutter_test/flutter_test.dart';
import 'package:spendwise/core/database/spendwise_database.dart';
import 'package:spendwise/features/budgets/data/datasources/budget_local_datasource.dart';
import 'package:spendwise/features/budgets/data/models/budget_model.dart';
import 'package:spendwise/features/budgets/data/repositories/budget_repository_impl.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  late SpendWiseDatabase spendWiseDb;
  late BudgetLocalDatasource datasource;
  late BudgetRepositoryImpl repository;

  setUpAll(() {
    sqfliteFfiInit();
  });

  setUp(() async {
    spendWiseDb = SpendWiseDatabase(
      factoryOverride: databaseFactoryFfi,
      customPath: inMemoryDatabasePath,
    );
    await spendWiseDb.database;
    datasource = BudgetLocalDatasource(spendWiseDb);
    repository = BudgetRepositoryImpl(datasource);
  });

  tearDown(() async {
    await spendWiseDb.close();
  });

  test('BudgetModel toMap/fromMap round-trip', () {
    final now = DateTime(2026, 12, 12);
    final model = BudgetModel(
      id: 3,
      month: '2026-12',
      categoryId: null,
      amount: 300.0,
      createdAt: now,
      updatedAt: now,
    );
    final restored = BudgetModel.fromMap(model.toMap());
    expect(restored, model);
  });

  test(
    'upserts overall monthly budget without duplicating null category rows',
    () async {
      await repository.upsertBudget(monthKey: '2026-12', amount: 300.0);
      await repository.upsertBudget(monthKey: '2026-12', amount: 450.0);

      final all = (await repository.getBudgetsByMonth('2026-12')).dataOrNull!;
      expect(all.length, 1);
      expect(all.first.amount, 450.0);
      expect(all.first.isMonthlyOverall, isTrue);
    },
  );
}
