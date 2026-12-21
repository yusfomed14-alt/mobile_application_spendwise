import 'package:pdf/widgets.dart' as pw;

/// Contextual shapes `[isolated, final]` or `[isolated, final, initial, medial]`.
class _LetterForms {
  const _LetterForms(this.forms);

  final List<int> forms;

  bool get joinsAfter => forms.length == 4;
  bool get joinsBefore => forms.length >= 2;
}

/// Shapes Kurdish Sorani (Central Kurdish) and Arabic text into visual
/// Presentation Forms compatible with `NRT-Regular.ttf` / `NRT-Bold.ttf`
/// (and standard Arabic Presentation Forms-A/B), bypassing `package:pdf`'s
/// unshaped `bidi` / partial Arabic converter.
class ArabicKurdishPdfShaper {
  ArabicKurdishPdfShaper._();

  static const Map<int, _LetterForms> _forms = <int, _LetterForms>{
    0x0621: _LetterForms([0x0621]), // ء
    0x0622: _LetterForms([0x0622, 0xFE82]), // آ
    0x0623: _LetterForms([0x0623, 0xFE84]), // أ
    0x0624: _LetterForms([0x0624, 0xFE86]), // ؤ
    0x0625: _LetterForms([0x0625, 0xFE88]), // إ
    0x0626: _LetterForms([0x0626, 0xFE8A, 0xFE8B, 0xFE8C]), // ئ
    0x0627: _LetterForms([0x0627, 0xFE8E]), // ا
    0x0628: _LetterForms([0x0628, 0xFE90, 0xFE91, 0xFE92]), // ب
    0x0629: _LetterForms([0x0629, 0xFE94]), // ة
    0x062A: _LetterForms([0x062A, 0xFE96, 0xFE97, 0xFE98]), // ت
    0x062B: _LetterForms([0x062B, 0xFE9A, 0xFE9B, 0xFE9C]), // ث
    0x062C: _LetterForms([0x062C, 0xFE9E, 0xFE9F, 0xFEA0]), // ج
    0x062D: _LetterForms([0x062D, 0xFEA2, 0xFEA3, 0xFEA4]), // ح
    0x062E: _LetterForms([0x062E, 0xFEA6, 0xFEA7, 0xFEA8]), // خ
    0x062F: _LetterForms([0x062F, 0xFEAA]), // د
    0x0630: _LetterForms([0x0630, 0xFEAC]), // ذ
    0x0631: _LetterForms([0x0631, 0xFEAE]), // ر
    0x0632: _LetterForms([0x0632, 0xFEB0]), // ز
    0x0633: _LetterForms([0x0633, 0xFEB2, 0xFEB3, 0xFEB4]), // س
    0x0634: _LetterForms([0x0634, 0xFEB6, 0xFEB7, 0xFEB8]), // ش
    0x0635: _LetterForms([0x0635, 0xFEBA, 0xFEBB, 0xFEBC]), // ص
    0x0636: _LetterForms([0x0636, 0xFEBE, 0xFEBF, 0xFEC0]), // ض
    0x0637: _LetterForms([0x0637, 0xFEC2, 0xFEC3, 0xFEC4]), // ط
    0x0638: _LetterForms([0x0638, 0xFEC6, 0xFEC7, 0xFEC8]), // ظ
    0x0639: _LetterForms([0x0639, 0xFECA, 0xFECB, 0xFECC]), // ع
    0x063A: _LetterForms([0x063A, 0xFECE, 0xFECF, 0xFED0]), // غ
    0x0640: _LetterForms([0x0640, 0x0640, 0x0640, 0x0640]), // ـ
    0x0641: _LetterForms([0x0641, 0xFED2, 0xFED3, 0xFED4]), // ف
    0x0642: _LetterForms([0x0642, 0xFED6, 0xFED7, 0xFED8]), // ق
    0x0643: _LetterForms([0x0643, 0xFEDA, 0xFEDB, 0xFEDC]), // ك
    0x0644: _LetterForms([0x0644, 0xFEDE, 0xFEDF, 0xFEE0]), // ل
    0x0645: _LetterForms([0x0645, 0xFEE2, 0xFEE3, 0xFEE4]), // م
    0x0646: _LetterForms([0x0646, 0xFEE6, 0xFEE7, 0xFEE8]), // ن
    0x0647: _LetterForms([0x0647, 0xFEEA, 0x06BE, 0xFBAB]), // ه (NRT)
    0x0649: _LetterForms([0x0649, 0xFEF0, 0xFBFE, 0xFBFF]), // ى
    0x064A: _LetterForms([0x064A, 0xFEF2, 0xFEF3, 0xFEF4]), // ي
    // Kurdish & Persian extended Arabic script letters (verified against NRT).
    0x067E: _LetterForms([0x067E, 0xFB57, 0xFB58, 0xFB59]), // پ
    0x0686: _LetterForms([0x0686, 0xFB7B, 0xFB7C, 0xFB7D]), // چ
    0x0695: _LetterForms([0x0695, 0xE001]), // ڕ
    0x0698: _LetterForms([0x0698, 0xFB8B]), // ژ
    0x06A4: _LetterForms([0x06A4, 0xFB6B, 0xFB6C, 0xFB6D]), // ڤ
    0x06A9: _LetterForms([0x06A9, 0xFB8F, 0xFB90, 0xFB91]), // ک
    0x06AF: _LetterForms([0x06AF, 0xFB93, 0xFB94, 0xFB95]), // گ
    0x06B5: _LetterForms([0x06B5, 0xE007, 0xE008, 0xE009]), // ڵ
    0x06BE: _LetterForms([0x06BE, 0xFBAB, 0x06BE, 0xFBAB]), // ھ
    0x06C6: _LetterForms([0x06C6, 0xFBDA]), // ۆ
    0x06CC: _LetterForms([0x06CC, 0xFBFD, 0xFBFE, 0xFBFF]), // ی
    0x06CE: _LetterForms([0x06CE, 0xE004, 0xE005, 0xE006]), // ێ
    0x06D5: _LetterForms([0x06D5, 0xE000]), // ە
  };

