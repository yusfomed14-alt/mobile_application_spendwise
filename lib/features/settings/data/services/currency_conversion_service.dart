import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../../../../core/constants/app_constants.dart';

/// Source used to resolve an exchange rate.
enum ExchangeRateSource { liveMarket, geminiSearch, offlineFallback }

/// Result of resolving an exchange rate between two currencies.
class ExchangeRateResult {
  const ExchangeRateResult({
    required this.rate,
    required this.fromCode,
    required this.toCode,
    required this.source,
    this.rateDate,
    this.warningMessage,
  });

  final double rate;
  final String fromCode;
  final String toCode;
  final ExchangeRateSource source;
  final String? rateDate;
  final String? warningMessage;

  bool get fromGemini => source == ExchangeRateSource.geminiSearch;
  bool get isLive => source != ExchangeRateSource.offlineFallback;
}

/// Fetches today's live exchange rates from real-time FX APIs (with Gemini +
/// Google Search grounding as backup when configured, and offline fallback).
class CurrencyConversionService {
  CurrencyConversionService({http.Client? client})
    : _client = client ?? http.Client();

  final http.Client _client;

  static const String _compileTimeKey = String.fromEnvironment(
    'GEMINI_API_KEY',
  );

  static const String _geminiEndpoint =
      'https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash:generateContent';

  static const Duration _cacheTtl = Duration(minutes: 15);
  static final Map<
    String,
    ({DateTime fetchedAt, String? rateDate, Map<String, double> rates})
  >
  _rateTableCache = {};

  @visibleForTesting
  static void clearCache() => _rateTableCache.clear();

