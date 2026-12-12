import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../theme/app_spacing.dart';

/// A label, one big number and a copy button.
class ResultHero extends StatelessWidget {
  const ResultHero({
    required this.label,
    required this.value,
    super.key,
    this.subLine,
    this.copyText,
    this.valueColor,
    this.valueIcon,
    this.semanticsLabel,
    this.badge,
  });

  final String label;

  /// The formatted number shown big.
  final String value;
  final String? subLine;

  /// What the copy button copies; defaults to [value].
  final String? copyText;

  /// Colour of the value (gain / loss / neutral). Pair it with [valueIcon]
  /// so meaning never depends on colour alone.
  final Color? valueColor;

  /// An arrow (or similar) shown before the value.
  final IconData? valueIcon;

  /// Replaces the default `label: value` screen-reader text.
  final String? semanticsLabel;

  /// A widget (e.g. a `ChangeBadge`) shown under the value.
  final Widget? badge;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: theme.textTheme.labelLarge?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: Gap.xs),
              Semantics(
                label: semanticsLabel ?? '$label: $value',
                excludeSemantics: true,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: AlignmentDirectional.centerStart,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (valueIcon != null) ...[
                        Icon(valueIcon, size: 32, color: valueColor),
                        const SizedBox(width: Gap.xs),
                      ],
                      Text(
                        value,
                        maxLines: 1,
                        style: theme.textTheme.displaySmall?.copyWith(
                          color: valueColor,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (badge != null) ...[const SizedBox(height: Gap.s), badge!],
              if (subLine != null) ...[
                const SizedBox(height: Gap.xs),
                Text(
                  subLine!,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ],
          ),
        ),
        IconButton(
          tooltip: l10n.actionCopyValue(label),
          icon: const Icon(Icons.copy_outlined),
          onPressed: () async {
            final messenger = ScaffoldMessenger.of(context);
            await Clipboard.setData(ClipboardData(text: copyText ?? value));
            messenger
              ..hideCurrentSnackBar()
              ..showSnackBar(SnackBar(content: Text(l10n.actionCopied)));
          },
        ),
      ],
    );
  }
}
