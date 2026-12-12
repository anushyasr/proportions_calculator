import 'package:material_ui/material_ui.dart';

import '../theme/app_spacing.dart';

/// A small label above a value, on its own white (dark: card) tile. An
/// optional colour [dot] marks a chart series.
class StatTile extends StatelessWidget {
  const StatTile({
    required this.label,
    required this.value,
    super.key,
    this.valueColor,
    this.dot,
  });

  final String label;
  final String value;
  final Color? valueColor;

  /// A small leading colour dot, used for chart legends.
  final Color? dot;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Semantics(
      label: '$label: $value',
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: Gap.l, vertical: 14),
        decoration: BoxDecoration(
          color: theme.colorScheme.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(Radii.stat),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                if (dot != null) ...[
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: dot,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: Gap.s),
                ],
                Flexible(
                  child: Text(
                    label,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: Gap.xs),
            Text(
              value,
              style: theme.textTheme.titleMedium?.copyWith(color: valueColor),
            ),
          ],
        ),
      ),
    );
  }
}

/// 2–4 [StatTile]s in a row. Tiles wrap onto the next line instead of
/// overflowing at large text sizes.
class StatRow extends StatelessWidget {
  const StatRow({required this.children, super.key, this.minTileWidth = 96});

  final List<Widget> children;

  /// Narrowest a tile may get at normal text size; scales with text size.
  final double minTileWidth;

  @override
  Widget build(BuildContext context) {
    final scale = MediaQuery.textScalerOf(context).scale(1);
    return LayoutBuilder(
      builder: (context, c) {
        final n = children.length;
        final min = minTileWidth * scale;
        var perRow = ((c.maxWidth + Gap.m) / (min + Gap.m)).floor();
        perRow = perRow.clamp(1, n);
        final width = (c.maxWidth - Gap.m * (perRow - 1)) / perRow;
        return Wrap(
          spacing: Gap.m,
          runSpacing: Gap.m,
          children: [
            for (final child in children) SizedBox(width: width, child: child),
          ],
        );
      },
    );
  }
}
