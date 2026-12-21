import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:spendwise/features/settings/data/services/currency_conversion_service.dart';

void main() {
  setUp(CurrencyConversionService.clearCache);

  test(
    'CurrencyConversionService fetches live market rate from primary FX API',
    () async {
      final client = MockClient((request) async {
        if (request.url.host == 'open.er-api.com') {
          return http.Response(
            jsonEncode({
              'result': 'success',
              'time_last_update_utc': 'Mon, 21 Dec 2026 00:02:31 +0000',
              'rates': {'IQD': 1513.301657, 'EUR': 0.936057},
            }),
            200,
          );
        }
        return http.Response('Not found', 404);
      });

      final service = CurrencyConversionService(client: client);
      final result = await service.fetchExchangeRate(
        fromSymbol: r'$',
        toSymbol: 'IQD ',
      );

      expect(result.source, ExchangeRateSource.liveMarket);
      expect(result.isLive, isTrue);
      expect(result.rateDate, '21 Dec 2026');
      expect(result.rate, closeTo(1513.301657, 1e-6));
    },
  );

  test(
    'CurrencyConversionService falls back to backup CDN then Gemini Search',
    () async {
      String? capturedKey;
      Map<String, dynamic>? capturedBody;

      final client = MockClient((request) async {
        if (request.url.host == 'generativelanguage.googleapis.com') {
          capturedKey = request.headers['x-goog-api-key'];
          capturedBody = jsonDecode(request.body) as Map<String, dynamic>;
          return http.Response(
            jsonEncode({
              'candidates': [
                {
                  'content': {
                    'parts': [
                      {'text': '```json\n{"rate": 1514.25}\n```'},
                    ],
                  },
                },
              ],
            }),
            200,
          );
        }
        return http.Response('Service unavailable', 503);
      });

      final service = CurrencyConversionService(client: client);
      final result = await service.fetchExchangeRate(
        fromSymbol: r'$',
        toSymbol: 'IQD ',
        apiKey: 'test-key-123',
      );

      expect(capturedKey, 'test-key-123');
      expect(capturedBody?['tools'], [
        {'google_search': {}},
      ]);
      expect(result.fromGemini, isTrue);
      expect(result.source, ExchangeRateSource.geminiSearch);
      expect(result.rate, 1514.25);
    },
  );

  test(
    'CurrencyConversionService falls back to offline reference when all fail',
    () async {
      final failingClient = MockClient(
        (_) async => http.Response('Internal error', 500),
      );
      final service = CurrencyConversionService(client: failingClient);

      final httpFallback = await service.fetchExchangeRate(
        fromSymbol: r'$',
        toSymbol: 'IQD ',
        apiKey: 'test-key-123',
      );
      expect(httpFallback.source, ExchangeRateSource.offlineFallback);
      expect(httpFallback.rate, 1513.30);
      expect(httpFallback.warningMessage, 'Gemini HTTP 500');

      final noKeyFallback = await service.fetchExchangeRate(
        fromSymbol: 'IQD ',
        toSymbol: r'$',
        apiKey: '',
      );
      expect(noKeyFallback.source, ExchangeRateSource.offlineFallback);
      expect(noKeyFallback.rate, closeTo(1 / 1513.30, 1e-6));
    },
  );

  test('CurrencyConversionService.formatRate keeps 8-decimal precision for small rates', () {
    final iqdToUsd = 1 / 1513.301657;
    expect(CurrencyConversionService.formatRate(iqdToUsd), '0.00066081');
    expect(
      CurrencyConversionService.convertAmount(
        151330,
        iqdToUsd,
        decimalDigits: 2,
        enforcePositive: true,
      ),
      100.0,
    );
  });
}
