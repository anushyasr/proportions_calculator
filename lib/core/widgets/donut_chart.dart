import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';

/// A simple custom-painted donut. [values] are relative sizes; [colors] come
/// from the chart palette (wraps). Animates on change (≤ 250 ms) unless the
/// platform asks to reduce motion.
class DonutChart extends StatefulWidget {
  const DonutChart({
    required this.values,
    super.key,
    this.colors,
    this.center,
    this.size = 160,
    this.thickness = 22,
    this.semanticsLabel,
    this.track,
  }) : _onHero = false;

  /// Ring only (no centre text), 84 dp, drawn in the hero card's colours:
  /// the first value in `heroRing` over a `heroTrack` ring. For use as
  /// `ResultHero.trailing`.
  const DonutChart.compact({
    required this.values,
    required String this.semanticsLabel,
    super.key,
  }) : colors = null,
       center = null,
       size = 84,
       thickness = 10,
       track = null,
       _onHero = true;

  final List<double> values;
  final bool _onHero;

  /// Ring colour behind the segments; defaults to `surfaceContainer`.
  final Color? track;
  final List<Color>? colors;

  /// Widget in the hole, e.g. a total.
  final Widget? center;
  final double size;
  final double thickness;
  final String? semanticsLabel;

  @override
  State<DonutChart> createState() => _DonutChartState();
}

class _DonutChartState extends State<DonutChart>
    with SingleTickerProviderStateMixin {
  late final AnimationController _anim = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 250),
    value: 1,
  );
  late List<double> _from = _fractions(widget.values);
  late List<double> _to = _from;

  static List<double> _fractions(List<double> v) {
    final clean = [for (final x in v) x.isFinite && x > 0 ? x : 0.0];
    final sum = clean.fold<double>(0, (a, b) => a + b);
    return sum == 0
        ? [for (final _ in clean) 0.0]
        : [for (final x in clean) x / sum];
  }

  List<double> get _current {
    final t = Curves.easeOut.transform(_anim.value);
    final n = math.max(_from.length, _to.length);
    return [
      for (var i = 0; i < n; i++)
        (i < _from.length ? _from[i] : 0.0) * (1 - t) +
            (i < _to.length ? _to[i] : 0.0) * t,
    ];
  }

  @override
  void didUpdateWidget(DonutChart old) {
    super.didUpdateWidget(old);
    final next = _fractions(widget.values);
    if (next.length == _to.length &&
        List.generate(next.length, (i) => next[i] == _to[i]).every((e) => e)) {
      return;
    }
    _from = _current;
    _to = next;
    if (MediaQuery.disableAnimationsOf(context)) {
      _anim.value = 1;
    } else {
      _anim.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final app = context.appColors;
    final onHero = widget._onHero;
    final palette =
        widget.colors ?? (onHero ? [app.heroRing, app.heroTrack] : app.chart);
    final track =
        widget.track ??
        (onHero
            ? app.heroTrack
            : Theme.of(context).colorScheme.surfaceContainer);
    return Semantics(
      label: widget.semanticsLabel,
      image: true,
      child: SizedBox.square(
        dimension: widget.size,
        child: Stack(
          alignment: Alignment.center,
          children: [
            AnimatedBuilder(
              animation: _anim,
              builder: (context, _) => CustomPaint(
                size: Size.square(widget.size),
                painter: _DonutPainter(
                  fractions: _current,
                  colors: palette,
                  track: track,
                  thickness: widget.thickness,
                ),
              ),
            ),
            if (widget.center != null)
              Padding(
                padding: EdgeInsets.all(widget.thickness + Gap.s),
                child: Center(child: widget.center),
              ),
          ],
        ),
      ),
    );
  }
}

class _DonutPainter extends CustomPainter {
  _DonutPainter({
    required this.fractions,
    required this.colors,
    required this.track,
    required this.thickness,
  });

  final List<double> fractions;
  final List<Color> colors;
  final Color track;
  final double thickness;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final arc = rect.deflate(thickness / 2);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = thickness
      ..isAntiAlias = true;

    paint.color = track;
    canvas.drawArc(arc, 0, 2 * math.pi, false, paint);

    final nonZero = fractions.where((f) => f > 0.0005).length;
    // A hairline gap between segments, only when there are several.
    final gap = nonZero > 1 ? 0.02 : 0.0;
    var start = -math.pi / 2;
    for (var i = 0; i < fractions.length; i++) {
      final sweep = fractions[i] * 2 * math.pi;
      if (sweep <= 0.001) continue;
      paint.color = colors[i % colors.length];
      canvas.drawArc(
        arc,
        start + gap / 2,
        math.max(0.001, sweep - gap),
        false,
        paint,
      );
      start += sweep;
    }
  }

  @override
  bool shouldRepaint(_DonutPainter old) =>
      old.fractions != fractions ||
      old.colors != colors ||
      old.track != track ||
      old.thickness != thickness;
}

/// One legend row: swatch, label and value text.
class LegendItem {
  const LegendItem({required this.label, required this.color, this.value});
  final String label;
  final Color color;
  final String? value;
}

/// Legend for a [DonutChart]. Each entry has text, so colour is never the only
/// cue.
class DonutLegend extends StatelessWidget {
  const DonutLegend({required this.items, super.key});

  final List<LegendItem> items;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final item in items)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: Gap.xs),
            child: Semantics(
              label: item.value == null
                  ? item.label
                  : '${item.label}: ${item.value}',
              excludeSemantics: true,
              child: Row(
                children: [
                  Container(
                    width: 12,
                    height: 12,
                    decoration: BoxDecoration(
                      color: item.color,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: Gap.s),
                  Expanded(
                    child: Text(item.label, style: theme.textTheme.bodyMedium),
                  ),
                  if (item.value != null)
                    Text(item.value!, style: theme.textTheme.labelLarge),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
