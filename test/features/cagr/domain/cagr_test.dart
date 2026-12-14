import 'package:flutter_test/flutter_test.dart';
import 'package:proportions_calculator/features/cagr/domain/cagr.dart';

Cagr ok(double s, double e, int months) =>
    calculateCagr(start: s, end: e, months: months) as Cagr;

void main() {
  test('worked examples', () {
    for (final (end, months, rate, growth, change, multiple) in [
      (25000.0, 60, 20.11, 150.0, 15000.0, 2.5),
      (8000.0, 36, -7.17, -20.0, -2000.0, 0.8),
      (12000.0, 18, 12.92, 20.0, 2000.0, 1.2),
    ]) {
      final r = ok(10000, end, months);
      expect(r.rate, closeTo(rate, 0.005));
      expect(r.totalGrowth, closeTo(growth, 0.005));
      expect(r.change, closeTo(change, 0.005));
      expect(r.multiple, closeTo(multiple, 0.005));
    }
  });

  test('an end of 0 is −100%', () => expect(ok(100, 0, 60).rate, -100));

  test('one month', () => expect(ok(100, 101, 1).rate, closeTo(12.68, 0.005)));

  test('errors', () {
    CagrError error(double? s, double? e, int? m) =>
        (calculateCagr(start: s, end: e, months: m) as CagrFailure).error;
    expect(error(0, 1, 12), CagrError.startNotPositive);
    expect(error(1, -1, 12), CagrError.endNegative);
    expect(error(1, 1, 0), CagrError.periodOutOfRange);
    expect(error(1, 1, 1201), CagrError.periodOutOfRange);
    expect(error(1, 1000, 1), CagrError.tooLarge);
  });
}
