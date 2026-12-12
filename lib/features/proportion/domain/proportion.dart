/// The four terms of A : B = C : D.
enum ProportionTerm { a, b, c, d }

/// Why a proportion could not be solved.
enum ProportionError {
  /// Fewer than three values given (or more than one missing).
  tooFewValues,

  /// All four values given: nothing to solve.
  allFilled,

  /// Solving needs a division by zero (or the result is not finite).
  cannotSolve,
}

/// Outcome of solving: [ProportionSolved] or [ProportionFailure].
sealed class ProportionOutcome {
  const ProportionOutcome();
}

final class ProportionSolved extends ProportionOutcome {
  const ProportionSolved({required this.missing, required this.value});

  final ProportionTerm missing;
  final double value;
}

final class ProportionFailure extends ProportionOutcome {
  const ProportionFailure(this.error);

  final ProportionError error;
}

/// Solves A : B = C : D (that is, A·D = B·C) for the one `null` argument.
///
/// `null` means "not entered"; 0 is a valid value.
ProportionOutcome solve(double? a, double? b, double? c, double? d) {
  final values = [a, b, c, d];
  final missing = [
    for (var i = 0; i < 4; i++)
      if (values[i] == null) i,
  ];
  if (missing.isEmpty) {
    return const ProportionFailure(ProportionError.allFilled);
  }
  if (missing.length > 1) {
    return const ProportionFailure(ProportionError.tooFewValues);
  }

  final double numerator;
  final double divisor;
  switch (ProportionTerm.values[missing.single]) {
    case ProportionTerm.a:
      numerator = b! * c!;
      divisor = d!;
    case ProportionTerm.b:
      numerator = a! * d!;
      divisor = c!;
    case ProportionTerm.c:
      numerator = a! * d!;
      divisor = b!;
    case ProportionTerm.d:
      numerator = b! * c!;
      divisor = a!;
  }
  if (divisor == 0) {
    return const ProportionFailure(ProportionError.cannotSolve);
  }
  // "+ 0.0" turns -0.0 into 0.0.
  final value = numerator / divisor + 0.0;
  if (!value.isFinite) {
    return const ProportionFailure(ProportionError.cannotSolve);
  }
  return ProportionSolved(
    missing: ProportionTerm.values[missing.single],
    value: value,
  );
}
