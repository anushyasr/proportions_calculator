import 'package:flutter_test/flutter_test.dart';
import 'package:proportions_calculator/features/proportion/domain/proportion.dart';

ProportionSolved ok(ProportionOutcome o) => o as ProportionSolved;
ProportionError err(ProportionOutcome o) => (o as ProportionFailure).error;

void main() {
  // 2 : 4 = 3 : 6
  test('solves A', () {
    final r = ok(solve(null, 4, 3, 6));
    expect(r.missing, ProportionTerm.a);
    expect(r.value, 2);
  });
  test('solves B', () {
    final r = ok(solve(2, null, 3, 6));
    expect(r.missing, ProportionTerm.b);
    expect(r.value, 4);
  });
  test('solves C', () {
    final r = ok(solve(2, 4, null, 6));
    expect(r.missing, ProportionTerm.c);
    expect(r.value, 3);
  });
  test('solves D', () {
    final r = ok(solve(2, 4, 3, null));
    expect(r.missing, ProportionTerm.d);
    expect(r.value, 6);
  });
  test('non-integer result', () {
    expect(ok(solve(1, 3, 1, null)).value, 3);
    expect(ok(solve(3, 7, 5, null)).value, closeTo(35 / 3, 1e-12));
  });

  group('zero is a valid input', () {
    test('zero in the numerator gives 0', () {
      final r = ok(solve(0, 5, null, 3)); // 0:5 = C:3 -> C = 0
      expect(r.value, 0);
      expect(r.value.isNegative, isFalse);
      expect(ok(solve(null, 0, 4, 9)).value, 0); // A:0 = 4:9 -> A = 0
    });
    test('zero given as a known value', () {
      expect(ok(solve(5, 0, 7, null)).value, 0); // 5:0 = 7:D -> D = 0*7/5
    });
  });

  group('division by zero', () {
    test('divisor is zero', () {
      expect(err(solve(null, 4, 3, 0)), ProportionError.cannotSolve);
      expect(err(solve(2, null, 0, 6)), ProportionError.cannotSolve);
      expect(err(solve(2, 0, null, 6)), ProportionError.cannotSolve);
      expect(err(solve(0, 4, 3, null)), ProportionError.cannotSolve);
    });
    test('never returns Infinity or NaN', () {
      expect(solve(null, 1, 1, 0), isA<ProportionFailure>());
      expect(solve(0, 0, 0, null), isA<ProportionFailure>());
      expect(
        err(solve(null, double.maxFinite, double.maxFinite, 1)),
        ProportionError.cannotSolve,
      );
    });
  });

  test('too few values', () {
    expect(err(solve(null, null, null, null)), ProportionError.tooFewValues);
    expect(err(solve(1, null, null, null)), ProportionError.tooFewValues);
    expect(err(solve(1, 2, null, null)), ProportionError.tooFewValues);
  });
  test('all four filled', () {
    expect(err(solve(1, 2, 3, 4)), ProportionError.allFilled);
    expect(err(solve(0, 0, 0, 0)), ProportionError.allFilled);
  });
}
