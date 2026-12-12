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
  });

  final String label;

  /// The formatted number shown big.
  final String value;
  final String? subLine;

  /// What the copy button copies; defaults to [value].
  final String? copyText;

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
                label: '$label: $value',
                excludeSemantics: true,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(
                    value,
                    maxLines: 1,
                    style: theme.textTheme.displaySmall,
                  ),
                ),
              ),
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
