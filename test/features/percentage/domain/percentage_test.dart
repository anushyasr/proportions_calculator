import 'package:flutter_test/flutter_test.dart';
import 'package:proportions_calculator/features/percentage/domain/percentage.dart';

PercentageOutcome run(
  PercentageMode mode,
  double x,
  double y, {
  bool subtract = false,
}) => calculatePercentage(mode: mode, x: x, y: y, subtract: subtract);

void main() {
  test('X% of Y, negatives allowed', () {
    expect((run(PercentageMode.of, 15, 200) as Percentage).result, 30);
    expect((run(PercentageMode.of, -15, 200) as Percentage).result, -30);
  });

  test('X as a % of Y', () {
    expect((run(PercentageMode.asPercentOf, 30, 200) as Percentage).result, 15);
    expect(
      (run(PercentageMode.asPercentOf, 30, 0) as PercentageFailure).error,
      PercentageError.zeroWhole,
    );
  });

  test('add and subtract, with the reverse', () {
    final add = run(PercentageMode.change, 18, 200) as Percentage;
    expect(add.result, 236);
    expect(add.difference, 36);
    expect(add.before, closeTo(169.49, 0.005));
    final off =
        run(PercentageMode.change, 25, 200, subtract: true) as Percentage;
    expect(off.result, 150);
    expect(off.difference, 50);
    expect(off.before, closeTo(266.67, 0.005));
  });

  test('taking off 100% has no reverse', () {
    final r =
        run(PercentageMode.change, 100, 200, subtract: true) as Percentage;
    expect(r.result, 0);
    expect(r.before, isNull);
  });

  test('more than 100% cannot be taken off, but can be added', () {
    expect(
      (run(
        PercentageMode.change,
        150,
        200,
        subtract: true,
      ) as PercentageFailure).error,
      PercentageError.overHundred,
    );
    expect((run(PercentageMode.change, 150, 200) as Percentage).result, 500);
  });

  test('negatives are not allowed when adding or subtracting', () {
    expect(
      (run(PercentageMode.change, -1, 200) as PercentageFailure).error,
      PercentageError.negative,
    );
  });
}
