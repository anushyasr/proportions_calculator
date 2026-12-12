import 'package:flutter_test/flutter_test.dart';
import 'package:proportions_calculator/core/format/number_format.dart';

void main() {
  group('en_US', () {
    const l = 'en_US';
    test('formatAmount', () {
      expect(formatAmount(0, locale: l), '0.00');
      expect(formatAmount(1234.5, locale: l), '1,234.50');
      expect(formatAmount(2500000, locale: l), '2,500,000.00');
      expect(formatAmount(-1234.567, locale: l), '-1,234.57');
    });
    test('formatSignedPercent', () {
      expect(formatSignedPercent(12.5, locale: l), '+12.50%');
      expect(formatSignedPercent(-3.1, locale: l), '−3.10%');
      expect(formatSignedPercent(0, locale: l), '0.00%');
      expect(formatSignedPercent(-0.001, locale: l), '0.00%');
    });
    test('formatSignedAmount', () {
      expect(formatSignedAmount(250, locale: l), '+250.00');
      expect(formatSignedAmount(-1000, locale: l), '−1,000.00');
    });
    test('formatMultiplier', () {
      expect(formatMultiplier(1.25, locale: l), '1.250×');
      expect(formatMultiplier(0, locale: l), '0.000×');
    });
    test('formatPlain trims trailing zeros', () {
      expect(formatPlain(10, locale: l), '10');
      expect(formatPlain(10.0000, locale: l), '10');
      expect(formatPlain(2.5, locale: l), '2.5');
      expect(formatPlain(3.14159265, locale: l), '3.1416');
      expect(formatPlain(3.14159265, maxDecimals: 2, locale: l), '3.14');
      expect(formatPlain(1234567.5, locale: l), '1,234,567.5');
      expect(formatPlain(0, locale: l), '0');
      expect(formatPlain(-0.00001, locale: l), '0');
    });
  });

  group('en_IN', () {
    const l = 'en_IN';
    test('uses Indian grouping', () {
      expect(formatAmount(2500000, locale: l), '25,00,000.00');
      expect(formatAmount(1234.5, locale: l), '1,234.50');
      expect(formatPlain(12345678.25, locale: l), '1,23,45,678.25');
    });
    test('signs and multipliers', () {
      expect(formatSignedPercent(12.5, locale: l), '+12.50%');
      expect(formatSignedAmount(-250000, locale: l), '−2,50,000.00');
      expect(formatMultiplier(1.25, locale: l), '1.250×');
    });
  });
}
