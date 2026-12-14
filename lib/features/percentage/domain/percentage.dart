import '../../../core/tools/result_limit.dart';

enum PercentageMode {
  /// X% of Y.
  of,

  /// X as a % of Y.
  asPercentOf,

  /// Y plus or minus X%.
  change,
}

enum PercentageError {
  xMissing,
  yMissing,
  zeroWhole,
  negative,
  overHundred,
  tooLarge,
}

sealed class PercentageOutcome {
  const PercentageOutcome();
}

final class PercentageFailure extends PercentageOutcome {
  const PercentageFailure(this.error);
  final PercentageError error;
}

final class Percentage extends PercentageOutcome {
  const Percentage(this.result, {this.difference, this.before});

  /// A number, or a percentage in [PercentageMode.asPercentOf].
  final double result;

  /// [PercentageMode.change] only: what was added or taken off.
  final double? difference;

  /// [PercentageMode.change] only: the value that becomes Y after the
  /// change; `null` when there is none.
  final double? before;
}

PercentageOutcome calculatePercentage({
  required PercentageMode mode,
  required double? x,
  required double? y,
  bool subtract = false,
}) {
  PercentageOutcome fail(PercentageError e) => PercentageFailure(e);
  if (x == null) return fail(PercentageError.xMissing);
  if (y == null) return fail(PercentageError.yMissing);
  final Percentage r;
  switch (mode) {
    case PercentageMode.of:
      r = Percentage(y * x / 100);
    case PercentageMode.asPercentOf:
      if (y == 0) return fail(PercentageError.zeroWhole);
      r = Percentage(x / y * 100);
    case PercentageMode.change:
      if (x < 0 || y < 0) return fail(PercentageError.negative);
      if (subtract && x > 100) return fail(PercentageError.overHundred);
      final difference = y * x / 100;
      final factor = 1 + (subtract ? -x : x) / 100;
      r = Percentage(
        subtract ? y - difference : y + difference,
        difference: difference,
        before: factor > 0 ? y / factor : null,
      );
  }
  if ([r.result, r.difference ?? 0, r.before ?? 0].any(isTooLarge)) {
    return fail(PercentageError.tooLarge);
  }
  return r;
}
