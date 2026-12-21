import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:spendwise/features/settings/data/services/currency_conversion_service.dart';

void main() {
  test(
    'CurrencyConversionService parses Gemini exchange rate response',
    () async {
      String? capturedKey;
      final client = MockClient((request) async {
        capturedKey = request.headers['x-goog-api-key'];
        return http.Response(
          jsonEncode({
            'candidates': [
              {
                'content': {
                  'parts': [
                    {'text': '{"rate": 1315.5}'},
                  ],
                },
              },
            ],
          }),
          200,
        );
      });

      final service = CurrencyConversionService(client: client);
      final result = await service.fetchExchangeRate(
        fromSymbol: r'$',
        toSymbol: 'IQD ',
        apiKey: 'test-key-123',
      );

      expect(capturedKey, 'test-key-123');
      expect(result.fromGemini, isTrue);
      expect(result.fromCode, 'USD');
      expect(result.toCode, 'IQD');
      expect(result.rate, 1315.5);
    },
  );

  test(
    'CurrencyConversionService falls back on HTTP failure or empty key',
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
      expect(httpFallback.fromGemini, isFalse);
      expect(httpFallback.rate, 1310.0);
      expect(httpFallback.warningMessage, 'Gemini HTTP 500');

      final noKeyFallback = await service.fetchExchangeRate(
        fromSymbol: 'IQD ',
        toSymbol: r'$',
        apiKey: '',
      );
      expect(noKeyFallback.fromGemini, isFalse);
      expect(noKeyFallback.rate, closeTo(1 / 1310.0, 1e-6));
    },
  );

  test(
    'CurrencyConversionService.convertAmount rounds and enforces bounds',
    () {
      expect(
        CurrencyConversionService.convertAmount(
          100,
          1310,
          decimalDigits: 0,
          enforcePositive: true,
        ),
        131000.0,
      );
      expect(
        CurrencyConversionService.convertAmount(
          10,
          0.0001,
          decimalDigits: 2,
          enforcePositive: true,
        ),
        0.01,
      );
    },
  );
}
