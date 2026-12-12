import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';

/// The solid berry result card: a label, one big number, an optional pill
/// and sub-line, a copy button and an optional [trailing] widget.
class ResultHero extends StatelessWidget {
  const ResultHero({
    required this.label,
    required this.value,
    super.key,
    this.subLine,
    this.copyText,
    this.valueIcon,
    this.semanticsLabel,
    this.badge,
    this.trailing,
  });

  /// Narrowest card that still shows [trailing].
  static const double trailingMinWidth = 340;

  final String label;

  /// The formatted number shown big.
  final String value;
  final String? subLine;

  /// What the copy button copies; defaults to [value].
  final String? copyText;

  /// An arrow (or similar) shown before the value, so a gain or loss never
  /// depends on colour. The value itself is always `onHero`.
  final IconData? valueIcon;

  /// Replaces the default `label: value` screen-reader text.
  final String? semanticsLabel;

  /// A widget (e.g. a `ChangeBadge`) shown under the value.
  final Widget? badge;

  /// Shown on the right, vertically centred, when the card is at least
  /// [trailingMinWidth] wide (e.g. a compact donut).
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final colors = context.appColors;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: colors.heroContainer,
        borderRadius: BorderRadius.circular(Radii.hero),
      ),
      child: LayoutBuilder(
        builder: (context, c) {
          final showTrailing =
              trailing != null && c.maxWidth + 44 >= trailingMinWidth;
          return Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: colors.onHeroMuted,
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
                              Icon(valueIcon, size: 30, color: colors.onHero),
                              const SizedBox(width: Gap.xs),
                            ],
                            Text(
                              value,
                              maxLines: 1,
                              style: theme.textTheme.headlineLarge?.copyWith(
                                color: colors.onHero,
                                fontWeight: FontWeight.w800,
                                letterSpacing: heroLetterSpacing,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    if (badge != null) ...[
                      const SizedBox(height: Gap.s),
                      badge!,
                    ],
                    if (subLine != null) ...[
                      const SizedBox(height: Gap.xs),
                      Text(
                        subLine!,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: colors.onHeroMuted,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (showTrailing) ...[const SizedBox(width: Gap.m), trailing!],
              IconButton(
                tooltip: l10n.actionCopyValue(label),
                color: colors.onHero,
                icon: const Icon(Icons.copy_outlined),
                onPressed: () async {
                  final messenger = ScaffoldMessenger.of(context);
                  await Clipboard.setData(
                    ClipboardData(text: copyText ?? value),
                  );
                  messenger
                    ..hideCurrentSnackBar()
                    ..showSnackBar(SnackBar(content: Text(l10n.actionCopied)));
                },
              ),
            ],
          );
        },
      ),
    );
  }
}
