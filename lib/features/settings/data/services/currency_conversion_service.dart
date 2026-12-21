import 'dart:convert';
import 'dart:math' as math;

import 'package:http/http.dart' as http;

import '../../../../core/constants/app_constants.dart';

/// Result of resolving an exchange rate between two currencies.
class ExchangeRateResult {
  const ExchangeRateResult({
    required this.rate,
    required this.fromCode,
    required this.toCode,
    required this.fromGemini,
    this.warningMessage,
  });

  final double rate;
  final String fromCode;
  final String toCode;
  final bool fromGemini;
  final String? warningMessage;
}

/// Fetches currency conversion rates using the Gemini API when configured,
/// with deterministic offline fallback rates when offline or unconfigured.
class CurrencyConversionService {
  CurrencyConversionService({http.Client? client})
    : _client = client ?? http.Client();

  final http.Client _client;

  static const String _compileTimeKey = String.fromEnvironment(
    'GEMINI_API_KEY',
  );

  static const String _geminiEndpoint =
      'https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash:generateContent';

  /// Approximate USD-based reference rates used when offline or API fails.
  static const Map<String, double> _usdReferenceRates = {
    'USD': 1.0,
    'IQD': 1310.0,
    'EUR': 0.92,
    'GBP': 0.79,
    'JPY': 155.0,
    'INR': 85.0,
  };

  /// Maps a SpendWise currency symbol to its ISO 4217 currency code.
  static String codeForSymbol(String symbol) {
    return switch (symbol.trim()) {
      'IQD' => 'IQD',
      r'$' => 'USD',
      '€' => 'EUR',
      '£' => 'GBP',
      '¥' => 'JPY',
      '₹' => 'INR',
      _ => symbol.trim().toUpperCase(),
    };
  }

  /// Computes a deterministic fallback rate using USD reference anchors.
  static double fallbackRate(String fromCode, String toCode) {
    if (fromCode == toCode) return 1.0;
    final fromPerUsd = _usdReferenceRates[fromCode];
    final toPerUsd = _usdReferenceRates[toCode];
    if (fromPerUsd == null || toPerUsd == null || fromPerUsd <= 0) {
      return 1.0;
    }
    return toPerUsd / fromPerUsd;
  }

  /// Resolves the live exchange rate via Gemini API when [apiKey] (or compile-time
  /// `GEMINI_API_KEY`) is available, falling back cleanly if unavailable.
  Future<ExchangeRateResult> fetchExchangeRate({
    required String fromSymbol,
    required String toSymbol,
    String? apiKey,
  }) async {
    final fromCode = codeForSymbol(fromSymbol);
    final toCode = codeForSymbol(toSymbol);

    if (fromCode == toCode) {
      return ExchangeRateResult(
        rate: 1.0,
        fromCode: fromCode,
        toCode: toCode,
        fromGemini: false,
      );
    }

    final resolvedKey = (apiKey != null && apiKey.trim().isNotEmpty)
        ? apiKey.trim()
        : _compileTimeKey.trim();

    if (resolvedKey.isEmpty) {
      return ExchangeRateResult(
        rate: fallbackRate(fromCode, toCode),
        fromCode: fromCode,
        toCode: toCode,
        fromGemini: false,
      );
    }

    try {
      final uri = Uri.parse(_geminiEndpoint);
      final response = await _client
          .post(
            uri,
            headers: {
              'Content-Type': 'application/json',
              'x-goog-api-key': resolvedKey,
            },
            body: jsonEncode({
              'contents': [
                {
                  'parts': [
                    {
                      'text':
                          'Provide the current market exchange rate for converting 1 $fromCode to $toCode. '
                          'Return ONLY a JSON object with a single numeric field "rate", for example {"rate": 1310.0}.',
                    },
                  ],
                },
              ],
              'generationConfig': {
                'temperature': 0,
                'responseMimeType': 'application/json',
              },
            }),
          )
          .timeout(const Duration(seconds: 8));

      if (response.statusCode != 200) {
        return ExchangeRateResult(
          rate: fallbackRate(fromCode, toCode),
          fromCode: fromCode,
          toCode: toCode,
          fromGemini: false,
          warningMessage: 'Gemini HTTP ${response.statusCode}',
        );
      }

      final parsedRate = _extractRateFromGeminiResponse(response.body);
      if (parsedRate == null || parsedRate <= 0 || !parsedRate.isFinite) {
        return ExchangeRateResult(
          rate: fallbackRate(fromCode, toCode),
          fromCode: fromCode,
          toCode: toCode,
          fromGemini: false,
          warningMessage: 'Invalid rate format from Gemini',
        );
      }

      return ExchangeRateResult(
        rate: parsedRate,
        fromCode: fromCode,
        toCode: toCode,
        fromGemini: true,
      );
    } catch (e) {
      return ExchangeRateResult(
        rate: fallbackRate(fromCode, toCode),
        fromCode: fromCode,
        toCode: toCode,
        fromGemini: false,
        warningMessage: e.toString(),
      );
    }
  }

  static double? _extractRateFromGeminiResponse(String responseBody) {
    final decoded = jsonDecode(responseBody);
    if (decoded is! Map<String, dynamic>) return null;
    final candidates = decoded['candidates'];
    if (candidates is! List || candidates.isEmpty) return null;
    final first = candidates.first;
    if (first is! Map<String, dynamic>) return null;
    final content = first['content'];
    if (content is! Map<String, dynamic>) return null;
    final parts = content['parts'];
    if (parts is! List || parts.isEmpty) return null;
    final text = (parts.first as Map<String, dynamic>)['text'] as String?;
    if (text == null || text.trim().isEmpty) return null;

    final trimmed = text.trim();
    try {
      final inner = jsonDecode(trimmed);
      if (inner is Map<String, dynamic> && inner['rate'] is num) {
        return (inner['rate'] as num).toDouble();
      }
      if (inner is num) {
        return inner.toDouble();
      }
    } catch (_) {
      // Fall through to regex extraction if response wrapped JSON in prose/fences.
    }

    final match = RegExp(r'(\d+(?:\.\d+)?)').firstMatch(trimmed);
    return match == null ? null : double.tryParse(match.group(1)!);
  }

  /// Formats [rate] compactly for text fields without trailing zeroes.
  static String formatRate(double rate) {
    if (rate >= 100) {
      return rate.toStringAsFixed(2).replaceFirst(RegExp(r'\.?0+$'), '');
    }
    if (rate >= 1) {
      return rate.toStringAsFixed(4).replaceFirst(RegExp(r'\.?0+$'), '');
    }
    return rate.toStringAsFixed(6).replaceFirst(RegExp(r'\.?0+$'), '');
  }

  /// Converts [amount] by [rate] and rounds for [decimalDigits] while obeying
  /// SQLite constraints (`> 0` for expenses, `>= 0` for budgets).
  static double convertAmount(
    double amount,
    double rate, {
    required int decimalDigits,
    required bool enforcePositive,
  }) {
    final raw = amount * rate;
    final factor = math.pow(10, decimalDigits).toDouble();
    final rounded = (raw * factor).round() / factor;
    final minVal = enforcePositive ? (1.0 / factor) : 0.0;
    return rounded.clamp(minVal, AppConstants.maxExpenseAmount).toDouble();
  }
}
