import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../theme/app_spacing.dart';

/// A collapsed "More options" section inside an inputs card.
///
/// Starts open when [initiallyExpanded] (for example, when a saved option is
/// set). [onExpansionChanged] lets the screen know which field is the last
/// one, so it can show the "done" key there.
class MoreOptions extends StatelessWidget {
  const MoreOptions({
    required this.children,
    super.key,
    this.initiallyExpanded = false,
    this.onExpansionChanged,
  });

  final List<Widget> children;
  final bool initiallyExpanded;
  final ValueChanged<bool>? onExpansionChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Theme(
      // No divider lines above and below.
      data: theme.copyWith(dividerColor: Colors.transparent),
      child: ExpansionTile(
        initiallyExpanded: initiallyExpanded,
        onExpansionChanged: onExpansionChanged,
        tilePadding: EdgeInsets.zero,
        childrenPadding: const EdgeInsets.only(bottom: Gap.xs),
        expandedCrossAxisAlignment: CrossAxisAlignment.stretch,
        shape: const Border(),
        collapsedShape: const Border(),
        title: Text(
          l10n.moreOptions,
          style: theme.textTheme.titleSmall?.copyWith(
            color: theme.colorScheme.primary,
          ),
        ),
        children: [
          const SizedBox(height: Gap.xs),
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0) const SizedBox(height: Gap.m),
            children[i],
          ],
        ],
      ),
    );
  }
}
