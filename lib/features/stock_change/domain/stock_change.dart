/// Why a stock change could not be computed.
enum StockChangeError {
  initialMissing,
  initialNotPositive,
  currentMissing,
  currentNegative,
  percentMissing,
  percentBelowMinus100,
  notFinite,
}

/// Outcome of a stock-change calculation: [StockChange] or [StockChangeFailure].
sealed class StockChangeOutcome {
  const StockChangeOutcome();
}

/// A valid result.
final class StockChange extends StockChangeOutcome {
  const StockChange({
    required this.initial,
    required this.current,
    required this.absoluteChange,
    required this.percentChange,
    required this.multiplier,
  });

  final double initial;

  /// The current value (compare mode) or the computed target (target mode).
  final double current;
  final double absoluteChange;
  final double percentChange;
  final double multiplier;
}

/// The inputs cannot be computed; [error] says why.
final class StockChangeFailure extends StockChangeOutcome {
  const StockChangeFailure(this.error);

  final StockChangeError error;
}

/// % change between [initial] and [current].
///
/// [initial] must be > 0; [current] must be provided and >= 0.
StockChangeOutcome compare(double? initial, double? current) {
  final bad = _checkInitial(initial);
  if (bad != null) return StockChangeFailure(bad);
  if (current == null) {
    return const StockChangeFailure(StockChangeError.currentMissing);
  }
  if (!current.isFinite) {
    return const StockChangeFailure(StockChangeError.notFinite);
  }
  if (current < 0) {
    return const StockChangeFailure(StockChangeError.currentNegative);
  }
  return _build(initial!, current);
}

/// Target value after applying [percent] (may be negative, not below -100)
/// to [initial].
StockChangeOutcome fromTargetPercent(double? initial, double? percent) {
  final bad = _checkInitial(initial);
  if (bad != null) return StockChangeFailure(bad);
  if (percent == null) {
    return const StockChangeFailure(StockChangeError.percentMissing);
  }
  if (!percent.isFinite) {
    return const StockChangeFailure(StockChangeError.notFinite);
  }
  if (percent < -100) {
    return const StockChangeFailure(StockChangeError.percentBelowMinus100);
  }
  final target = initial! * (1 + percent / 100);
  if (!target.isFinite) {
    return const StockChangeFailure(StockChangeError.notFinite);
  }
  return StockChange(
    initial: initial,
    current: target,
    absoluteChange: target - initial,
    percentChange: percent,
    multiplier: target / initial,
  );
}

StockChangeError? _checkInitial(double? initial) {
  if (initial == null) return StockChangeError.initialMissing;
  if (!initial.isFinite) return StockChangeError.notFinite;
  if (initial <= 0) return StockChangeError.initialNotPositive;
  return null;
}

StockChangeOutcome _build(double initial, double current) {
  final change = current - initial;
  return StockChange(
    initial: initial,
    current: current,
    absoluteChange: change,
    percentChange: change / initial * 100,
    multiplier: current / initial,
  );
}

/// The % move needed to get from [end] back to [start]: `start / end - 1`.
///
/// After a −20% move this is +25%; after +25% it is −20%. Returns `null`
/// when it cannot be computed (`end` is 0 or an input is not finite).
double? recoveryPercent(double start, double end) {
  if (!start.isFinite || !end.isFinite || end == 0) return null;
  final r = (start / end - 1) * 100;
  return r.isFinite ? r : null;
}
