import 'package:flutter_test/flutter_test.dart';
import 'package:spendwise/app.dart';
import 'package:spendwise/core/database/spendwise_database.dart';
import 'package:spendwise/injection.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
  });

  testWidgets('SpendWiseApp renders Home shell with empty state', (
    WidgetTester tester,
  ) async {
    final db = SpendWiseDatabase(
      factoryOverride: databaseFactoryFfi,
      customPath: inMemoryDatabasePath,
    );
    final deps = AppDependencies(database: db);

    await tester.runAsync(() async {
      await db.database;
    });

    await tester.pumpWidget(SpendWiseApp(dependencies: deps));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pumpAndSettle();

    expect(find.text('SpendWise'), findsOneWidget);
    expect(find.text('No expenses this month'), findsOneWidget);

    await tester.runAsync(() => db.close());
  });
}
