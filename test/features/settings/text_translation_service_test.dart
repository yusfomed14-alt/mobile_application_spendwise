import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:spendwise/core/database/spendwise_database.dart';
import 'package:spendwise/core/l10n/app_localizations.dart';
import 'package:spendwise/features/settings/data/services/text_translation_service.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
  });

  setUp(() {
    TextTranslationService.clearCache();
  });

  test('detectLanguage identifies English, Kurdish Sorani, Arabic, and skips numbers', () {
    expect(TextTranslationService.detectLanguage('Morning coffee'), 'en');
    expect(TextTranslationService.detectLanguage('قاوە لەگەڵ هاوڕێ'), 'ckb');
    expect(TextTranslationService.detectLanguage('قهوة الصباح'), 'ar');
    expect(
      TextTranslationService.detectLanguage(
        'خواردن',
        sourceLanguageHint: 'ckb',
      ),
      'ckb',
    );
    expect(TextTranslationService.detectLanguage('15000'), isNull);
    expect(TextTranslationService.detectLanguage('---'), isNull);
  });

  test(
    'translateBatch uses Gemini when active API key returns 200 JSON array',
    () async {
      final mockClient = MockClient((request) async {
        expect(request.url.host, 'generativelanguage.googleapis.com');
        return http.Response(
          jsonEncode({
            'candidates': [
              {
                'content': {
                  'parts': [
                    {'text': '["قاوە", "بەیانی"]'},
                  ],
                },
              },
            ],
          }),
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      });

      final service = TextTranslationService(client: mockClient);
      final result = await service.translateBatch(
        ['Coffee', 'Morning', 'Coffee', '1234'],
        targetLang: 'ckb',
        apiKey: 'test-key',
      );

      expect(result.source, TranslationApiSource.gemini);
      expect(result.failedCount, 0);
      expect(result.translations, {'Coffee': 'قاوە', 'Morning': 'بەیانی'});
    },
  );

  test('translateBatch falls back to MyMemory neural match on Gemini 403 and unescapes HTML', () async {
    final mockClient = MockClient((request) async {
      if (request.url.host == 'generativelanguage.googleapis.com') {
        return http.Response('{"error":{"code":403}}', 403);
      }
      expect(request.url.host, 'api.mymemory.translated.net');
      return http.Response(
        jsonEncode({
          'responseStatus': 200,
          'responseData': {'translatedText': 'chocolat'},
          'matches': [
            {
              'model': 'crowdsourced',
              'translation': 'chocolat',
              'created-by': 'community',
            },
            {
              'model': 'neural',
              'translation': 'Coffee &amp; Tea',
              'created-by': 'MT!',
            },
          ],
        }),
        200,
        headers: {'content-type': 'application/json; charset=utf-8'},
      );
    });

    final service = TextTranslationService(client: mockClient);
    final result = await service.translateBatch(
      ['قاوە'],
      targetLang: 'en',
      apiKey: 'restricted-key',
    );

    expect(result.source, TranslationApiSource.myMemory);
    expect(result.failedCount, 0);
    expect(result.translations['قاوە'], 'Coffee & Tea');
  });

  test('SpendWiseDatabase fetches and applies translations across expenses and custom categories', () async {
    final spendWiseDb = SpendWiseDatabase(
      factoryOverride: databaseFactoryFfi,
      customPath: inMemoryDatabasePath,
    );
    addTearDown(spendWiseDb.close);

    final db = await spendWiseDb.database;
    final nowIso = DateTime(2026, 12, 21).toIso8601String();
    final customCatId = await db.insert('categories', {
      'name': 'Gym',
      'icon_key': 'fitness_center',
      'color_value': 0xFF00897B,
      'is_default': 0,
      'created_at': nowIso,
    });
    await db.insert('expenses', {
      'title': 'Coffee',
      'amount': 5000.0,
      'category_id': customCatId,
      'date': '2026-12-21',
      'note': 'Morning break',
      'created_at': nowIso,
      'updated_at': nowIso,
    });

    final texts = await spendWiseDb.fetchTranslatableTexts();
    expect(texts, containsAll(['Coffee', 'Morning break', 'Gym']));

    final updated = await spendWiseDb.applyTextTranslations(
      translations: const {
        'Coffee': 'قاوە',
        'Morning break': 'پشووی بەیانی',
        'Gym': 'وەرزشگا',
      },
      targetLanguageCode: 'ckb',
    );
    expect(updated, 2); // 1 expense row + 1 custom category row

    final expenses = await db.query('expenses');
    expect(expenses.first['title'], 'قاوە');
    expect(expenses.first['note'], 'پشووی بەیانی');

    final customCats = await db.query(
      'categories',
      where: 'id = ?',
      whereArgs: [customCatId],
    );
    expect(customCats.first['name'], 'وەرزشگا');

    final langRow = await db.query(
      'settings',
      where: 'key = ?',
      whereArgs: ['language_code'],
    );
    expect(langRow.first['value'], 'ckb');
  });

  test('Translation UI strings exist for EN, CKB, and AR', () {
    for (final code in ['en', 'ckb', 'ar']) {
      final l10n = AppLocalizations(Locale(code));
      expect(l10n.translateDataTitle.trim(), isNotEmpty);
      expect(l10n.translateAllAction.trim(), isNotEmpty);
      expect(l10n.interfaceOnlyAction.trim(), isNotEmpty);
      expect(
        l10n.translatedSummaryMsg(3, l10n.languageDisplayName(code)),
        contains('3'),
      );
    }
  });
}
