import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

/// API provider used to perform a translation batch.
enum TranslationApiSource { gemini, myMemory }

/// Result returned when translating a collection of unique strings.
class BatchTranslationResult {
  const BatchTranslationResult({
    required this.translations,
    required this.source,
    required this.failedCount,
  });

  /// Map of original trimmed text -> translated text.
  final Map<String, String> translations;
  final TranslationApiSource source;
  final int failedCount;
}

/// Translates user-entered text (expense titles, notes, and custom category
/// names) between English (`en`), Kurdish Sorani (`ckb`), and Arabic (`ar`).
///
/// Uses Gemini AI when an active API key is supplied, and falls back seamlessly
/// to the MyMemory Neural Machine Translation REST API.
class TextTranslationService {
  TextTranslationService({http.Client? client})
    : _client = client ?? http.Client();

  final http.Client _client;

  static const String _compileTimeKey = String.fromEnvironment(
    'GEMINI_API_KEY',
  );

  static const String _geminiEndpoint =
      'https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash:generateContent';

  static final Map<String, String> _cache = <String, String>{};

  @visibleForTesting
  static void clearCache() => _cache.clear();

  // Characters specific to Kurdish Sorani Arabic-script orthography.
  static final RegExp _kurdishSpecificRegex = RegExp(
    r'[\u067E\u0686\u0695\u0698\u06A4\u06A9\u06AF\u06B5\u06BE\u06C6\u06CC\u06CE\u06D5]',
  );
  // Characters typical of standard Arabic (excluding shared bases).
  static final RegExp _arabicSpecificRegex = RegExp(
    r'[\u0622\u0623\u0624\u0625\u0629\u0630\u0635\u0636\u0637\u0638\u0643\u0649\u064A]',
  );
  static final RegExp _anyArabicScriptRegex = RegExp(
    r'[\u0621-\u064A\u066E-\u06D5]',
  );
  static final RegExp _latinRegex = RegExp(r'[A-Za-z]');

  /// Detects whether [text] is written in `'en'`, `'ckb'`, or `'ar'`,
  /// using [sourceLanguageHint] to disambiguate shared Arabic-script words,
  /// or returns `null` if it contains no translatable letters (e.g. numbers).
  static String? detectLanguage(String text, {String? sourceLanguageHint}) {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return null;

    if (_kurdishSpecificRegex.hasMatch(trimmed)) {
      return 'ckb';
    }
    if (_arabicSpecificRegex.hasMatch(trimmed)) {
      return 'ar';
    }
    if (_anyArabicScriptRegex.hasMatch(trimmed)) {
      if (sourceLanguageHint == 'ckb' || sourceLanguageHint == 'ar') {
        return sourceLanguageHint;
      }
      return 'ar';
    }
    if (_latinRegex.hasMatch(trimmed)) {
      return 'en';
    }
    return null;
  }

  /// Translates all distinct non-empty [texts] into [targetLang] (`en`, `ckb`,
  /// or `ar`).
  Future<BatchTranslationResult> translateBatch(
    Iterable<String> texts, {
    required String targetLang,
    String? sourceLanguageHint,
    String apiKey = '',
    void Function(int done, int total)? onProgress,
  }) async {
    final unique = <String>[];
    final seen = <String>{};
    for (final raw in texts) {
      final trimmed = raw.trim();
      if (trimmed.isEmpty || !seen.add(trimmed)) continue;
      if (detectLanguage(trimmed, sourceLanguageHint: sourceLanguageHint) ==
          null) {
        continue;
      }
      unique.add(trimmed);
    }

    final output = <String, String>{};
    final toTranslate = <String>[];
    final detectedSourceByText = <String, String>{};

    for (final item in unique) {
      final source = detectLanguage(
        item,
        sourceLanguageHint: sourceLanguageHint,
      );
      if (source == null || source == targetLang) {
        continue;
      }
      detectedSourceByText[item] = source;
      final cacheKey = '$source|$targetLang|$item';
      final cached = _cache[cacheKey];
      if (cached != null && cached.isNotEmpty) {
        output[item] = cached;
      } else {
        toTranslate.add(item);
      }
    }

    if (toTranslate.isEmpty) {
      onProgress?.call(0, 0);
      return BatchTranslationResult(
        translations: output,
        source: TranslationApiSource.myMemory,
        failedCount: 0,
      );
    }

    final effectiveKey = apiKey.trim().isNotEmpty
        ? apiKey.trim()
        : _compileTimeKey.trim();

    if (effectiveKey.isNotEmpty) {
      final geminiTranslated = await _tryGeminiBatch(
        toTranslate,
        targetLang: targetLang,
        apiKey: effectiveKey,
      );
      if (geminiTranslated != null && geminiTranslated.isNotEmpty) {
        for (final entry in geminiTranslated.entries) {
          final src = detectedSourceByText[entry.key] ?? 'auto';
          _cache['$src|$targetLang|${entry.key}'] = entry.value;
          output[entry.key] = entry.value;
        }
        onProgress?.call(toTranslate.length, toTranslate.length);
        return BatchTranslationResult(
          translations: output,
          source: TranslationApiSource.gemini,
          failedCount: toTranslate.length - geminiTranslated.length,
        );
      }
    }

    // Fallback: MyMemory Neural MT REST API in small concurrent batches.
    var completed = 0;
    var failed = 0;
    const chunkSize = 4;
    for (var i = 0; i < toTranslate.length; i += chunkSize) {
      final end = (i + chunkSize < toTranslate.length)
          ? i + chunkSize
          : toTranslate.length;
      final chunk = toTranslate.sublist(i, end);

      final results = await Future.wait([
        for (final item in chunk)
          _translateSingleViaMyMemory(
            item,
            sourceLang: detectedSourceByText[item] ?? 'en',
            targetLang: targetLang,
          ),
      ]);

      for (var j = 0; j < chunk.length; j++) {
        final original = chunk[j];
        final translated = results[j];
        if (translated != null && translated.trim().isNotEmpty) {
          final clean = translated.trim();
          final src = detectedSourceByText[original] ?? 'auto';
          _cache['$src|$targetLang|$original'] = clean;
          output[original] = clean;
        } else {
          failed++;
        }
        completed++;
        onProgress?.call(completed, toTranslate.length);
      }
    }

    return BatchTranslationResult(
      translations: output,
      source: TranslationApiSource.myMemory,
      failedCount: failed,
    );
  }