  static const Map<int, Map<int, int>> _ligatures = <int, Map<int, int>>{
    0xFEDF: <int, int>{
      0xFE82: 0xFEF5, // لآ
      0xFE84: 0xFEF7, // لأ
      0xFE88: 0xFEF9, // لإ
      0xFE8E: 0xFEFB, // لا
    },
    0xFEE0: <int, int>{
      0xFE82: 0xFEF6, // ـلآ
      0xFE84: 0xFEF8, // ـلأ
      0xFE88: 0xFEFA, // ـلإ
      0xFE8E: 0xFEFC, // ـلا
    },
    0xE008: <int, int>{0xFE8E: 0xE003}, // ڵا
    0xE009: <int, int>{0xFE8E: 0xE002}, // ـڵا
  };

  static const Map<int, int> _mirrorBrackets = <int, int>{
    0x0028: 0x0029, // ( -> )
    0x0029: 0x0028, // ) -> (
    0x005B: 0x005D, // [ -> ]
    0x005D: 0x005B, // ] -> [
    0x007B: 0x007D, // { -> }
    0x007D: 0x007B, // } -> {
  };

  /// Returns `true` if [text] contains any Arabic/Kurdish letters.
  static bool containsArabicOrKurdish(String text) {
    for (final rune in text.runes) {
      if (_isRtlLetterOrPunct(rune)) {
        return true;
      }
    }
    return false;
  }

  static bool _isRtlLetterOrPunct(int code) {
    if (_forms.containsKey(code)) {
      return true;
    }
    if (code == 0x060C || code == 0x061B || code == 0x061F) {
      return true;
    }
    return (code >= 0x0621 && code <= 0x064A) ||
        (code >= 0x066E && code <= 0x06D5);
  }

  static bool _isDiacriticOrJoiner(int code) {
    return (code >= 0x064B && code <= 0x065F) ||
        code == 0x0670 ||
        code == 0x200D;
  }

  static bool _isLtrRunChar(int code) {
    return (code >= 0x0030 && code <= 0x0039) || // 0-9
        (code >= 0x0041 && code <= 0x005A) || // A-Z
        (code >= 0x0061 && code <= 0x007A) || // a-z
        (code >= 0x0660 && code <= 0x0669) || // Eastern/Arabic digits
        (code >= 0x06F0 && code <= 0x06F9);
  }

