/// Why a split could not be computed.
enum SplitError {
  totalNotPositive,
  tooFewShares,
  negativeShare,
  allZero,
  notFinite,
}

/// One share of a split.
final class SplitShare {
  const SplitShare({required this.amountCents, required this.percentOfTotal});

  /// Amount in minor units (cents), exact.
  final int amountCents;

  /// This share as a percent of the total (the input percent in percent
  /// mode, `part / sum * 100` in ratio mode).
  final double percentOfTotal;

  /// Amount rounded to 2 decimals.
  double get amount => amountCents / 100;
}

/// Outcome of a split: [SplitResult] or [SplitFailure].
sealed class SplitOutcome {
  const SplitOutcome();
}

final class SplitResult extends SplitOutcome {
  const SplitResult({
    required this.totalCents,
    required this.shares,
    required this.percentSum,
    required this.remainingPercent,
    required this.isBalanced,
  });

  /// Total rounded to 2 decimals, in cents.
  final int totalCents;
  final List<SplitShare> shares;

  /// Sum of the input percents (100 in ratio mode).
  final double percentSum;

  /// `100 - percentSum` (0 in ratio mode).
  final double remainingPercent;

  /// True when [percentSum] is within 0.01 of 100 (always true in ratio mode).
  final bool isBalanced;
}

final class SplitFailure extends SplitOutcome {
  const SplitFailure(this.error);

  final SplitError error;
}

/// Splits [total] by [percents]. When the percents are balanced (sum within
/// 0.01 of 100) the rounded amounts add up exactly to the rounded total;
/// otherwise each amount is `total * percent / 100` rounded on its own.
SplitOutcome byPercent(double total, List<double> percents) {
  final bad = _validate(total, percents);
  if (bad != null) return SplitFailure(bad);

  final sum = _sum(percents);
  final balanced = (sum - 100).abs() <= 0.01;
  final totalCents = (total * 100).round();

  final List<int> cents;
  if (balanced) {
    cents = _largestRemainder(totalCents, percents, sum);
  } else {
    cents = [for (final p in percents) (total * p / 100 * 100).round()];
  }
  return SplitResult(
    totalCents: totalCents,
    shares: [
      for (var i = 0; i < percents.length; i++)
        SplitShare(amountCents: cents[i], percentOfTotal: percents[i]),
    ],
    percentSum: sum,
    remainingPercent: 100 - sum,
    isBalanced: balanced,
  );
}

/// Splits [total] in proportion to [parts].
SplitOutcome byRatio(double total, List<double> parts) {
  final bad = _validate(total, parts);
  if (bad != null) return SplitFailure(bad);

  final sum = _sum(parts);
  final totalCents = (total * 100).round();
  final cents = _largestRemainder(totalCents, parts, sum);
  return SplitResult(
    totalCents: totalCents,
    shares: [
      for (var i = 0; i < parts.length; i++)
        SplitShare(amountCents: cents[i], percentOfTotal: parts[i] / sum * 100),
    ],
    percentSum: 100,
    remainingPercent: 0,
    isBalanced: true,
  );
}

SplitError? _validate(double total, List<double> shares) {
  if (!total.isFinite || shares.any((s) => !s.isFinite)) {
    return SplitError.notFinite;
  }
  if (total <= 0) return SplitError.totalNotPositive;
  if (shares.length < 2) return SplitError.tooFewShares;
  if (shares.any((s) => s < 0)) return SplitError.negativeShare;
  if (_sum(shares) <= 0) return SplitError.allZero;
  return null;
}

double _sum(List<double> values) => values.fold(0, (a, b) => a + b);

/// Distributes [totalCents] over [weights] so the parts sum exactly to it.
List<int> _largestRemainder(int totalCents, List<double> weights, double sum) {
  final quotas = [for (final w in weights) totalCents * w / sum];
  // Small epsilon so a quota like 2.9999999999 floors to 3, not 2.
  final floors = [for (final q in quotas) (q + 1e-9).floor()];
  var leftover = totalCents - floors.fold(0, (a, b) => a + b);

  final order = List<int>.generate(weights.length, (i) => i)
    ..sort((a, b) {
      final byRemainder = (quotas[b] - floors[b]).compareTo(
        quotas[a] - floors[a],
      );
      return byRemainder != 0 ? byRemainder : a.compareTo(b);
    });
  for (final i in order) {
    if (leftover <= 0) break;
    floors[i]++;
    leftover--;
  }
  return floors;
}

/// [n] percents with 2 decimals that add up to exactly 100.00; the first
/// few get the extra cent (`3` → 33.34, 33.33, 33.33). Empty for `n < 1`.
List<double> equalPercents(int n) {
  if (n < 1) return const [];
  final base = 10000 ~/ n;
  final extra = 10000 - base * n;
  return [for (var i = 0; i < n; i++) (base + (i < extra ? 1 : 0)) / 100];
}

/// Turns ratio [parts] into percents with 2 decimals that add up to exactly
/// 100.00 (largest remainder). Returns `null` when that is impossible: no
/// parts, a negative or non-finite part, or all parts zero.
List<double>? ratioToPercents(List<double> parts) {
  if (parts.isEmpty || parts.any((p) => !p.isFinite || p < 0)) return null;
  final sum = _sum(parts);
  if (sum <= 0) return null;
  return [for (final c in _largestRemainder(10000, parts, sum)) c / 100];
}
