import 'package:flutter_test/flutter_test.dart';
import 'package:proportions_calculator/features/stock_change/domain/stock_change.dart';

StockChange ok(StockChangeOutcome o) => o as StockChange;
StockChangeError err(StockChangeOutcome o) => (o as StockChangeFailure).error;

void main() {
  group('compare', () {
    test('increase', () {
      final r = ok(compare(100, 125));
      expect(r.absoluteChange, 25);
      expect(r.percentChange, closeTo(25, 1e-9));
      expect(r.multiplier, closeTo(1.25, 1e-9));
    });
    test('decrease', () {
      final r = ok(compare(200, 150));
      expect(r.absoluteChange, -50);
      expect(r.percentChange, closeTo(-25, 1e-9));
      expect(r.multiplier, closeTo(0.75, 1e-9));
    });
    test('current of 0 is valid (-100%)', () {
      final r = ok(compare(50, 0));
      expect(r.percentChange, closeTo(-100, 1e-9));
      expect(r.multiplier, 0);
    });
    test('no change', () {
      expect(ok(compare(10, 10)).percentChange, 0);
    });
    test('missing current is not treated as 0', () {
      expect(err(compare(100, null)), StockChangeError.currentMissing);
    });
    test('invalid initial', () {
      expect(err(compare(null, 5)), StockChangeError.initialMissing);
      expect(err(compare(0, 5)), StockChangeError.initialNotPositive);
      expect(err(compare(-1, 5)), StockChangeError.initialNotPositive);
    });
    test('negative / non-finite current', () {
      expect(err(compare(10, -1)), StockChangeError.currentNegative);
      expect(err(compare(10, double.infinity)), StockChangeError.notFinite);
      expect(err(compare(double.nan, 1)), StockChangeError.notFinite);
    });
    test('large values', () {
      final r = ok(compare(1e12, 2e12));
      expect(r.percentChange, closeTo(100, 1e-9));
    });
  });

  group('fromTargetPercent', () {
    test('positive', () {
      final r = ok(fromTargetPercent(200, 25));
      expect(r.current, closeTo(250, 1e-9));
      expect(r.absoluteChange, closeTo(50, 1e-9));
      expect(r.percentChange, 25);
      expect(r.multiplier, closeTo(1.25, 1e-9));
    });
    test('negative', () {
      final r = ok(fromTargetPercent(200, -10));
      expect(r.current, closeTo(180, 1e-9));
      expect(r.multiplier, closeTo(0.9, 1e-9));
    });
    test('-100% boundary is valid, below is not', () {
      final r = ok(fromTargetPercent(200, -100));
      expect(r.current, 0);
      expect(r.multiplier, 0);
      expect(
        err(fromTargetPercent(200, -100.01)),
        StockChangeError.percentBelowMinus100,
      );
    });
    test('0%', () {
      expect(ok(fromTargetPercent(80, 0)).current, 80);
    });
    test('missing / invalid input', () {
      expect(
        err(fromTargetPercent(100, null)),
        StockChangeError.percentMissing,
      );
      expect(err(fromTargetPercent(null, 10)), StockChangeError.initialMissing);
      expect(
        err(fromTargetPercent(0, 10)),
        StockChangeError.initialNotPositive,
      );
    });
  });

  group('recoveryPercent', () {
    test('−20% needs +25% to get back', () {
      expect(recoveryPercent(100, 80), closeTo(25, 1e-9));
    });
    test('+25% needs −20% to get back', () {
      expect(recoveryPercent(100, 125), closeTo(-20, 1e-9));
    });
    test('end 0 is not computable', () {
      expect(recoveryPercent(100, 0), isNull);
    });
    test('no change needs 0', () {
      expect(recoveryPercent(100, 100), 0);
    });
    test('non-finite input is not computable', () {
      expect(recoveryPercent(double.infinity, 5), isNull);
    });
  });
}
