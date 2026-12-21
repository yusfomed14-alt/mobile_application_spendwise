import 'package:flutter_test/flutter_test.dart';
import 'package:spendwise/core/utils/money_formatter.dart';

void main() {
  test('MoneyFormatter defaults to Iraqi Dinar with zero decimal places', () {
    expect(MoneyFormatter.format(25000), 'IQD 25,000');
    expect(MoneyFormatter.format(0), 'IQD 0');
    expect(MoneyFormatter.formatInputAmount(25000), '25000');
  });

  test('MoneyFormatter supports non-IQD currencies with two decimals', () {
    expect(MoneyFormatter.format(12.5, currencySymbol: '€'), '€12.50');
    expect(
      MoneyFormatter.formatInputAmount(12.5, currencySymbol: '€'),
      '12.50',
    );
  });
}
