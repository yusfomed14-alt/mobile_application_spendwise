import 'package:flutter_test/flutter_test.dart';
import 'package:spendwise/core/utils/amount_input_formatter.dart';

void main() {
  test('AmountInputFormatter rejects non-numeric text in integer mode', () {
    const formatter = AmountInputFormatter(allowDecimal: false);

    final valid = formatter.formatEditUpdate(
      const TextEditingValue(text: '25'),
      const TextEditingValue(text: '2500'),
    );
    expect(valid.text, '2500');

    final letters = formatter.formatEditUpdate(
      const TextEditingValue(text: '2500'),
      const TextEditingValue(text: '2500abc'),
    );
    expect(letters.text, '2500');

    final decimalRejected = formatter.formatEditUpdate(
      const TextEditingValue(text: '25'),
      const TextEditingValue(text: '25.5'),
    );
    expect(decimalRejected.text, '25');
  });

  test('AmountInputFormatter allows single decimal with max 2 places', () {
    const formatter = AmountInputFormatter(allowDecimal: true);

    final commaNormalized = formatter.formatEditUpdate(
      const TextEditingValue(text: '12'),
      const TextEditingValue(text: '12,50'),
    );
    expect(commaNormalized.text, '12.50');

    final secondDotRejected = formatter.formatEditUpdate(
      const TextEditingValue(text: '12.5'),
      const TextEditingValue(text: '12.5.1'),
    );
    expect(secondDotRejected.text, '12.5');

    final thirdDecimalRejected = formatter.formatEditUpdate(
      const TextEditingValue(text: '12.50'),
      const TextEditingValue(text: '12.505'),
    );
    expect(thirdDecimalRejected.text, '12.50');
  });
}
