import 'package:material_ui/material_ui.dart';

import '../../../core/settings/settings_scope.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/section_card.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/emi.dart' as domain;

/// The most bars the balance chart draws.
const int maxBalanceBars = 30;

/// The balance left at the end of each year, one entry per year. Above
/// [maxBars] years the years are grouped evenly: each entry is the balance at
/// the end of its group's last year.
///
/// Pure presentation over the schedule: it only picks rows of it.
List<double> yearEndBalances(
  List<domain.EmiInstalment> schedule, {
  int maxBars = maxBalanceBars,
}) {
  if (schedule.isEmpty) return const [];
  final years = (schedule.length + 11) ~/ 12;
  final bars = years < maxBars ? years : maxBars;
  return [
    for (var i = 1; i <= bars; i++)
      () {
        final lastYear = (i * years / bars).ceil();
        final month = (lastYear * 12).clamp(1, schedule.length);
        return schedule[month - 1].closingBalance;
      }(),
  ];
}

/// "Balance over time": one bar per year (or per group of years) showing the
/// balance left, fading from the first chart colour towards
/// `primaryContainer` for later years.
class BalanceOverTime extends StatelessWidget {
  const BalanceOverTime({required this.result, super.key});

  static const double barAreaHeight = 70;

  final domain.EmiResult result;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final f = context.numberFormat;
    final theme = Theme.of(context);
    final colors = context.appColors;
    final balances = yearEndBalances(result.schedule);
    final years = (result.schedule.length + 11) ~/ 12;
    final fade = theme.colorScheme.primaryContainer;
    final muted = theme.textTheme.labelMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final n = balances.length;
    return SectionCard(
      title: l10n.loanBalanceTitle,
      child: Semantics(
        label: l10n.loanBalanceSemantics(
          f.currencyAmount(result.principal),
          f.currencyAmount(balances.last),
          years,
        ),
        excludeSemantics: true,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              height: barAreaHeight,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  for (var i = 0; i < n; i++) ...[
                    if (i > 0) const SizedBox(width: 3),
                    Expanded(
                      child: FractionallySizedBox(
                        alignment: Alignment.bottomCenter,
                        heightFactor: result.principal <= 0
                            ? 0
                            : (balances[i] / result.principal).clamp(0.03, 1.0),
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: Color.lerp(
                              colors.chartColor(0),
                              fade,
                              n < 2 ? 0 : i / (n - 1),
                            ),
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: Gap.s),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(child: Text(l10n.loanBalanceStart, style: muted)),
                const SizedBox(width: Gap.s),
                Flexible(
                  child: Text(
                    l10n.loanBalanceEnd(years),
                    textAlign: TextAlign.end,
                    style: muted,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
