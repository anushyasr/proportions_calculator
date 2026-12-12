import 'dart:math' as math;

const int maxEmiMonths = 600;

/// Why an EMI could not be computed.
enum EmiError {
  principalNotPositive,
  rateNegative,
  monthsTooFew,
  monthsTooMany,
  notFinite,
}

/// One monthly instalment.
final class EmiInstalment {
  const EmiInstalment({
    required this.month,
    required this.openingBalance,
    required this.principalPart,
    required this.interestPart,
    required this.closingBalance,
  });

  /// 1-based month number.
  final int month;
  final double openingBalance;
  final double principalPart;
  final double interestPart;
  final double closingBalance;

  /// What is paid this month (principal + interest).
  double get payment => principalPart + interestPart;
}

/// Yearly totals of a schedule.
final class EmiYearSummary {
  const EmiYearSummary({
    required this.year,
    required this.principalPaid,
    required this.interestPaid,
    required this.closingBalance,
    required this.firstMonth,
    required this.monthCount,
  });

  /// 1-based loan year, or the calendar year for [scheduleByCalendarYear].
  final int year;

  /// 1-based schedule month of the first instalment in this group.
  final int firstMonth;

  /// Instalments in this group (12, or fewer for a partial year).
  final int monthCount;
  final double principalPaid;
  final double interestPaid;
  final double closingBalance;
}

/// Outcome of an EMI calculation: [EmiResult] or [EmiFailure].
sealed class EmiOutcome {
  const EmiOutcome();
}

final class EmiResult extends EmiOutcome {
  const EmiResult({
    required this.principal,
    required this.emi,
    required this.totalInterest,
    required this.totalPayment,
    required this.schedule,
  });

  final double principal;

  /// The regular monthly instalment (the last one is adjusted so the loan
  /// closes at exactly 0; see [schedule]).
  final double emi;
  final double totalInterest;
  final double totalPayment;
  final List<EmiInstalment> schedule;
}

final class EmiFailure extends EmiOutcome {
  const EmiFailure(this.error);

  final EmiError error;
}

/// Computes the EMI of a reducing-balance loan.
///
/// [annualRatePercent] of 0 is valid (EMI = principal / months).
EmiOutcome calculate(double principal, double annualRatePercent, int months) {
  if (!principal.isFinite || !annualRatePercent.isFinite) {
    return const EmiFailure(EmiError.notFinite);
  }
  if (principal <= 0) return const EmiFailure(EmiError.principalNotPositive);
  if (annualRatePercent < 0) return const EmiFailure(EmiError.rateNegative);
  if (months < 1) return const EmiFailure(EmiError.monthsTooFew);
  if (months > maxEmiMonths) return const EmiFailure(EmiError.monthsTooMany);

  final r = annualRatePercent / 12 / 100;
  final double emi;
  if (r == 0) {
    emi = principal / months;
  } else {
    // P·r / (1 - (1+r)^-n), written with log1p/expm1 to stay accurate for
    // very small rates.
    emi = principal * r / -_expm1(-months * _log1p(r));
  }
  if (!emi.isFinite) return const EmiFailure(EmiError.notFinite);

  final schedule = <EmiInstalment>[];
  var balance = principal;
  var totalInterest = 0.0;
  for (var month = 1; month <= months; month++) {
    final interest = balance * r;
    final isLast = month == months;
    final principalPart = isLast ? balance : emi - interest;
    final closing = isLast ? 0.0 : balance - principalPart;
    schedule.add(
      EmiInstalment(
        month: month,
        openingBalance: balance,
        principalPart: principalPart,
        interestPart: interest,
        closingBalance: closing,
      ),
    );
    totalInterest += interest;
    balance = closing;
  }
  return EmiResult(
    principal: principal,
    emi: emi,
    totalInterest: totalInterest,
    totalPayment: principal + totalInterest,
    schedule: List.unmodifiable(schedule),
  );
}

/// Groups a monthly [schedule] into loan years (months 1–12 = year 1, ...).
List<EmiYearSummary> scheduleByYear(List<EmiInstalment> schedule) =>
    _group(schedule, (month) => (month - 1) ~/ 12 + 1);

/// Groups a monthly [schedule] into calendar years, where month 1 is
/// [startMonth] (1–12) of [startYear]. A loan starting in October has a
/// first group of 3 months.
List<EmiYearSummary> scheduleByCalendarYear(
  List<EmiInstalment> schedule, {
  required int startYear,
  required int startMonth,
}) {
  assert(startMonth >= 1 && startMonth <= 12);
  return _group(
    schedule,
    (month) => startYear + (startMonth - 1 + month - 1) ~/ 12,
  );
}

List<EmiYearSummary> _group(
  List<EmiInstalment> schedule,
  int Function(int month) yearOf,
) {
  final years = <EmiYearSummary>[];
  var i = 0;
  while (i < schedule.length) {
    final year = yearOf(schedule[i].month);
    final first = schedule[i].month;
    var count = 0;
    var principal = 0.0;
    var interest = 0.0;
    var closing = 0.0;
    while (i < schedule.length && yearOf(schedule[i].month) == year) {
      principal += schedule[i].principalPart;
      interest += schedule[i].interestPart;
      closing = schedule[i].closingBalance;
      count++;
      i++;
    }
    years.add(
      EmiYearSummary(
        year: year,
        principalPaid: principal,
        interestPaid: interest,
        closingBalance: closing,
        firstMonth: first,
        monthCount: count,
      ),
    );
  }
  return years;
}

double _log1p(double x) => math.log(1 + x) - ((1 + x) - 1 - x) / (1 + x);

double _expm1(double x) {
  final u = math.exp(x);
  if (u == 1) return x;
  final um1 = u - 1;
  if (um1 == -1) return -1;
  return um1 * x / math.log(u);
}
