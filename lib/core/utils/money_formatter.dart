import 'package:intl/intl.dart';

import '../constants/app_constants.dart';

/// Currency formatting utilities using intl.
class MoneyFormatter {
  MoneyFormatter._();

  /// Returns the default decimal precision for [currencySymbol].
  static int defaultDecimalDigits(String currencySymbol) {
    final trimmed = currencySymbol.trim();
    return (trimmed == 'IQD' || trimmed == '¥') ? 0 : 2;
  }

  /// Formats [amount] with the given [currencySymbol].
  static String format(
    double amount, {
    String currencySymbol = AppConstants.defaultCurrencySymbol,
    int? decimalDigits,
  }) {
    final formatter = NumberFormat.currency(
      symbol: currencySymbol,
      decimalDigits: decimalDigits ?? defaultDecimalDigits(currencySymbol),
    );
    return formatter.format(amount);
  }

  /// Formats [amount] for prefilling numeric input fields.
  static String formatInputAmount(
    double amount, {
    String currencySymbol = AppConstants.defaultCurrencySymbol,
  }) {
    if (defaultDecimalDigits(currencySymbol) == 0 &&
        amount == amount.truncateToDouble()) {
      return amount.toStringAsFixed(0);
    }
    return amount.toStringAsFixed(2);
  }

  /// Formats [value] as a signed percentage string such as `+18.3%` or `-5.0%`.
  static String formatSignedPercent(double value) {
    final prefix = value > 0 ? '+' : '';
    return '$prefix${value.toStringAsFixed(1)}%';
  }
}
