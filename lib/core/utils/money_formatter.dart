import 'package:intl/intl.dart';

/// Currency formatting utilities using intl.
class MoneyFormatter {
  MoneyFormatter._();

  /// Formats [amount] with the given [currencySymbol] and two decimal places.
  static String format(
    double amount, {
    String currencySymbol = r'$',
    int decimalDigits = 2,
  }) {
    final formatter = NumberFormat.currency(
      symbol: currencySymbol,
      decimalDigits: decimalDigits,
    );
    return formatter.format(amount);
  }

  /// Formats [value] as a signed percentage string such as `+18.3%` or `-5.0%`.
  static String formatSignedPercent(double value) {
    final prefix = value > 0 ? '+' : '';
    return '$prefix${value.toStringAsFixed(1)}%';
  }
}
