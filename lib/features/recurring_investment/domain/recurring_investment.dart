import '../../../core/tools/growth_point.dart';
import '../../../core/tools/result_limit.dart';

/// When in the month each amount is paid.
enum PaymentTiming { start, end }

enum RecurringError {
  monthlyMissing,
  monthlyNotPositive,
  rateMissing,
  rateOutOfRange,
  periodMissing,
  periodOutOfRange,
  stepUpOutOfRange,
  lumpSumNegative,
  tooLarge,
}

sealed class RecurringOutcome {
  const RecurringOutcome();
}

final class RecurringFailure extends RecurringOutcome {
  const RecurringFailure(this.error);
  final RecurringError error;
}

final class RecurringInvestment extends RecurringOutcome {
  const RecurringInvestment({
    required this.futureValue,
    required this.invested,
    required this.finalMonthly,
    required this.years,
  });

  final double futureValue;
  final double invested;

  /// The amount paid in the last month.
  final double finalMonthly;

  /// The state at the end of each year (the last one may be partial).
  final List<GrowthPoint> years;

  double get gains => futureValue - invested;
}

/// Simulates the plan month by month, compounding at annual ÷ 12. [stepUp]
/// and [annualReturn] are percentages; the stepped-up amount is not rounded.
RecurringOutcome calculateRecurring({
  required double? monthly,
  required double? annualReturn,
  required int? months,
  double stepUp = 0,
  double lumpSum = 0,
  PaymentTiming timing = PaymentTiming.start,
}) {
  RecurringOutcome fail(RecurringError e) => RecurringFailure(e);
  if (monthly == null) return fail(RecurringError.monthlyMissing);
  if (monthly <= 0) return fail(RecurringError.monthlyNotPositive);
  if (annualReturn == null) return fail(RecurringError.rateMissing);
  if (annualReturn < 0 || annualReturn > 100) {
    return fail(RecurringError.rateOutOfRange);
  }
  if (months == null) return fail(RecurringError.periodMissing);
  if (months < 1 || months > 1200) {
    return fail(RecurringError.periodOutOfRange);
  }
  if (stepUp < 0 || stepUp > 100) return fail(RecurringError.stepUpOutOfRange);
  if (lumpSum < 0) return fail(RecurringError.lumpSumNegative);

  final i = annualReturn / 100 / 12;
  var balance = lumpSum;
  var amount = monthly;
  var invested = lumpSum;
  final years = <GrowthPoint>[];
  for (var k = 0; k < months; k++) {
    if (k > 0 && k % 12 == 0) amount *= 1 + stepUp / 100;
    balance = timing == PaymentTiming.start
        ? (balance + amount) * (1 + i)
        : balance * (1 + i) + amount;
    invested += amount;
    if (isTooLarge(balance) || isTooLarge(invested)) {
      return fail(RecurringError.tooLarge);
    }
    if (k % 12 == 11 || k == months - 1) {
      years.add((invested: invested, value: balance));
    }
  }
  return RecurringInvestment(
    futureValue: balance,
    invested: invested,
    finalMonthly: amount,
    years: years,
  );
}
