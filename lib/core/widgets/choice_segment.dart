import 'package:material_ui/material_ui.dart';

/// One option of a [ChoiceSegment].
class ChoiceOption<T> {
  const ChoiceOption(this.value, this.label, {this.icon});
  final T value;
  final String label;
  final IconData? icon;
}

/// The themed segmented control used to pick a mode.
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
    return SegmentedButton<T>(
      showSelectedIcon: false,
      style: compact
          ? const ButtonStyle(
              minimumSize: WidgetStatePropertyAll(Size(0, 48)),
              padding: WidgetStatePropertyAll(
                EdgeInsets.symmetric(horizontal: 4),
              ),
            )
          : null,
      segments: [
        for (final o in options)
          ButtonSegment<T>(
            value: o.value,
            icon: o.icon == null ? null : Icon(o.icon),
            label: Text(o.label, textAlign: TextAlign.center),
          ),
      ],
      selected: {selected},
      onSelectionChanged: (s) => onChanged(s.first),
    );
  }
}
