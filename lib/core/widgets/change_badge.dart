import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';

/// A signed percent or amount in a gain / loss / neutral container, with an
/// arrow icon. [text] must already carry its sign (`+12.50%`, `−3.10%`), so
/// meaning never depends on colour alone.
class ChangeBadge extends StatelessWidget {
  const ChangeBadge({required this.value, required this.text, super.key});

  /// The number the badge describes; its sign picks the colour and arrow.
  final double value;
  final String text;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final l10n = AppLocalizations.of(context);
    final (fg, bg, icon, word) = value > 0
        ? (colors.gain, colors.gainContainer, Icons.arrow_upward, l10n.changeUp)
        : value < 0
        ? (
            colors.loss,
            colors.lossContainer,
            Icons.arrow_downward,
            l10n.changeDown,
          )
        : (
            colors.neutral,
            colors.neutralContainer,
            Icons.remove,
            l10n.changeFlat,
          );
    return Semantics(
      label: '$word $text',
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: Gap.m,
          vertical: Gap.xs + 2,
        ),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(Radii.pill),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16, color: fg),
            const SizedBox(width: Gap.xs),
            Flexible(
              child: Text(
                text,
                style: Theme.of(context).textTheme.labelLarge
                    ?.copyWith(color: fg),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
