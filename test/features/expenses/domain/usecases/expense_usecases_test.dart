import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:spendwise/core/errors/failures.dart';
import 'package:spendwise/core/errors/result.dart';
import 'package:spendwise/features/expenses/domain/entities/category_total.dart';
import 'package:spendwise/features/expenses/domain/entities/expense.dart';
import 'package:spendwise/features/expenses/domain/entities/expense_filter.dart';
import 'package:spendwise/features/expenses/domain/repositories/expense_repository.dart';
import 'package:spendwise/features/expenses/domain/usecases/add_expense.dart';
import 'package:spendwise/features/expenses/domain/usecases/delete_expense.dart';
import 'package:spendwise/features/expenses/domain/usecases/get_category_totals.dart';
import 'package:spendwise/features/expenses/domain/usecases/get_expenses_by_month.dart';
import 'package:spendwise/features/expenses/domain/usecases/get_month_total.dart';
import 'package:spendwise/features/expenses/domain/usecases/search_expenses.dart';
import 'package:spendwise/features/expenses/domain/usecases/update_expense.dart';

class MockExpenseRepository extends Mock implements ExpenseRepository {}

void main() {
  late MockExpenseRepository repository;
  late AddExpense addExpense;
  late UpdateExpense updateExpense;
  late DeleteExpense deleteExpense;
  late GetExpensesByMonth getExpensesByMonth;
  late GetMonthTotal getMonthTotal;
  late GetCategoryTotals getCategoryTotals;
  late SearchExpenses searchExpenses;

  final now = DateTime(2026, 12, 12);
  final sampleExpense = Expense(
    id: 1,
    title: '  Coffee  ',
    amount: 4.5,
    categoryId: 1,
    date: now,
    note: '  Morning latte ',
    createdAt: now,
    updatedAt: now,
  );

  setUpAll(() {
    registerFallbackValue(sampleExpense);
    registerFallbackValue(const ExpenseFilter());
  });

  setUp(() {
    repository = MockExpenseRepository();
    addExpense = AddExpense(repository);
    updateExpense = UpdateExpense(repository);
    deleteExpense = DeleteExpense(repository);
    getExpensesByMonth = GetExpensesByMonth(repository);
    getMonthTotal = GetMonthTotal(repository);
    getCategoryTotals = GetCategoryTotals(repository);
    searchExpenses = SearchExpenses(repository);
  });

  test('AddExpense trims title/note and delegates to repository', () async {
    when(() => repository.addExpense(any())).thenAnswer(
      (inv) async => Success(inv.positionalArguments.first as Expense),
    );

    final result = await addExpense(sampleExpense);
    expect(result.isSuccess, isTrue);
    expect(result.dataOrNull!.title, 'Coffee');
    expect(result.dataOrNull!.note, 'Morning latte');
    verify(() => repository.addExpense(any())).called(1);
  });

  test(
    'AddExpense rejects non-positive amount without calling repository',
    () async {
      final result = await addExpense(sampleExpense.copyWith(amount: 0));
      expect(result.isFailure, isTrue);
      expect(result.failureOrNull, isA<ValidationFailure>());
      verifyNever(() => repository.addExpense(any()));
    },
  );

  test('UpdateExpense requires non-null id', () async {
    final noId = Expense(
      title: 'Tea',
      amount: 3.0,
      categoryId: 1,
      date: now,
      createdAt: now,
      updatedAt: now,
    );
    final result = await updateExpense(noId);
    expect(result.isFailure, isTrue);
    expect(result.failureOrNull, isA<ValidationFailure>());
    verifyNever(() => repository.updateExpense(any()));
  });

  test('DeleteExpense, GetExpensesByMonth, GetMonthTotal, GetCategoryTotals, SearchExpenses delegate', () async {
    when(() => repository.deleteExpense(1))
        .thenAnswer((_) async => const Success(null));
    when(() => repository.getExpensesByMonth('2026-12'))
        .thenAnswer((_) async => Success([sampleExpense]));
    when(() => repository.getMonthTotal('2026-12'))
        .thenAnswer((_) async => const Success(142.0));
    when(() => repository.getCategoryTotals('2026-12')).thenAnswer(
      (_) async => const Success([
        CategoryTotal(
          categoryId: 1,
          categoryName: 'Food',
          iconKey: 'restaurant',
          colorValue: 0xFFE65100,
          totalAmount: 58.2,
          expenseCount: 2,
          percentage: 40.98,
        ),
      ]),
    );
    when(() => repository.searchExpenses(any()))
        .thenAnswer((_) async => Success([sampleExpense]));

    expect((await deleteExpense(1)).isSuccess, isTrue);
    expect((await getExpensesByMonth('2026-12')).dataOrNull, [sampleExpense]);
    expect((await getMonthTotal('2026-12')).dataOrNull, 142.0);
    expect((await getCategoryTotals('2026-12')).dataOrNull!.length, 1);
    expect(
      (await searchExpenses(const ExpenseFilter(query: 'Coffee'))).dataOrNull,
      [sampleExpense],
    );
  });
}
