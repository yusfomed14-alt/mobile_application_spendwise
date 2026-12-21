import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spendwise/app.dart';
import 'package:spendwise/core/database/spendwise_database.dart';
import 'package:spendwise/injection.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
  });

  testWidgets(
    'Add expense form shows validation errors and saves valid entry',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1080, 2200);
      tester.view.devicePixelRatio = 2.5;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final db = SpendWiseDatabase(
        factoryOverride: databaseFactoryFfi,
        customPath: inMemoryDatabasePath,
      );
      final deps = AppDependencies(database: db);
      await tester.runAsync(() => db.database);

      await tester.pumpWidget(SpendWiseApp(dependencies: deps));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pumpAndSettle();

      // Empty state is visible initially.
      expect(find.text('No expenses this month'), findsOneWidget);

      // Navigate to Add Expense screen.
      await tester.tap(find.byType(FloatingActionButton));
      await tester.pumpAndSettle();
      expect(find.text('Add Expense'), findsOneWidget);

      // Submit empty form -> validation messages appear.
      await tester.tap(find.text('Save Expense'));
      await tester.pump();
      expect(find.text('Amount is required'), findsOneWidget);
      expect(find.text('Title is required'), findsOneWidget);

      // Enter invalid non-positive amount -> amount validation message appears.
      await tester.enterText(find.byType(TextFormField).at(0), '0');
      await tester.enterText(find.byType(TextFormField).at(1), 'Coffee');
      await tester.tap(find.text('Save Expense'));
      await tester.pump();
      expect(find.text('Amount must be greater than 0'), findsOneWidget);

      // Enter valid amount -> saves to SQLite and returns to Home.
      await tester.enterText(find.byType(TextFormField).at(0), '2500');
      await tester.tap(find.text('Save Expense'));
      for (var i = 0; i < 20; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 50)),
        );
        await tester.pump();
        if (find.text('Add Expense').evaluate().isEmpty) break;
      }
      await tester.pumpAndSettle();

      expect(find.text('Coffee'), findsOneWidget);
      expect(find.text('IQD 2,500'), findsWidgets);
      expect(find.text('No expenses this month'), findsNothing);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
      await tester.runAsync(() => db.close());
    },
  );
}
