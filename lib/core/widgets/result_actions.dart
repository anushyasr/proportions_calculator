import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import 'dismiss_keyboard.dart';

/// What can be done with the result on screen. Provided by the tool page;
/// without it (gallery, a screen on its own) only Copy is offered.
class ResultActions extends InheritedWidget {
  const ResultActions({
    required this.isSaved,
    required this.onCopied,
    required this.onSave,
    required this.onShare,
    required super.child,
    super.key,
  });

  final bool isSaved;
  final VoidCallback onCopied;
  final VoidCallback onSave;
  final VoidCallback onShare;

  static ResultActions? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ResultActions>();

  @override
  bool updateShouldNotify(ResultActions old) => true;
}

/// Save and Share; as one overflow button when [collapsed].
class ResultActionButtons extends StatelessWidget {
  const ResultActionButtons({super.key, this.color, this.collapsed = false});

  final Color? color;
  final bool collapsed;

  @override
  Widget build(BuildContext context) {
    final actions = ResultActions.maybeOf(context);
    if (actions == null) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);
    final saveLabel = actions.isSaved
        ? l10n.actionRemoveSaved
        : l10n.actionSaveCalculation;
    final saveIcon = actions.isSaved ? Icons.bookmark : Icons.bookmark_outline;
    if (collapsed) {
      return PopupMenuButton<VoidCallback>(
        tooltip: l10n.actionMoreActions,
        iconColor: color,
        onOpened: dismissKeyboard,
        onSelected: (run) => run(),
        itemBuilder: (_) => [
          PopupMenuItem(value: actions.onSave, child: Text(saveLabel)),
          PopupMenuItem(value: actions.onShare, child: Text(l10n.actionShare)),
        ],
      );
    }
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          tooltip: saveLabel,
          color: color,
          isSelected: actions.isSaved,
          icon: Icon(saveIcon),
          onPressed: actions.onSave,
        ),
        IconButton(
          tooltip: l10n.actionShare,
          color: color,
          icon: const Icon(Icons.share_outlined),
          onPressed: actions.onShare,
        ),
      ],
    );
  }
}
