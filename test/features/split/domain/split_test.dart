import 'package:flutter_test/flutter_test.dart';
import 'package:proportions_calculator/features/split/domain/split.dart';

SplitResult ok(SplitOutcome o) => o as SplitResult;
SplitError err(SplitOutcome o) => (o as SplitFailure).error;
int sumCents(SplitResult r) => r.shares.fold(0, (a, s) => a + s.amountCents);

void main() {
  group('byPercent', () {
    test('100 by [33.33, 33.33, 33.34] adds up to exactly 100.00', () {
      final r = ok(byPercent(100, [33.33, 33.33, 33.34]));
      expect(r.isBalanced, isTrue);
      expect(r.totalCents, 10000);
      expect(sumCents(r), 10000);
      expect([for (final s in r.shares) s.amountCents], [3333, 3333, 3334]);
    });
    test('simple 50/30/20', () {
      final r = ok(byPercent(1000, [50, 30, 20]));
      expect([for (final s in r.shares) s.amount], [500.0, 300.0, 200.0]);
      expect(r.percentSum, 100);
      expect(r.remainingPercent, 0);
    });
    test('rounded amounts add up for awkward totals', () {
      final r = ok(byPercent(0.05, [33.33, 33.33, 33.34]));
      expect(sumCents(r), 5);
      final r2 = ok(byPercent(1234.57, [10, 20, 30, 40]));
      expect(sumCents(r2), 123457);
    });
    test('unbalanced: reports remaining, amounts not forced to total', () {
      final r = ok(byPercent(100, [50, 30]));
      expect(r.isBalanced, isFalse);
      expect(r.percentSum, 80);
      expect(r.remainingPercent, 20);
      expect([for (final s in r.shares) s.amountCents], [5000, 3000]);
    });
    test('over 100%', () {
      final r = ok(byPercent(100, [70, 50]));
      expect(r.remainingPercent, -20);
      expect(r.isBalanced, isFalse);
    });
    test('balanced within 0.01', () {
      expect(ok(byPercent(100, [50, 49.995])).isBalanced, isTrue);
      expect(ok(byPercent(100, [50, 49.98])).isBalanced, isFalse);
    });
    test('zero share is fine', () {
      final r = ok(byPercent(100, [100, 0]));
      expect([for (final s in r.shares) s.amountCents], [10000, 0]);
    });
    test('large totals', () {
      final r = ok(byPercent(1e12, [33.33, 33.33, 33.34]));
      expect(sumCents(r), 100000000000000);
    });
  });

  group('byRatio', () {
    test('100 by [1, 1, 1] adds up to exactly 100.00', () {
      final r = ok(byRatio(100, [1, 1, 1]));
      expect(sumCents(r), 10000);
      expect([for (final s in r.shares) s.amountCents]..sort(), [
        3333,
        3333,
        3334,
      ]);
      expect(r.shares.first.percentOfTotal, closeTo(33.3333, 1e-3));
    });
    test('2:3:5', () {
      final r = ok(byRatio(1000, [2, 3, 5]));
      expect([for (final s in r.shares) s.amount], [200.0, 300.0, 500.0]);
      expect([for (final s in r.shares) s.percentOfTotal], [20, 30, 50]);
      expect(r.isBalanced, isTrue);
    });
    test('a zero part gets nothing', () {
      final r = ok(byRatio(10, [0, 1, 1]));
      expect([for (final s in r.shares) s.amountCents], [0, 500, 500]);
    });
    test('many shares still add up', () {
      final r = ok(byRatio(100, List.filled(7, 1)));
      expect(sumCents(r), 10000);
    });
  });

  group('rejections', () {
    for (final f in [byPercent, byRatio]) {
      test('invalid input', () {
        expect(err(f(0, [1, 1])), SplitError.totalNotPositive);
        expect(err(f(-5, [1, 1])), SplitError.totalNotPositive);
        expect(err(f(10, [1])), SplitError.tooFewShares);
        expect(err(f(10, [])), SplitError.tooFewShares);
        expect(err(f(10, [1, -1])), SplitError.negativeShare);
        expect(err(f(10, [0, 0])), SplitError.allZero);
        expect(err(f(double.nan, [1, 1])), SplitError.notFinite);
        expect(err(f(10, [1, double.infinity])), SplitError.notFinite);
      });
    }
  });

  int cents(List<double> p) => p.fold(0, (a, b) => a + (b * 100).round());

  group('equalPercents', () {
    test('3 → 33.34 / 33.33 / 33.33', () {
      expect(equalPercents(3), [33.34, 33.33, 33.33]);
    });
    test('always adds up to exactly 100.00', () {
      for (var n = 1; n <= 20; n++) {
        final p = equalPercents(n);
        expect(p, hasLength(n));
        expect(cents(p), 10000, reason: 'n=$n');
      }
    });
    test('4 → 25 each; none for n < 1', () {
      expect(equalPercents(4), [25, 25, 25, 25]);
      expect(equalPercents(0), isEmpty);
    });
  });

  group('ratioToPercents', () {
    test('1:1:1 → 33.34 / 33.33 / 33.33', () {
      expect(ratioToPercents([1, 1, 1]), [33.34, 33.33, 33.33]);
    });
    test('2:3:5 → 20 / 30 / 50', () {
      expect(ratioToPercents([2, 3, 5]), [20, 30, 50]);
    });
    test('adds up to 100.00 for awkward parts', () {
      expect(cents(ratioToPercents([1, 2, 4, 7, 11])!), 10000);
    });
    test('rejects all-zero, negative, empty and non-finite', () {
      expect(ratioToPercents([0, 0]), isNull);
      expect(ratioToPercents([1, -1]), isNull);
      expect(ratioToPercents([]), isNull);
      expect(ratioToPercents([1, double.nan]), isNull);
    });
  });
}
