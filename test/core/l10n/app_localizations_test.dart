import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spendwise/app.dart';
import 'package:spendwise/core/database/spendwise_database.dart';
import 'package:spendwise/core/utils/date_utils.dart';
import 'package:spendwise/injection.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
  });

  test('AppDateUtils formats month and relative dates in EN, CKB, and AR', () {
    expect(
      AppDateUtils.formatMonthYear('2026-12', languageCode: 'en'),
      'December 2026',
    );
    expect(
      AppDateUtils.formatMonthYear('2026-12', languageCode: 'ckb'),
      'کانوونی یەکەم 2026',
    );
    expect(
      AppDateUtils.formatMonthYear('2026-12', languageCode: 'ar'),
      'ديسمبر 2026',
    );

    final ref = DateTime(2026, 12, 19);
    expect(
      AppDateUtils.formatGroupHeader(
        '2026-12-19',
        reference: ref,
        languageCode: 'ckb',
      ),
      'ئەمڕۆ',
    );
    expect(
      AppDateUtils.formatGroupHeader(
        '2026-12-18',
        reference: ref,
        languageCode: 'ar',
      ),
      'أمس',
    );
  });

  testWidgets('Switches to Kurdish Sorani and Arabic with RTL direction', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 2200);
    tester.view.devicePixelRatio = 2.0;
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

    // Open Settings tab.
    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();

    // Switch to Kurdish Sorani.
    await tester.tap(find.text('کوردی (سۆرانی)'));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pumpAndSettle();

    expect(find.text('زمان'), findsOneWidget);
    expect(find.text('هێمای دراو'), findsOneWidget);
    expect(find.text('سەرەکی'), findsOneWidget);
    expect(
      Directionality.of(tester.element(find.text('زمان'))),
      TextDirection.rtl,
    );
    expect(
      MaterialLocalizations.of(tester.element(find.text('زمان'))).okButtonLabel,
      'باشە',
    );

    // Navigate to Home in Kurdish Sorani and verify RTL layout + localized text.
    await tester.tap(find.text('سەرەکی'));
    await tester.pumpAndSettle();
    expect(find.text('کۆی خەرجی'), findsOneWidget);
    expect(find.text('هیچ خەرجییەک بۆ ئەم مانگە نییە'), findsOneWidget);

    // Return to Settings and switch to Arabic.
    await tester.tap(find.text('ڕێکخستنەکان'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('العربية'));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pumpAndSettle();

    expect(find.text('اللغة'), findsOneWidget);
    expect(find.text('رمز العملة'), findsOneWidget);
    expect(find.text('الرئيسية'), findsOneWidget);
    expect(
      Directionality.of(tester.element(find.text('اللغة'))),
      TextDirection.rtl,
    );

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
    await tester.runAsync(() => db.close());
  });
}