  /// Shapes a single RTL [word] into visual left-to-right Presentation Forms
  /// ready for rendering via `pw.Text(..., textDirection: pw.TextDirection.ltr)`.
  static String shapeRtlTokenToVisual(String word) {
    if (word.isEmpty) {
      return word;
    }
    final runes = word.runes.toList();

    // First split the token into RTL runs (which shape & reverse) and embedded
    // LTR runs (numbers/Latin like "50%" or "SpendWise" which stay forward).
    final segments = <_WordSegment>[];
    var index = 0;
    while (index < runes.length) {
      final rune = runes[index];
      if (_isLtrRunChar(rune)) {
        final start = index;
        index++;
        while (index < runes.length) {
          final next = runes[index];
          if (_isLtrRunChar(next)) {
            index++;
          } else if (_isLtrInnerConnector(next) &&
              index + 1 < runes.length &&
              _isLtrRunChar(runes[index + 1])) {
            index++;
          } else if (next == 0x0025 /* % */ &&
              index > start &&
              _isDigit(runes[index - 1])) {
            index++;
          } else {
            break;
          }
        }
        segments.add(_WordSegment(runes.sublist(start, index), isRtl: false));
      } else {
        final start = index;
        index++;
        while (index < runes.length && !_isLtrRunChar(runes[index])) {
          index++;
        }
        segments.add(_WordSegment(runes.sublist(start, index), isRtl: true));
      }
    }

    // Visually place segments in RTL order (reversed segment order).
    final outRunes = <int>[];
    for (final seg in segments.reversed) {
      if (!seg.isRtl) {
        outRunes.addAll(seg.runes);
      } else {
        outRunes.addAll(_shapeAndReverseRtlRun(seg.runes));
      }
    }
    return String.fromCharCodes(outRunes);
  }

  static bool _isDigit(int code) {
    return (code >= 0x0030 && code <= 0x0039) ||
        (code >= 0x0660 && code <= 0x0669) ||
        (code >= 0x06F0 && code <= 0x06F9);
  }

  static bool _isLtrInnerConnector(int code) {
    return code == 0x002D || // -
        code == 0x002E || // .
        code == 0x002C || // ,
        code == 0x002F || // /
        code == 0x003A; // :
  }

  static List<int> _shapeAndReverseRtlRun(List<int> runes) {
    final shaped = <int>[];

    for (var i = 0; i < runes.length; i++) {
      final code = runes[i];
      if (_isDiacriticOrJoiner(code)) {
        // NRT fonts omit Arabic combining diacritics in cmap; keep them
        // transparent for contextual joining without emitting unmapped runes.
        continue;
      }

      final forms = _forms[code];
      if (forms == null) {
        shaped.add(_mirrorBrackets[code] ?? code);
        continue;
      }

      final prev = _findAdjacentNonDiacritic(runes, i, step: -1);
      final next = _findAdjacentNonDiacritic(runes, i, step: 1);

      final prevConnects =
          prev != null &&
          (prev == 0x200D || (_forms[prev]?.joinsAfter ?? false));
      final nextConnects =
          next != null &&
          (next == 0x200D || (_forms[next]?.joinsBefore ?? false));

      int glyph;
      if (forms.joinsAfter && prevConnects && nextConnects) {
        glyph = forms.forms[3]; // medial
      } else if (forms.joinsAfter && nextConnects) {
        glyph = forms.forms[2]; // initial
      } else if (forms.joinsBefore && prevConnects) {
        glyph = forms.forms[1]; // final
      } else {
        glyph = forms.forms[0]; // isolated
      }

      // Check 2-char ligatures (لا, لأ, لإ, لآ, ڵا).
      if (shaped.isNotEmpty) {
        final ligMap = _ligatures[shaped.last];
        final ligGlyph = ligMap?[glyph];
        if (ligGlyph != null) {
          shaped[shaped.length - 1] = ligGlyph;
          continue;
        }
      }

      shaped.add(glyph);
    }

    return shaped.reversed.toList();
  }

  static int? _findAdjacentNonDiacritic(
    List<int> runes,
    int index, {
    required int step,
  }) {
    var cursor = index + step;
    while (cursor >= 0 && cursor < runes.length) {
      final candidate = runes[cursor];
      if (candidate == 0x200D) {
        return candidate;
      }
      if (!_isDiacriticOrJoiner(candidate)) {
        return candidate;
      }
      cursor += step;
    }
    return null;
  }

