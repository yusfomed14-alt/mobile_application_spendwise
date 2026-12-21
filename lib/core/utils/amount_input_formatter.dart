import 'package:flutter/services.dart';

/// Restricts text input to valid numeric amounts only.
///
/// When [allowDecimal] is `false` (e.g. Iraqi Dinar), only ASCII digits `0-9`
/// are accepted. When [allowDecimal] is `true`, digits and at most one decimal
/// separator (`.` or `,`, normalized to `.`) with up to [maxDecimalPlaces]
/// fractional digits are accepted.
class AmountInputFormatter extends TextInputFormatter {
  const AmountInputFormatter({
    this.allowDecimal = false,
    this.maxDecimalPlaces = 2,
  });

  final bool allowDecimal;
  final int maxDecimalPlaces;

  static final RegExp _intPattern = RegExp(r'^\d*$');

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final normalized = newValue.text.replaceAll(',', '.');
    final pattern = allowDecimal
        ? RegExp('^\\d*\\.?\\d{0,$maxDecimalPlaces}\$')
        : _intPattern;

    if (!pattern.hasMatch(normalized)) {
      return oldValue;
    }

    if (normalized == newValue.text) {
      return newValue;
    }

    return newValue.copyWith(
      text: normalized,
      selection: TextSelection.collapsed(offset: normalized.length),
    );
  }
}
