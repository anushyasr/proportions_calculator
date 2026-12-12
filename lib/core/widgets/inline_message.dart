import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';

enum MessageKind { info, warning, error }

/// An info, warning or error banner with icon and text.
class InlineMessage extends StatelessWidget {
  const InlineMessage({
    required this.text,
    super.key,
    this.kind = MessageKind.info,
  });

  final String text;
  final MessageKind kind;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final colors = context.appColors;
    final l10n = AppLocalizations.of(context);
    final (fg, bg, icon, word) = switch (kind) {
      MessageKind.info => (
        scheme.onPrimaryContainer,
        scheme.primaryContainer,
        Icons.info_outline,
        l10n.messageInfo,
      ),
      MessageKind.warning => (
        colors.warning,
        colors.warningContainer,
        Icons.warning_amber_rounded,
        l10n.messageWarning,
      ),
      MessageKind.error => (
        colors.loss,
        colors.lossContainer,
        Icons.error_outline,
        l10n.messageError,
      ),
    };
    return Semantics(
      container: true,
      liveRegion: kind != MessageKind.info,
      label: '$word: $text',
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.all(Gap.m),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(Radii.input),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: fg, size: 20),
            const SizedBox(width: Gap.m),
            Expanded(
              child: Text(
                text,
                style: Theme.of(context).textTheme.bodyMedium
                    ?.copyWith(color: fg),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