  /// Builds a PDF widget for [text] that shapes Kurdish/Arabic text cleanly
  /// and supports word wrapping in both LTR and RTL contexts.
  static pw.Widget buildText(
    String text, {
    required bool isRtlDocument,
    required pw.TextStyle style,
    pw.TextStyle? rtlFontStyle,
    pw.WrapAlignment rtlWrapAlignment = pw.WrapAlignment.start,
    pw.TextAlign ltrTextAlign = pw.TextAlign.left,
  }) {
    final trimmed = text.trim();
    if (trimmed.isEmpty) {
      return pw.Text('', style: style, textDirection: pw.TextDirection.ltr);
    }

    final hasRtlText = containsArabicOrKurdish(trimmed);
    if (!hasRtlText && !isRtlDocument) {
      return pw.Text(
        trimmed,
        style: style,
        textAlign: ltrTextAlign,
        textDirection: pw.TextDirection.ltr,
      );
    }

    if (!hasRtlText) {
      // Pure numbers, dates, or English inside an RTL document (e.g. IQD 5,000).
      return pw.Text(
        trimmed,
        style: style,
        textAlign: ltrTextAlign,
        textDirection: pw.TextDirection.ltr,
      );
    }

    final lines = trimmed.split(RegExp(r'\r?\n'));
    if (lines.length == 1) {
      return _buildSingleLine(
        lines.first,
        style: style,
        rtlFontStyle: rtlFontStyle,
        rtlWrapAlignment: rtlWrapAlignment,
      );
    }

    return pw.Column(
      crossAxisAlignment: isRtlDocument
          ? pw.CrossAxisAlignment.end
          : pw.CrossAxisAlignment.start,
      mainAxisSize: pw.MainAxisSize.min,
      children: [
        for (var i = 0; i < lines.length; i++) ...[
          if (i > 0) pw.SizedBox(height: (style.fontSize ?? 10.0) * 0.24),
          _buildSingleLine(
            lines[i].trim(),
            style: style,
            rtlFontStyle: rtlFontStyle,
            rtlWrapAlignment: rtlWrapAlignment,
          ),
        ],
      ],
    );
  }

  static pw.Widget _buildSingleLine(
    String line, {
    required pw.TextStyle style,
    pw.TextStyle? rtlFontStyle,
    pw.WrapAlignment rtlWrapAlignment = pw.WrapAlignment.start,
  }) {
    if (line.isEmpty) {
      return pw.SizedBox.shrink();
    }

    final effectiveRtlStyle = rtlFontStyle ?? style;
    final words = line.split(RegExp(r'\s+'));
    final widgets = <pw.Widget>[];

    var index = 0;
    while (index < words.length) {
      final word = words[index];
      if (!containsArabicOrKurdish(word)) {
        // Keep consecutive LTR words (e.g., "Coffee Shop", "IQD 5,000")
        // grouped in natural left-to-right reading order inside the RTL Wrap.
        final ltrGroup = <String>[word];
        index++;
        while (index < words.length && !containsArabicOrKurdish(words[index])) {
          ltrGroup.add(words[index]);
          index++;
        }
        widgets.add(
          pw.Text(
            ltrGroup.join(' '),
            style: style,
            textDirection: pw.TextDirection.ltr,
          ),
        );
      } else {
        widgets.add(
          pw.Text(
            shapeRtlTokenToVisual(word),
            style: effectiveRtlStyle,
            textDirection: pw.TextDirection.ltr,
          ),
        );
        index++;
      }
    }

    final fontSize = style.fontSize ?? 10.0;
    return pw.Directionality(
      textDirection: pw.TextDirection.rtl,
      child: pw.Wrap(
        direction: pw.Axis.horizontal,
        alignment: rtlWrapAlignment,
        crossAxisAlignment: pw.WrapCrossAlignment.center,
        spacing: fontSize * 0.30,
        runSpacing: fontSize * 0.24,
        children: widgets,
      ),
    );
  }
}

class _WordSegment {
  const _WordSegment(this.runes, {required this.isRtl});

  final List<int> runes;
  final bool isRtl;
}
