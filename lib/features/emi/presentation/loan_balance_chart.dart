import 'package:material_ui/material_ui.dart';

import '../../../core/settings/settings_scope.dart';
import '../../../core/widgets/year_bars.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/emi.dart' as domain;

/// The balance left at the end of each year, one entry per year. Above
/// [maxBars] years the years are grouped evenly: each entry is the balance at
/// the end of its group's last year.
///
/// Pure presentation over the schedule: it only picks rows of it.
List<double> yearEndBalances(
  List<domain.EmiInstalment> schedule, {
  int maxBars = maxYearBars,
}) {
  if (schedule.isEmpty) return const [];
  return [
    for (final year in barYears((schedule.length + 11) ~/ 12, maxBars: maxBars))
      schedule[(year * 12).clamp(1, schedule.length) - 1].closingBalance,
  ];
}

/// "Balance over time": one bar per year (or per group of years) showing the
/// balance left.
class BalanceOverTime extends StatelessWidget {
  const BalanceOverTime({required this.result, super.key});

  final domain.EmiResult result;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final f = context.numberFormat;
    final balances = yearEndBalances(result.schedule);
    final years = (result.schedule.length + 11) ~/ 12;
    return YearBars(
      title: l10n.loanBalanceTitle,
      bars: [for (final b in balances) YearBar(b)],
      scale: result.principal,
      semanticsLabel: l10n.loanBalanceSemantics(
        f.currencyAmount(result.principal),
        f.currencyAmount(balances.last),
        years,
      ),
      startLabel: l10n.loanBalanceStart,
      endLabel: l10n.loanBalanceEnd(years),
    );
  }
}
