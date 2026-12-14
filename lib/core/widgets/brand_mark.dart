import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

/// The "Rising chart" mark, as on the launcher icon. The geometry repeats
/// `assets/brand/icon.svg`. Decorative: it has no semantics of its own.
class BrandMark extends StatelessWidget {
  const BrandMark({
    required this.size,
    super.key,
    this.monochrome = false,
    this.color,
  });

  final double size;

  /// Paints bars and line in one [color], without a background.
  final bool monochrome;

  /// The colour of a [monochrome] mark; `onSurface` if not given.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.appColors;
    final one = monochrome ? color ?? theme.colorScheme.onSurface : null;
    return CustomPaint(
      size: Size.square(size),
      painter: _BrandMarkPainter(
        background: monochrome ? null : colors.heroContainer,
        // The dark Berry tile is too dim on the hero colour.
        bars:
            one ??
            (theme.brightness == Brightness.light
                ? colors.loansTint.tile
                : colors.onHeroMuted),
        line: one ?? colors.onHero,
      ),
    );
  }
}

class _BrandMarkPainter extends CustomPainter {
  const _BrandMarkPainter({
    required this.background,
    required this.bars,
    required this.line,
  });

  final Color? background;
  final Color bars;
  final Color line;

  @override
  void paint(Canvas canvas, Size size) {
    // Show the middle 72 of the 108 grid, like a launcher does.
    canvas.scale(size.shortestSide / 72);
    canvas.translate(-18, -18);

    if (background case final color?) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(18, 18, 72, 72),
          const Radius.circular(16),
        ),
        Paint()..color = color,
      );
    }

    canvas.translate(54, 54);
    canvas.scale(0.92);
    canvas.translate(-54, -54);

    final fill = Paint()..color = bars;
    for (final (x, y, height) in const [
      (33.0, 62.0, 14.0),
      (49.0, 54.0, 22.0),
      (65.0, 44.0, 32.0),
    ]) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x, y, 10, height),
          const Radius.circular(3),
        ),
        fill,
      );
    }

    final stroke = Paint()
      ..color = line
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.5
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final trend = Path()
      ..moveTo(31, 52)
      ..lineTo(45, 40)
      ..lineTo(55, 45)
      ..lineTo(73, 29)
      // Arrow head.
      ..moveTo(64, 29)
      ..lineTo(73, 29)
      ..lineTo(73, 38);
    canvas.drawPath(trend, stroke);
  }

  @override
  bool shouldRepaint(_BrandMarkPainter old) =>
      old.background != background || old.bars != bars || old.line != line;
}
