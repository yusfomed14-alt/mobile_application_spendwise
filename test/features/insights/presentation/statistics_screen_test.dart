import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:spendwise/core/database/spendwise_database.dart';
import 'package:spendwise/core/l10n/app_localizations.dart';
import 'package:spendwise/features/expenses/domain/entities/expense.dart';
import 'package:spendwise/features/expenses/presentation/screens/all_expenses_screen.dart';
import 'package:spendwise/features/insights/presentation/screens/statistics_screen.dart';
import 'package:spendwise/injection.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
  });

  testWidgets('StatisticsScreen renders overview, charts, and breakdown', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 2400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final db = SpendWiseDatabase(
      factoryOverride: databaseFactoryFfi,
      customPath: inMemoryDatabasePath,
    );
    final deps = AppDependencies(database: db);
    await tester.runAsync(() => db.database);

    final now = DateTime.now();
    await tester.runAsync(() async {
      await deps.expenseRepository.addExpense(
        Expense(
          title: 'Lunch',
          amount: 15000,
          categoryId: 1,
          date: now,
          createdAt: now,
          updatedAt: now,
        ),
      );
      await deps.expenseRepository.addExpense(
        Expense(
          title: 'Taxi',
          amount: 5000,
          categoryId: 2,
          date: now,
          createdAt: now,
          updatedAt: now,
        ),
      );
    });

    await tester.pumpWidget(
      MultiProvider(
        providers: deps.createProviders(),
        child: const MaterialApp(home: StatisticsScreen()),
      ),
    );
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pumpAndSettle();

    expect(find.text('Monthly Spending'), findsOneWidget);
    expect(find.text('IQD 20,000'), findsWidgets);
    expect(find.text('Daily Spending Trend'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Spending by Day'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Spending by Day'), findsOneWidget);
    expect(find.text('Today'), findsOneWidget);
    expect(find.text('2 items'), findsOneWidget);

    await tester.tap(find.text('All Days'));
    await tester.pumpAndSettle();
    if (now.day > 1) {
      expect(find.text('No spending'), findsWidgets);
    }

    await tester.scrollUntilVisible(
      find.text('Spending Share'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Spending Share'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Category Breakdown'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Category Breakdown'), findsOneWidget);
    expect(find.text('Food'), findsWidgets);
    expect(find.text('Transport'), findsWidgets);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
    await tester.runAsync(() => db.close());
  });

  testWidgets('Kurdish InsightsGrid and compact Search do not overflow', (
    WidgetTester tester,
  ) async {
    // Narrow phone viewport similar to user screenshot.
    tester.view.physicalSize = const Size(360, 760);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final db = SpendWiseDatabase(
      factoryOverride: databaseFactoryFfi,
      customPath: inMemoryDatabasePath,
    );
    final deps = AppDependencies(database: db);
    await tester.runAsync(() => db.database);

    await tester.pumpWidget(
      MultiProvider(
        providers: deps.createProviders(),
        child: MaterialApp(
          locale: const Locale('ckb'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: const StatisticsScreen(),
        ),
      ),
    );
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pumpAndSettle();
    final statsErr = tester.takeException();
    expect(
      statsErr,
      isNull,
      reason: statsErr is FlutterError ? statsErr.toStringDeep() : '$statsErr',
    );

    // Compact height simulating open keyboard on AllExpensesScreen empty state.
    tester.view.physicalSize = const Size(360, 380);
    await tester.pumpWidget(
      MultiProvider(
        providers: deps.createProviders(),
        child: MaterialApp(
          locale: const Locale('ckb'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: const AllExpensesScreen(),
        ),
      ),
    );
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pumpAndSettle();
    final searchErr = tester.takeException();
    expect(searchErr, isNull, reason: 'Search overflow: $searchErr');

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
    await tester.runAsync(() => db.close());
  });
}
