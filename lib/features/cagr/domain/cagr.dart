import 'dart:math' as math;

import '../../../core/tools/result_limit.dart';

/// Why a growth rate could not be computed.
enum CagrError {
  startMissing,
  startNotPositive,
  endMissing,
  endNegative,
  periodMissing,
  periodOutOfRange,
  tooLarge,
}

sealed class CagrOutcome {
  const CagrOutcome();
}

final class CagrFailure extends CagrOutcome {
  const CagrFailure(this.error);
  final CagrError error;
}

final class Cagr extends CagrOutcome {
  const Cagr({
    required this.start,
    required this.end,
    required this.rate,
    required this.totalGrowth,
    required this.change,
    required this.multiple,
  });

  final double start;
  final double end;

  /// Per year, in percent.
  final double rate;

  /// (end − start) ÷ start, in percent.
  final double totalGrowth;
  final double change;
  final double multiple;
}

/// The yearly rate that turns [start] into [end] in [months].
CagrOutcome calculateCagr({
  required double? start,
  required double? end,
  required int? months,
}) {
  CagrOutcome fail(CagrError e) => CagrFailure(e);
  if (start == null) return fail(CagrError.startMissing);
  if (start <= 0) return fail(CagrError.startNotPositive);
  if (end == null) return fail(CagrError.endMissing);
  if (end < 0) return fail(CagrError.endNegative);
  if (months == null) return fail(CagrError.periodMissing);
  if (months < 1 || months > 1200) return fail(CagrError.periodOutOfRange);

  final multiple = end / start;
  final rate = (math.pow(multiple, 12 / months) - 1) * 100.0;
  final growth = (end - start) / start * 100;
  final change = end - start;
  if ([rate, growth, change, multiple].any(isTooLarge)) {
    return fail(CagrError.tooLarge);
  }
  return Cagr(
    start: start,
    end: end,
    rate: rate,
    totalGrowth: growth,
    change: change,
    multiple: multiple,
  );
}
