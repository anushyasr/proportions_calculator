import 'package:material_ui/material_ui.dart';

import '../../core/data/app_data.dart';
import '../../core/widgets/dismiss_keyboard.dart';
import '../../l10n/app_localizations.dart';

/// A yes/no dialog. [destructive] colours the action red.
Future<bool> confirm(
  BuildContext context, {
  required String title,
  required String body,
  required String action,
  bool destructive = false,
}) async {
  final l10n = AppLocalizations.of(context);
  dismissKeyboard();
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      scrollable: true,
      title: Text(title),
      content: Text(body),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: Text(l10n.actionCancel),
        ),
        TextButton(
          onPressed: () => Navigator.pop(ctx, true),
          style: destructive
              ? TextButton.styleFrom(
                  foregroundColor: Theme.of(ctx).colorScheme.error,
                )
              : null,
          child: Text(action),
        ),
      ],
    ),
  );
  return ok == true;
}

Future<void> confirmClearRecent(BuildContext context) async {
  final l10n = AppLocalizations.of(context);
  final history = AppDataScope.of(context).history;
  final ok = await confirm(
    context,
    title: l10n.historyClearTitle,
    body: l10n.historyClearBody,
    action: l10n.historyClearRecent,
    destructive: true,
  );
  if (ok) history.clearRecent();
}
