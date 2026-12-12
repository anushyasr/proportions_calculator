import 'package:flutter_test/flutter_test.dart';
import 'package:proportions_calculator/features/emi/domain/emi.dart';

EmiResult ok(EmiOutcome o) => o as EmiResult;
EmiError err(EmiOutcome o) => (o as EmiFailure).error;

void main() {
  group('reference loan: 1,000,000 @ 8.5% p.a. for 240 months', () {
    // Independent check: Decimal-precision evaluation of
    // P*r*(1+r)^n / ((1+r)^n - 1), r = 0.085/12, gives 8678.2323336553...
    // (also the ~8,678 quoted by public EMI calculators).
    final r = ok(calculate(1000000, 8.5, 240));

    test('emi', () => expect(r.emi, closeTo(8678.23, 0.005)));
    test('totals', () {
      expect(r.totalPayment, closeTo(240 * 8678.2323336553, 0.01));
      expect(r.totalInterest, closeTo(r.totalPayment - 1000000, 1e-6));
      expect(r.totalInterest, closeTo(1082775.76, 0.01));
    });
    test('schedule first month', () {
      final m1 = r.schedule.first;
      expect(m1.month, 1);
      expect(m1.openingBalance, 1000000);
      expect(m1.interestPart, closeTo(1000000 * 0.085 / 12, 1e-6));
      expect(m1.principalPart, closeTo(r.emi - m1.interestPart, 1e-6));
      expect(m1.closingBalance, closeTo(1000000 - m1.principalPart, 1e-6));
    });
    test('schedule is continuous and ends at exactly 0', () {
      expect(r.schedule, hasLength(240));
      expect(r.schedule.last.closingBalance, 0);
      for (var i = 1; i < r.schedule.length; i++) {
        expect(r.schedule[i].openingBalance, r.schedule[i - 1].closingBalance);
        expect(r.schedule[i].closingBalance, greaterThanOrEqualTo(0));
      }
    });
    test('last instalment is adjusted only negligibly', () {
      expect(r.schedule.last.payment, closeTo(r.emi, 1e-4));
    });
    test('principal parts add up to the principal', () {
      final sum = r.schedule.fold(0.0, (a, e) => a + e.principalPart);
      expect(sum, closeTo(1000000, 1e-6));
    });
  });

  group('0% interest', () {
    final r = ok(calculate(1200, 0, 12));
    test('emi = principal / months', () => expect(r.emi, 100));
    test('no interest', () {
      expect(r.totalInterest, 0);
      expect(r.totalPayment, 1200);
    });
    test('balance ends at exactly 0', () {
      expect(r.schedule.last.closingBalance, 0);
      expect(r.schedule.every((e) => e.interestPart == 0), isTrue);
    });
    test('uneven division still ends at 0', () {
      final u = ok(calculate(100, 0, 3));
      expect(u.schedule.last.closingBalance, 0);
      final sum = u.schedule.fold(0.0, (a, e) => a + e.principalPart);
      expect(sum, closeTo(100, 1e-9));
    });
  });

  test('very small rate is stable', () {
    final r = ok(calculate(1000, 1e-9, 10));
    expect(r.emi, closeTo(100, 1e-6));
    expect(r.schedule.last.closingBalance, 0);
  });

  test('single month loan', () {
    final r = ok(calculate(1000, 12, 1));
    expect(r.emi, closeTo(1010, 1e-9));
    expect(r.schedule.single.closingBalance, 0);
  });

  test('maximum tenure of 600 months works', () {
    final r = ok(calculate(5000000, 11.5, 600));
    expect(r.schedule, hasLength(600));
    expect(r.schedule.last.closingBalance, 0);
    expect(r.schedule.every((e) => e.closingBalance >= 0), isTrue);
  });

  group('scheduleByYear', () {
    test('totals equal the monthly totals', () {
      final r = ok(calculate(1000000, 8.5, 240));
      final years = scheduleByYear(r.schedule);
      expect(years, hasLength(20));
      expect(years.first.year, 1);
      expect(years.last.closingBalance, 0);
      expect(
        years.fold(0.0, (a, y) => a + y.principalPaid),
        closeTo(r.schedule.fold(0.0, (a, e) => a + e.principalPart), 1e-6),
      );
      expect(
        years.fold(0.0, (a, y) => a + y.interestPaid),
        closeTo(r.totalInterest, 1e-6),
      );
      expect(years[0].closingBalance, r.schedule[11].closingBalance);
    });
    test('partial last year', () {
      final r = ok(calculate(10000, 10, 18));
      final years = scheduleByYear(r.schedule);
      expect(years, hasLength(2));
      expect(years[1].closingBalance, 0);
      expect(
        years[1].principalPaid,
        closeTo(
          r.schedule.skip(12).fold(0.0, (a, e) => a + e.principalPart),
          1e-9,
        ),
      );
    });
    test('empty schedule', () => expect(scheduleByYear(const []), isEmpty));
  });

  group('rejections', () {
    test('principal', () {
      expect(err(calculate(0, 5, 12)), EmiError.principalNotPositive);
      expect(err(calculate(-1, 5, 12)), EmiError.principalNotPositive);
    });
    test(
      'rate',
      () => expect(err(calculate(100, -0.1, 12)), EmiError.rateNegative),
    );
    test('months', () {
      expect(err(calculate(100, 5, 0)), EmiError.monthsTooFew);
      expect(err(calculate(100, 5, -3)), EmiError.monthsTooFew);
      expect(err(calculate(100, 5, 601)), EmiError.monthsTooMany);
    });
    test('non-finite', () {
      expect(err(calculate(double.nan, 5, 12)), EmiError.notFinite);
      expect(err(calculate(100, double.infinity, 12)), EmiError.notFinite);
    });
  });
}
