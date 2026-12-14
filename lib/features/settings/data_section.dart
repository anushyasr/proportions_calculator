import 'package:material_ui/material_ui.dart';

import '../../core/data/app_data.dart';
import '../../core/settings/settings_scope.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/tools/favourites_controller.dart';
import '../../core/widgets/section_card.dart';
import '../../l10n/app_localizations.dart';
import '../history/clear_recent.dart';

/// "Your data": what is remembered, and how to delete it.
class DataSection extends StatelessWidget {
  const DataSection({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final settings = context.settings;
    final theme = Theme.of(context);
    return SectionCard(
      title: l10n.dataTitle,
      padding: const EdgeInsets.symmetric(vertical: Gap.s),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SwitchListTile(
            title: Text(l10n.dataRemember),
            subtitle: Text(l10n.dataRememberHint),
            value: settings.rememberInputs,
            onChanged: (on) async {
              if (!on &&
                  !await confirm(
                    context,
                    title: l10n.dataRememberOffTitle,
                    body: l10n.dataRememberOffBody,
                    action: l10n.dataRememberOffAction,
                  )) {
                return;
              }
              await settings.setRememberInputs(on);
            },
          ),
          SwitchListTile(
            title: Text(l10n.dataKeepHistory),
            subtitle: Text(l10n.dataKeepHistoryHint),
            value: settings.keepHistory,
            onChanged: settings.setKeepHistory,
          ),
          ListTile(
            title: Text(l10n.dataClearRecent),
            onTap: () => confirmClearRecent(context),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: Gap.s),
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton(
                style: TextButton.styleFrom(
                  foregroundColor: theme.colorScheme.error,
                ),
                onPressed: () => _deleteAll(context),
                child: Text(l10n.dataDeleteAll),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(Gap.l, Gap.s, Gap.l, Gap.s),
            child: Text(
              l10n.dataOnDevice,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _deleteAll(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final data = AppDataScope.of(context);
    final settings = context.settings;
    final favourites = context.favourites;
    final ok = await confirm(
      context,
      title: l10n.dataDeleteAllTitle,
      body: l10n.dataDeleteAllBody,
      action: l10n.actionDelete,
      destructive: true,
    );
    if (!ok) return;
    // Inputs first: resetting the settings must not write them back.
    data.sessions.clearAll();
    await data.history.clearAll();
    await favourites.clear();
    await settings.resetAll();
  }
}
