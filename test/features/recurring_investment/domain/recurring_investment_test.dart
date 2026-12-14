import 'package:flutter_test/flutter_test.dart';
import 'package:proportions_calculator/features/recurring_investment/domain/recurring_investment.dart';

RecurringInvestment run({
  double rate = 12,
  int months = 120,
  double stepUp = 0,
  double lumpSum = 0,
  PaymentTiming timing = PaymentTiming.start,
}) => calculateRecurring(
  monthly: 5000,
  annualReturn: rate,
  months: months,
  stepUp: stepUp,
  lumpSum: lumpSum,
  timing: timing,
) as RecurringInvestment;

void expectPlan(
  RecurringInvestment r,
  double value,
  double invested,
  double gains,
) {
  expect(r.futureValue, closeTo(value, 0.005));
  expect(r.invested, closeTo(invested, 0.005));
  // The table's gains are the difference of the two rounded figures.
  expect(r.gains, closeTo(gains, 0.01));
}

void main() {
  test('worked examples', () {
    expectPlan(run(), 1161695.38, 600000, 561695.38);
    expectPlan(run(timing: PaymentTiming.end), 1150193.45, 600000, 550193.45);
    final stepped = run(stepUp: 10);
    expectPlan(stepped, 1687163.13, 956245.48, 730917.65);
    expect(stepped.finalMonthly, closeTo(11789.74, 0.005));
    expectPlan(run(lumpSum: 100000), 1491734.07, 700000, 791734.07);
    final flat = run(stepUp: 10, rate: 0);
    expectPlan(flat, 956245.48, 956245.48, 0);
    expect(flat.finalMonthly, closeTo(11789.74, 0.005));
    expect(stepped.years, hasLength(10));
  });

  test('one month: start earns, end does not', () {
    expect(run(months: 1).futureValue, closeTo(5050, 0.005));
    expect(
      run(months: 1, timing: PaymentTiming.end).futureValue,
      closeTo(5000, 0.005),
    );
  });

  test('the step-up starts in month 13', () {
    expect(run(months: 12, stepUp: 10).finalMonthly, 5000);
    expect(run(months: 13, stepUp: 10).finalMonthly, closeTo(5500, 0.005));
    expect(run(months: 13, stepUp: 10).invested, closeTo(65500, 0.005));
    expect(run(months: 13).years, hasLength(2));
  });

  test('too large', () {
    final r = calculateRecurring(
      monthly: 5000,
      annualReturn: 100,
      months: 1200,
    );
    expect((r as RecurringFailure).error, RecurringError.tooLarge);
  });
}
