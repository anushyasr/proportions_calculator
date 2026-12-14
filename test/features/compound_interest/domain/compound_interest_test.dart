import 'package:flutter_test/flutter_test.dart';
import 'package:proportions_calculator/features/compound_interest/domain/compound_interest.dart';

CompoundOutcome run(double rate, int months, Compounding c) =>
    calculateCompound(
      amount: 10000,
      rate: rate,
      months: months,
      compounding: c,
    );

void main() {
  test('worked examples', () {
    for (final (months, c, fv, effective) in [
      (120, Compounding.monthly, 22196.40, 8.30),
      (120, Compounding.yearly, 21589.25, 8.00),
      (120, Compounding.daily, 22253.46, 8.33),
      (30, Compounding.quarterly, 12189.94, 8.24),
    ]) {
      final r = run(8, months, c) as CompoundInterest;
      expect(r.futureValue, closeTo(fv, 0.005), reason: c.name);
      expect(r.interest, closeTo(fv - 10000, 0.005), reason: c.name);
      expect(r.effectiveRate, closeTo(effective, 0.005), reason: c.name);
      expect(r.yearValues, hasLength((months + 11) ~/ 12));
      expect(r.yearValues.last, r.futureValue);
    }
  });

  test('a rate of 0 is a result', () {
    final r = run(0, 120, Compounding.monthly) as CompoundInterest;
    expect(r.futureValue, 10000);
    expect(r.interest, 0);
  });

  test('100 years at 100% is too large', () {
    final r = run(100, 1200, Compounding.yearly) as CompoundFailure;
    expect(r.error, CompoundError.tooLarge);
  });
}
