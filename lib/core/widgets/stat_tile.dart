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
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: Gap.xs),
            // One line, shrinking to fit: a number never breaks.
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: AlignmentDirectional.centerStart,
              child: Text(
                value,
                maxLines: 1,
                softWrap: false,
                style: theme.textTheme.titleMedium?.copyWith(color: valueColor),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 2–4 [StatTile]s in a row. Tiles wrap onto the next line instead of
/// overflowing at large text sizes, and the tiles of one line always share
/// the same height.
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
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var i = 0; i < n; i += perRow) ...[
              if (i > 0) const SizedBox(height: Gap.m),
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (var j = 0; j < perRow; j++) ...[
                      if (j > 0) const SizedBox(width: Gap.m),
                      // A short last line keeps the same tile width.
                      Expanded(
                        child: i + j < n ? children[i + j] : const SizedBox(),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}
