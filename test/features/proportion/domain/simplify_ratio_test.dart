import 'package:flutter_test/flutter_test.dart';
import 'package:proportions_calculator/features/proportion/domain/proportion.dart';

void main() {
  group('simplifyRatio', () {
    test('divides by the greatest common divisor', () {
      expect(simplifyRatio(2, 4), (1, 2));
      expect(simplifyRatio(12, 18), (2, 3));
      expect(simplifyRatio(7, 5), (7, 5));
      expect(simplifyRatio(100, 25), (4, 1));
    });
    test('zero on one side', () {
      expect(simplifyRatio(0, 5), (0, 1));
      expect(simplifyRatio(5, 0), (1, 0));
    });
    test(
      '0 : 0 has no lowest terms',
      () => expect(simplifyRatio(0, 0), isNull),
    );
    test('non-integers give null', () {
      expect(simplifyRatio(2.5, 5), isNull);
      expect(simplifyRatio(2, 0.1), isNull);
      expect(simplifyRatio(double.infinity, 1), isNull);
      expect(simplifyRatio(double.nan, 1), isNull);
    });
    test('huge whole numbers beyond 2^53 are not simplified', () {
      expect(simplifyRatio(1e20, 2e20), isNull);
    });
  });

  test('divisorOf: the term the solution divides by', () {
    expect(divisorOf(ProportionTerm.a), ProportionTerm.d);
    expect(divisorOf(ProportionTerm.b), ProportionTerm.c);
    expect(divisorOf(ProportionTerm.c), ProportionTerm.b);
    expect(divisorOf(ProportionTerm.d), ProportionTerm.a);
  });
}
