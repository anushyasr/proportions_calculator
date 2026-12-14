import 'dart:math' as math;

import '../../../core/tools/result_limit.dart';

/// How often interest is added.
enum Compounding {
  yearly(1),
  halfYearly(2),
  quarterly(4),
  monthly(12),
  daily(365);

  const Compounding(this.perYear);
  final int perYear;
}

enum CompoundError {
  amountMissing,
  amountNotPositive,
  rateMissing,
  rateOutOfRange,
  periodMissing,
  periodOutOfRange,
  tooLarge,
}

sealed class CompoundOutcome {
  const CompoundOutcome();
}

final class CompoundFailure extends CompoundOutcome {
  const CompoundFailure(this.error);
  final CompoundError error;
}

final class CompoundInterest extends CompoundOutcome {
  const CompoundInterest({
    required this.amount,
    required this.futureValue,
    required this.effectiveRate,
    required this.yearValues,
  });

  final double amount;
  final double futureValue;

  /// Effective annual rate, in percent.
  final double effectiveRate;

  /// The value at the end of each year; the last one is [futureValue].
  final List<double> yearValues;

  double get interest => futureValue - amount;
}

/// FV = P × (1 + r/n)^(n × t).
CompoundOutcome calculateCompound({
  required double? amount,
  required double? rate,
  required int? months,
  required Compounding compounding,
}) {
  CompoundOutcome fail(CompoundError e) => CompoundFailure(e);
  if (amount == null) return fail(CompoundError.amountMissing);
  if (amount <= 0) return fail(CompoundError.amountNotPositive);
  if (rate == null) return fail(CompoundError.rateMissing);
  if (rate < 0 || rate > 100) return fail(CompoundError.rateOutOfRange);
  if (months == null) return fail(CompoundError.periodMissing);
  if (months < 1 || months > 1200) return fail(CompoundError.periodOutOfRange);

  final n = compounding.perYear;
  final base = 1 + rate / 100 / n;
  double valueAt(int m) => amount * math.pow(base, n * m / 12);
  final total = valueAt(months);
  final effective = (math.pow(base, n) - 1) * 100.0;
  if (isTooLarge(total) || isTooLarge(effective)) {
    return fail(CompoundError.tooLarge);
  }
  return CompoundInterest(
    amount: amount,
    futureValue: total,
    effectiveRate: effective,
    yearValues: [
      for (var y = 1; y <= (months + 11) ~/ 12; y++)
        valueAt(math.min(y * 12, months)),
    ],
  );
}
