import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import 'section_card.dart';

/// The most bars a chart draws.
const int maxYearBars = 30;

/// The years (1-based) that get a bar: every year, or above [maxBars] years
/// the last year of each of [maxBars] even groups.
List<int> barYears(int years, {int maxBars = maxYearBars}) {
  final bars = years < maxBars ? years : maxBars;
  return [for (var i = 1; i <= bars; i++) (i * years / bars).ceil()];
}

/// One bar: a base segment and an optional one stacked on it.
class YearBar {
  const YearBar(this.base, [this.stacked = 0]);
  final double base;
  final double stacked;
  double get total => base + stacked;
}

/// One bar per year (or group of years) in a titled card.
///
/// Without [legend] the bars are one segment, fading from the first chart
/// colour for later years. With it they are two colour-coded segments.
class YearBars extends StatelessWidget {
  const YearBars({
    required this.title,
    required this.bars,
    required this.scale,
    required this.semanticsLabel,
    required this.startLabel,
    required this.endLabel,
    super.key,
    this.legend,
  });

  static const double barAreaHeight = 70;

  final String title;
  final List<YearBar> bars;

  /// The value of a full-height bar.
  final double scale;

  /// The text alternative of the whole chart.
  final String semanticsLabel;
  final String startLabel;
  final String endLabel;

  /// Names of the base and the stacked segment.
  final (String, String)? legend;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.appColors;
    final fade = theme.colorScheme.primaryContainer;
    final muted = theme.textTheme.labelMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final n = bars.length;
    final baseColor = colors.chartColor(0);
    final stackedColor = colors.chartColor(2);

    Widget bar(int i) {
      final b = bars[i];
      final Widget fill;
      if (legend == null) {
        fill = DecoratedBox(
          decoration: BoxDecoration(
            color: Color.lerp(baseColor, fade, n < 2 ? 0 : i / (n - 1)),
            borderRadius: BorderRadius.circular(4),
          ),
        );
      } else {
        final stacked = b.total <= 0
            ? 0
            : (b.stacked / b.total * 1000).round().clamp(0, 1000);
        fill = ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (stacked > 0)
                Expanded(
                  flex: stacked,
                  child: ColoredBox(color: stackedColor),
                ),
              if (stacked < 1000)
                Expanded(
                  flex: 1000 - stacked,
                  child: ColoredBox(color: baseColor),
                ),
            ],
          ),
        );
      }
      return FractionallySizedBox(
        alignment: Alignment.bottomCenter,
        heightFactor: scale <= 0 ? 0 : (b.total / scale).clamp(0.03, 1.0),
        child: fill,
      );
    }

    Widget key(Color color, String text) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: Gap.s),
        Text(text, style: muted),
      ],
    );

    return SectionCard(
      title: title,
      child: Semantics(
        label: semanticsLabel,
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
                    Expanded(child: bar(i)),
                  ],
                ],
              ),
            ),
            const SizedBox(height: Gap.s),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(child: Text(startLabel, style: muted)),
                const SizedBox(width: Gap.s),
                Flexible(
                  child: Text(endLabel, textAlign: TextAlign.end, style: muted),
                ),
              ],
            ),
            if (legend case (final base, final stacked)) ...[
              const SizedBox(height: Gap.s),
              Wrap(
                spacing: Gap.l,
                runSpacing: Gap.xs,
                children: [key(baseColor, base), key(stackedColor, stacked)],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