  Future<Map<String, String>?> _tryGeminiBatch(
    List<String> items, {
    required String targetLang,
    required String apiKey,
  }) async {
    final targetName = switch (targetLang) {
      'ckb' => 'Central Kurdish (Sorani, Arabic script)',
      'ar' => 'Arabic',
      _ => 'English',
    };

    final merged = <String, String>{};
    // Process in chunks of up to 40 strings per prompt so output JSON fits easily.
    const maxItemsPerPrompt = 40;
    for (var i = 0; i < items.length; i += maxItemsPerPrompt) {
      final end = (i + maxItemsPerPrompt < items.length)
          ? i + maxItemsPerPrompt
          : items.length;
      final slice = items.sublist(i, end);
      try {
        final response = await _client
            .post(
              Uri.parse(_geminiEndpoint),
              headers: {
                'Content-Type': 'application/json',
                'x-goog-api-key': apiKey,
              },
              body: jsonEncode({
                'contents': [
                  {
                    'parts': [
                      {
                        'text':
                            'Translate every string in this JSON array into $targetName '
                            '(keep numbers, brand names, and symbols unchanged). '
                            'Reply ONLY with a JSON array of translated strings in the same order and length:\n'
                            '${jsonEncode(slice)}',
                      },
                    ],
                  },
                ],
                'generationConfig': {'temperature': 0},
              }),
            )
            .timeout(const Duration(seconds: 8));

        if (response.statusCode != 200) {
          return null;
        }
        final decoded = _extractJsonArrayFromGemini(response.body);
        if (decoded == null || decoded.length != slice.length) {
          return null;
        }
        for (var j = 0; j < slice.length; j++) {
          final translated = decoded[j].trim();
          if (translated.isNotEmpty) {
            merged[slice[j]] = translated;
          }
        }
      } catch (_) {
        return null;
      }
    }
    return merged;
  }

  static List<String>? _extractJsonArrayFromGemini(String responseBody) {
    try {
      final root = jsonDecode(responseBody) as Map<String, dynamic>;
      final candidates = root['candidates'] as List<dynamic>?;
      if (candidates == null || candidates.isEmpty) return null;
      final content =
          (candidates.first as Map<String, dynamic>)['content']
              as Map<String, dynamic>?;
      final parts = content?['parts'] as List<dynamic>?;
      if (parts == null || parts.isEmpty) return null;

      final text = (parts.first as Map<String, dynamic>)['text']?.toString();
      if (text == null || text.isEmpty) return null;

      final start = text.indexOf('[');
      final end = text.lastIndexOf(']');
      if (start == -1 || end <= start) return null;

      final list = jsonDecode(text.substring(start, end + 1)) as List<dynamic>;
      return list.map((e) => e.toString()).toList();
    } catch (_) {
      return null;
    }
  }

  Future<String?> _translateSingleViaMyMemory(
    String text, {
    required String sourceLang,
    required String targetLang,
  }) async {
    if (sourceLang == targetLang) return text;

    try {
      final uri = Uri.https('api.mymemory.translated.net', '/get', {
        'q': text,
        'langpair': '$sourceLang|$targetLang',
      });
      final response = await _client
          .get(uri)
          .timeout(const Duration(seconds: 7));
      if (response.statusCode != 200) return null;

      final decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic>) return null;
      if (decoded['responseStatus'] != 200) return null;

      // Prefer neural MT matches over noisy legacy crowdsourced matches.
      final matches = decoded['matches'];
      if (matches is List<dynamic>) {
        for (final raw in matches) {
          if (raw is! Map<String, dynamic>) continue;
          final model = raw['model']?.toString();
          final createdBy = raw['created-by']?.toString();
          final translation = raw['translation']?.toString();
          if ((model == 'neural' || createdBy == 'MT!') &&
              _isValidTranslation(translation)) {
            return _unescapeHtml(translation!);
          }
        }
      }

      final responseData = decoded['responseData'];
      if (responseData is Map<String, dynamic>) {
        final fallbackText = responseData['translatedText']?.toString();
        if (_isValidTranslation(fallbackText)) {
          return _unescapeHtml(fallbackText!);
        }
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  static bool _isValidTranslation(String? value) {
    if (value == null) return false;
    final trimmed = value.trim();
    if (trimmed.isEmpty) return false;
    if (trimmed.toUpperCase().startsWith('MYMEMORY WARNING')) return false;
    return true;
  }

  static String _unescapeHtml(String text) {
    return text
        .replaceAll('&quot;', '"')
        .replaceAll('&#39;', "'")
        .replaceAll('&apos;', "'")
        .replaceAll('&amp;', '&')
        .replaceAll('&lt;', '<')
        .replaceAll('&gt;', '>')
        .trim();
  }
}
