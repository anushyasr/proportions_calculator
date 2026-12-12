import 'package:flutter_test/flutter_test.dart';
import 'package:proportions_calculator/features/position_size/domain/position_size.dart';

PositionSize ok(PositionSizeOutcome o) {
  expect(o, isA<PositionSize>());
  return o as PositionSize;
}

PositionSizeError err(PositionSizeOutcome o) {
  expect(o, isA<PositionSizeFailure>());
  return (o as PositionSizeFailure).error;
}

PositionSizeOutcome run({
  double? account = 10000,
  double? risk = 1,
  bool percent = true,
  double? entry = 50,
  double? stop = 48,
  double? target,
  bool fractional = false,
}) => calculatePositionSize(
  account: account,
  riskValue: risk,
  riskIsPercent: percent,
  entry: entry,
  stop: stop,
  target: target,
  fractional: fractional,
);

void main() {
  test('10,000 at 1%, entry 50, stop 48, target 56 → 50 units, R:R 1:3', () {
    final r = ok(run(target: 56));
    expect(r.direction, PositionDirection.long);
    expect(r.riskAmount, 100);
    expect(r.riskPerUnit, 2);
    expect(r.units, 50);
    expect(r.positionValue, 2500);
    expect(r.percentOfAccount, 25);
    expect(r.actualRisk, 100);
    expect(r.rewardPerUnit, 6);
    expect(r.riskReward, 3);
    expect(r.potentialProfit, 300);
    expect(r.targetIssue, isNull);
    expect(r.needsLeverage, isFalse);
  });

  test('short: stop above the entry', () {
    final r = ok(run(entry: 50, stop: 52, target: 44));
    expect(r.direction, PositionDirection.short);
    expect(r.units, 50);
    expect(r.riskReward, 3);
    expect(r.potentialProfit, 300);
  });

  test('a fixed risk amount', () {
    final r = ok(run(risk: 250, percent: false));
    expect(r.riskAmount, 250);
    expect(r.units, 125);
    expect(r.actualRisk, 250);
  });

  test('units are rounded down, never up', () {
    final r = ok(run(risk: 101, percent: false)); // 101 / 2 = 50.5
    expect(r.units, 50);
    expect(r.actualRisk, lessThanOrEqualTo(101));
  });

  test('fractional units floor to 4 decimals', () {
    final r = ok(
      run(account: 1000, risk: 1, entry: 3, stop: 2.7, fractional: true),
    );
    // risk 10 / 0.3 = 33.3333…
    expect(r.units, 33.3333);
    expect(r.actualRisk, lessThanOrEqualTo(10));
  });

  test('fractional units keep exact values exact', () {
    final r = ok(run(risk: 100, percent: false, fractional: true));
    expect(r.units, 50);
  });

  test('stop equal to the entry is an error', () {
    expect(err(run(stop: 50)), PositionSizeError.stopEqualsEntry);
  });

  test('risk smaller than one unit gives 0 units', () {
    final r = ok(run(risk: 1, percent: false));
    expect(r.units, 0);
    expect(r.isZero, isTrue);
    expect(r.positionValue, 0);
    expect(r.actualRisk, 0);
  });

  test('a target on the wrong side keeps the size and flags the target', () {
    final r = ok(run(target: 45));
    expect(r.units, 50);
    expect(r.targetIssue, TargetIssue.wrongSide);
    expect(r.riskReward, isNull);
    expect(r.potentialProfit, isNull);
    expect(ok(run(target: 50)).targetIssue, TargetIssue.wrongSide);
    expect(
      ok(run(entry: 50, stop: 52, target: 56)).targetIssue,
      TargetIssue.wrongSide,
    );
  });

  test('more than the account needs margin or leverage', () {
    final r = ok(run(account: 1000, risk: 10, entry: 50, stop: 49.5));
    expect(r.units, 200);
    expect(r.percentOfAccount, 1000);
    expect(r.needsLeverage, isTrue);
  });

  test('exactly the account is not flagged', () {
    final r = ok(
      run(account: 1000, risk: 100, percent: false, entry: 10, stop: 9),
    );
    expect(r.percentOfAccount, 100);
    expect(r.needsLeverage, isFalse);
  });

  test('missing and invalid inputs', () {
    expect(err(run(account: null)), PositionSizeError.accountMissing);
    expect(err(run(risk: null)), PositionSizeError.riskMissing);
    expect(err(run(entry: null)), PositionSizeError.entryMissing);
    expect(err(run(stop: null)), PositionSizeError.stopMissing);
    expect(err(run(account: 0)), PositionSizeError.accountNotPositive);
    expect(err(run(risk: 0)), PositionSizeError.riskNotPositive);
    expect(err(run(risk: 101)), PositionSizeError.riskPercentOver100);
    expect(run(risk: 101, percent: false), isA<PositionSize>());
    expect(err(run(entry: 0)), PositionSizeError.entryNotPositive);
    expect(err(run(stop: 0)), PositionSizeError.stopNotPositive);
  });

  test('overflow is notFinite', () {
    expect(
      err(run(account: 1e308, risk: 1e308, percent: false, stop: 49.999999)),
      PositionSizeError.notFinite,
    );
  });
}
