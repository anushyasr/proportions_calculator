import 'dart:math' as math;

/// Which way the position goes, from where the stop is.
enum PositionDirection { long, short }

/// Why a position size could not be computed.
enum PositionSizeError {
  accountMissing,
  accountNotPositive,
  riskMissing,
  riskNotPositive,
  riskPercentOver100,
  entryMissing,
  entryNotPositive,
  stopMissing,
  stopNotPositive,
  stopEqualsEntry,
  notFinite,
}

/// A problem with the optional target.
enum TargetIssue {
  /// The target is on the wrong side of the entry (or equal to it).
  wrongSide,
}

sealed class PositionSizeOutcome {
  const PositionSizeOutcome();
}

final class PositionSizeFailure extends PositionSizeOutcome {
  const PositionSizeFailure(this.error);
  final PositionSizeError error;
}

final class PositionSize extends PositionSizeOutcome {
  const PositionSize({
    required this.direction,
    required this.riskAmount,
    required this.riskPerUnit,
    required this.units,
    required this.positionValue,
    required this.percentOfAccount,
    required this.actualRisk,
    this.rewardPerUnit,
    this.riskReward,
    this.potentialProfit,
    this.targetIssue,
  });

  final PositionDirection direction;

  /// What you are willing to lose.
  final double riskAmount;

  /// |entry − stop|.
  final double riskPerUnit;

  /// Rounded **down**, so the risk is never exceeded.
  final double units;
  final double positionValue;
  final double percentOfAccount;

  /// units × riskPerUnit.
  final double actualRisk;

  /// With a valid target: |target − entry|, its ratio to the risk per unit
  /// and the profit at [units].
  final double? rewardPerUnit;
  final double? riskReward;
  final double? potentialProfit;
  final TargetIssue? targetIssue;

  bool get isZero => units <= 0;
  bool get needsLeverage => percentOfAccount > 100;
}

/// Units to buy so that hitting the stop loses about [riskValue].
///
/// [riskIsPercent]: [riskValue] is a % of [account]; otherwise an amount.
/// With [fractional] units are floored to 4 decimals, otherwise to whole
/// units.
PositionSizeOutcome calculatePositionSize({
  required double? account,
  required double? riskValue,
  required bool riskIsPercent,
  required double? entry,
  required double? stop,
  double? target,
  bool fractional = false,
}) {
  PositionSizeOutcome fail(PositionSizeError e) => PositionSizeFailure(e);
  if (account == null) return fail(PositionSizeError.accountMissing);
  if (riskValue == null) return fail(PositionSizeError.riskMissing);
  if (entry == null) return fail(PositionSizeError.entryMissing);
  if (stop == null) return fail(PositionSizeError.stopMissing);
  if (![account, riskValue, entry, stop].every((v) => v.isFinite) ||
      !(target?.isFinite ?? true)) {
    return fail(PositionSizeError.notFinite);
  }
  if (account <= 0) return fail(PositionSizeError.accountNotPositive);
  if (riskValue <= 0) return fail(PositionSizeError.riskNotPositive);
  if (riskIsPercent && riskValue > 100) {
    return fail(PositionSizeError.riskPercentOver100);
  }
  if (entry <= 0) return fail(PositionSizeError.entryNotPositive);
  if (stop <= 0) return fail(PositionSizeError.stopNotPositive);
  if (stop == entry) return fail(PositionSizeError.stopEqualsEntry);

  final direction = stop < entry
      ? PositionDirection.long
      : PositionDirection.short;
  final risk = riskIsPercent ? account * riskValue / 100 : riskValue;
  final perUnit = (entry - stop).abs();
  final raw = risk / perUnit;
  // The tiny nudge keeps 100 ÷ 2 = 50 from becoming 49 through float noise.
  final units = fractional
      ? (raw * 10000 + 1e-6).floorToDouble() / 10000
      : (raw + 1e-9).floorToDouble();
  if (!units.isFinite) return fail(PositionSizeError.notFinite);

  final value = units * entry;
  double? reward;
  double? ratio;
  double? profit;
  TargetIssue? issue;
  if (target != null) {
    final right = direction == PositionDirection.long
        ? target > entry
        : target < entry;
    if (right) {
      reward = (target - entry).abs();
      ratio = reward / perUnit;
      profit = units * reward;
    } else {
      issue = TargetIssue.wrongSide;
    }
  }
  return PositionSize(
    direction: direction,
    riskAmount: risk,
    riskPerUnit: perUnit,
    units: math.max(units, 0),
    positionValue: value,
    percentOfAccount: value / account * 100,
    actualRisk: units * perUnit,
    rewardPerUnit: reward,
    riskReward: ratio,
    potentialProfit: profit,
    targetIssue: issue,
  );
}