  /// Reference rates used only when all live network sources are unavailable.
  static const Map<String, double> _usdReferenceRates = {
    'USD': 1.0,
    'IQD': 1513.30,
    'EUR': 0.936,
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

  /// Computes a deterministic offline fallback rate using USD reference anchors.
  static double fallbackRate(String fromCode, String toCode) {
    if (fromCode == toCode) return 1.0;
    final fromPerUsd = _usdReferenceRates[fromCode];
    final toPerUsd = _usdReferenceRates[toCode];
    if (fromPerUsd == null || toPerUsd == null || fromPerUsd <= 0) {
      return 1.0;
    }
    return toPerUsd / fromPerUsd;
  }

  /// Resolves today's exchange rate from live FX endpoints, falling back to
  /// Gemini (with Google Search grounding when [apiKey] is set) and finally
  /// offline reference rates.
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
        source: ExchangeRateSource.liveMarket,
      );
    }

    // 0. Instant in-memory cache hit for recent live FX table fetches.
    final cached = _rateTableCache[fromCode];
    if (cached != null &&
        DateTime.now().difference(cached.fetchedAt) < _cacheTtl) {
      final cachedRate = cached.rates[toCode];
      if (cachedRate != null && cachedRate > 0) {
        return ExchangeRateResult(
          rate: cachedRate,
          fromCode: fromCode,
          toCode: toCode,
          source: ExchangeRateSource.liveMarket,
          rateDate: cached.rateDate,
        );
      }
    }

    // 1. Primary live FX endpoint (today's market rate, CORS-enabled, no key needed).
    final primary = await _fetchFromOpenErApi(fromCode, toCode);
    if (primary != null) return primary;

    // 2. Secondary live FX CDN endpoint.
    final secondary = await _fetchFromCurrencyApiCdn(fromCode, toCode);
    if (secondary != null) return secondary;

    // 3. Gemini with Google Search grounding when an API key is configured.
    final resolvedKey = (apiKey != null && apiKey.trim().isNotEmpty)
        ? apiKey.trim()
        : _compileTimeKey.trim();

    String? geminiWarning;
    if (resolvedKey.isNotEmpty) {
      final geminiResult = await _fetchFromGeminiWithSearch(
        fromCode: fromCode,
        toCode: toCode,
        apiKey: resolvedKey,
      );
      if (geminiResult.rate != null) {
        return ExchangeRateResult(
          rate: geminiResult.rate!,
          fromCode: fromCode,
          toCode: toCode,
          source: ExchangeRateSource.geminiSearch,
        );
      }
      geminiWarning = geminiResult.warning;
    }

    return ExchangeRateResult(
      rate: fallbackRate(fromCode, toCode),
      fromCode: fromCode,
      toCode: toCode,
      source: ExchangeRateSource.offlineFallback,
      warningMessage: geminiWarning,
    );
  }

  Future<ExchangeRateResult?> _fetchFromOpenErApi(
    String fromCode,
    String toCode,
  ) async {
    try {
      final uri = Uri.parse('https://open.er-api.com/v6/latest/$fromCode');
      final response = await _client
          .get(uri)
          .timeout(const Duration(seconds: 3));
      if (response.statusCode != 200) return null;

      final decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic>) return null;
      if (decoded['result'] != 'success') return null;

      final rates = decoded['rates'];
      if (rates is! Map<String, dynamic>) return null;

      final parsedRates = <String, double>{};
      for (final entry in rates.entries) {
        final v = entry.value;
        if (v is num && v > 0 && v.isFinite) {
          parsedRates[entry.key.toUpperCase()] = v.toDouble();
        }
      }
      final rate = parsedRates[toCode];
      if (rate == null) return null;

      final updateUtc = decoded['time_last_update_utc'] as String?;
      final dateLabel = _compactDateLabel(updateUtc);
      _rateTableCache[fromCode] = (
        fetchedAt: DateTime.now(),
        rateDate: dateLabel,
        rates: parsedRates,
      );

      return ExchangeRateResult(
        rate: rate,
        fromCode: fromCode,
        toCode: toCode,
        source: ExchangeRateSource.liveMarket,
        rateDate: dateLabel,
      );
    } catch (_) {
      return null;
    }
  }

  Future<ExchangeRateResult?> _fetchFromCurrencyApiCdn(
    String fromCode,
    String toCode,
  ) async {
    try {
      final fromLower = fromCode.toLowerCase();
      final toLower = toCode.toLowerCase();
      final uri = Uri.parse(
        'https://cdn.jsdelivr.net/npm/@fawazahmed0/currency-api@latest/v1/currencies/$fromLower.json',
      );
      final response = await _client
          .get(uri)
          .timeout(const Duration(seconds: 3));
      if (response.statusCode != 200) return null;

      final decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic>) return null;
      final baseMap = decoded[fromLower];
      if (baseMap is! Map<String, dynamic>) return null;
      final rawRate = baseMap[toLower];
      if (rawRate is! num) return null;

      final rate = rawRate.toDouble();
      if (rate <= 0 || !rate.isFinite) return null;

      return ExchangeRateResult(
        rate: rate,
        fromCode: fromCode,
        toCode: toCode,
        source: ExchangeRateSource.liveMarket,
        rateDate: decoded['date'] as String?,
      );
    } catch (_) {
      return null;
    }
  }

  Future<({double? rate, String? warning})> _fetchFromGeminiWithSearch({
    required String fromCode,
    required String toCode,
    required String apiKey,
  }) async {
    try {
      final uri = Uri.parse(_geminiEndpoint);
      final response = await _client
          .post(
            uri,
            headers: {
              'Content-Type': 'application/json',
              'x-goog-api-key': apiKey,
            },
            body: jsonEncode({
              'tools': [
                {'google_search': {}},
              ],
              'contents': [
                {
                  'parts': [
                    {
                      'text':
                          'Search for today\'s live exchange rate for converting 1 $fromCode to $toCode. '
                          'Reply ONLY with JSON in this exact format: {"rate": 1513.30}',
                    },
                  ],
                },
              ],
              'generationConfig': {'temperature': 0},
            }),
          )
          .timeout(const Duration(seconds: 5));

      if (response.statusCode != 200) {
        return (rate: null, warning: 'Gemini HTTP ${response.statusCode}');
      }

      final parsedRate = _extractRateFromGeminiResponse(response.body);
      if (parsedRate == null || parsedRate <= 0 || !parsedRate.isFinite) {
        return (rate: null, warning: 'Invalid rate format from Gemini');
      }
      return (rate: parsedRate, warning: null);
    } catch (e) {
      return (rate: null, warning: e.toString());
    }
  }

  static String? _compactDateLabel(String? rawUtc) {
    if (rawUtc == null || rawUtc.trim().isEmpty) return null;
    // Example: "Mon, 21 Dec 2026 00:02:31 +0000" -> "21 Dec 2026"
    final match = RegExp(r'\b\d{1,2}\s+[A-Za-z]{3}\s+\d{4}\b')
        .firstMatch(rawUtc);
    return match?.group(0) ?? rawUtc.trim();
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

    final trimmed = text
        .trim()
        .replaceAll(RegExp(r'^```(?:json)?\s*'), '')
        .replaceAll(RegExp(r'\s*```$'), '')
        .trim();
    try {
      final inner = jsonDecode(trimmed);
      if (inner is Map<String, dynamic> && inner['rate'] is num) {
        return (inner['rate'] as num).toDouble();
      }
      if (inner is num) {
        return inner.toDouble();
      }
    } catch (_) {
      // Fall through to regex extraction if response wrapped JSON in prose.
    }

    final match = RegExp(r'(\d+(?:\.\d+)?)').firstMatch(trimmed);
    return match == null ? null : double.tryParse(match.group(1)!);
  }

  /// Formats [rate] compactly for text fields without losing small-rate precision.
  static String formatRate(double rate) {
    if (rate >= 100) {
      return rate.toStringAsFixed(2).replaceFirst(RegExp(r'\.?0+$'), '');
    }
    if (rate >= 1) {
      return rate.toStringAsFixed(4).replaceFirst(RegExp(r'\.?0+$'), '');
    }
    return rate.toStringAsFixed(8).replaceFirst(RegExp(r'\.?0+$'), '');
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
