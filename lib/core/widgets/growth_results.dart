import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../settings/settings_scope.dart';
import '../tools/growth_point.dart';
import 'donut_chart.dart';
import 'year_bars.dart';

/// "Growth over time": invested at the base of each bar, growth on top.
/// [points] has one entry per year.
class GrowthChart extends StatelessWidget {
  const GrowthChart({required this.points, super.key});

  final List<GrowthPoint> points;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final f = context.numberFormat;
    final years = points.length;
    final shown = [for (final y in barYears(years)) points[y - 1]];
    return YearBars(
      title: l10n.growthTitle,
      bars: [for (final p in shown) YearBar(p.invested, p.value - p.invested)],
      scale: points.last.value,
      semanticsLabel: l10n.growthSemantics(
        f.currencyAmount(points.first.value),
        f.currencyAmount(points.last.value),
        years,
      ),
      startLabel: l10n.loanBalanceStart,
      endLabel: l10n.loanBalanceEnd(years),
      legend: (l10n.growthInvested, l10n.growthGrowth),
    );
  }
}

/// The hero's donut of invested against growth.
DonutChart growthDonut(
  BuildContext context, {
  required double invested,
  required double value,
}) {
  final l10n = AppLocalizations.of(context);
  final f = context.numberFormat;
  // Whole percents that add up to 100.
  final share = value <= 0 ? 100.0 : (invested / value * 100).roundToDouble();
  return DonutChart.compact(
    values: [invested, value - invested],
    semanticsLabel: l10n.investedDonutSemantics(
      f.plain(share, maxDecimals: 0),
      f.plain(100 - share, maxDecimals: 0),
    ),
  );
}
