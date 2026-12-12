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
/// `primary` pill on the selected segment (44 dp or taller).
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

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: scheme.surfaceContainer,
        borderRadius: BorderRadius.circular(Radii.pill),
      ),
      child: Padding(
        padding: const EdgeInsets.all(Gap.xs),
        child: Row(
          children: [
            for (final o in options)
              Expanded(
                child: Semantics(
                  button: true,
                  selected: o.value == selected,
                  inMutuallyExclusiveGroup: true,
                  label: o.semanticsLabel,
                  excludeSemantics: o.semanticsLabel != null,
                  child: Material(
                    color: o.value == selected
                        ? scheme.primary
                        : Colors.transparent,
                    shape: const StadiumBorder(),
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
                                  child: Text(
                                    o.label,
                                    textAlign: TextAlign.center,
                                    style: theme.textTheme.labelLarge?.copyWith(
                                      color: o.value == selected
                                          ? scheme.onPrimary
                                          : scheme.onSurface,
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
                ),
              ),
          ],
        ),
      ),
    );
  }
}
