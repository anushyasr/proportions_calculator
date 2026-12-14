import 'package:material_ui/material_ui.dart';

import '../theme/app_spacing.dart';

/// One option of a [ChoiceSegment].
class ChoiceOption<T> {
  const ChoiceOption(this.value, this.label, {this.icon, this.semanticsLabel});
  final T value;
  final String label;
  final IconData? icon;

  /// Read by screen readers instead of [label] (e.g. "Percent" for `%`).
  final String? semanticsLabel;
}

/// The themed segmented control used to pick a mode: a pill track with a
/// `primary` pill on the selected segment (44 dp or taller). At large text
/// sizes the segments stack when a label would not fit on one line.
class ChoiceSegment<T> extends StatelessWidget {
  const ChoiceSegment({
    required this.options,
    required this.selected,
    required this.onChanged,
    super.key,
    this.compact = false,
  });

  /// Narrow segments for many short labels (digits) on a 360 dp screen.
  final bool compact;

  final List<ChoiceOption<T>> options;
  final T selected;
  final ValueChanged<T> onChanged;

  /// Above this text scale, labels that do not fit side by side stack.
  static const double _stackFrom = 1.3;

  /// True when some label needs more than one line in a segment of [width].
  bool _tooNarrow(BuildContext context, double width) {
    final style = Theme.of(context).textTheme.labelLarge;
    final scaler = MediaQuery.textScalerOf(context);
    final room = (width - Gap.xs * 2) / options.length;
    return options.any((o) {
      final painter = TextPainter(
        text: TextSpan(text: o.label, style: style),
        textDirection: Directionality.of(context),
        textScaler: scaler,
      )..layout();
      final needed =
          painter.width +
          (compact ? 4 : Gap.m) * 2 +
          (o.icon == null ? 0 : 18 + Gap.xs);
      painter.dispose();
      return needed > room;
    });
  }

  @override
  Widget build(BuildContext context) {
    // Compact labels (digits, symbols) shrink instead.
    if (compact || MediaQuery.textScalerOf(context).scale(1) <= _stackFrom) {
      return _track(context, stacked: false);
    }
    return LayoutBuilder(
      builder: (context, c) =>
          _track(context, stacked: _tooNarrow(context, c.maxWidth)),
    );
  }

  Widget _track(BuildContext context, {required bool stacked}) {
    final scheme = Theme.of(context).colorScheme;
    final segments = [for (final o in options) _segment(context, o, stacked)];
    return DecoratedBox(
      decoration: BoxDecoration(
        color: scheme.surfaceContainer,
        borderRadius: BorderRadius.circular(stacked ? Radii.stat : Radii.pill),
      ),
      child: Padding(
        padding: const EdgeInsets.all(Gap.xs),
        child: stacked
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: segments,
              )
            : Row(children: [for (final w in segments) Expanded(child: w)]),
      ),
    );
  }

  Widget _segment(BuildContext context, ChoiceOption<T> o, bool stacked) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Semantics(
      button: true,
      selected: o.value == selected,
      inMutuallyExclusiveGroup: true,
      label: o.semanticsLabel,
      excludeSemantics: o.semanticsLabel != null,
      child: Material(
        color: o.value == selected ? scheme.primary : Colors.transparent,
        shape: stacked
            ? RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(Radii.stat),
              )
            : const StadiumBorder(),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => onChanged(o.value),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 44),
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: compact ? 4 : Gap.m,
                vertical: Gap.xs,
              ),
              child: Center(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (o.icon != null) ...[
                      Icon(
                        o.icon,
                        size: 18,
                        color: o.value == selected
                            ? scheme.onPrimary
                            : scheme.onSurface,
                      ),
                      const SizedBox(width: Gap.xs),
                    ],
                    Flexible(
                      child: _fit(
                        Text(
                          o.label,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.labelLarge?.copyWith(
                            color: o.value == selected
                                ? scheme.onPrimary
                                : scheme.onSurface,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _fit(Widget label) =>
      compact ? FittedBox(fit: BoxFit.scaleDown, child: label) : label;
}
