import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/data/app_data.dart';
import '../../core/data/history_entry.dart';
import '../../core/settings/settings_scope.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/tools/tool_form.dart';
import '../../core/tools/tool_registry.dart';
import '../../core/tools/tool_summary.dart';
import '../../l10n/app_localizations.dart';
import '../shell/tool_item.dart';

/// The entry's summary with the current settings, or `null`.
ToolSummary? summaryOf(BuildContext context, HistoryEntry entry) {
  final tool = toolById(entry.toolId);
  if (tool == null) return null;
  return tool.summarise(
    tool.createForm(entry.form),
    AppLocalizations.of(context),
    context.numberFormat,
  );
}

/// Opens the entry's tool with its inputs, offering Undo if that replaced
/// other inputs.
void openEntry(BuildContext context, HistoryEntry entry) {
  final l10n = AppLocalizations.of(context);
  final sessions = AppDataScope.of(context).sessions;
  final messenger = ScaffoldMessenger.of(context);
  final tool = toolById(entry.toolId)!;
  final previous = sessions.formFor(tool.id);
  final next = tool.createForm(entry.form);
  final replaced =
      !previous.isDefault && !jsonEquals(previous.identity, next.identity);
  // The inputs being replaced stay findable after the Undo is gone.
  if (replaced) sessions.record(tool.id);
  sessions.replaceForm(tool.id, next);
  context.go('/tool/${tool.id}');
  messenger.hideCurrentSnackBar();
  if (!replaced) return;
  messenger.showSnackBar(
    SnackBar(
      content: Text(l10n.snackReplaced),
      persist: false,
      action: SnackBarAction(
        label: l10n.actionUndo,
        onPressed: () => sessions.replaceForm(tool.id, previous),
      ),
    ),
  );
}

/// One calculation: badge, name, headline, inputs and time.
class HistoryRow extends StatelessWidget {
  const HistoryRow({
    required this.entry,
    required this.summary,
    required this.time,
    super.key,
    this.onMenu,
    this.menu,
  });

  final HistoryEntry entry;
  final ToolSummary summary;
  final String time;

  /// Long press.
  final VoidCallback? onMenu;

  /// The overflow button at the end.
  final Widget? menu;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final tool = toolById(entry.toolId)!;
    final muted = theme.textTheme.labelMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    return Material(
      color: theme.colorScheme.surfaceContainerLowest,
      borderRadius: BorderRadius.circular(Radii.card),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => openEntry(context, entry),
        onLongPress: onMenu,
        child: Padding(
          padding: EdgeInsetsDirectional.fromSTEB(
            Gap.m,
            Gap.m,
            menu == null ? Gap.m : 0,
            Gap.m,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ToolBadge(tool: tool, size: 36),
              const SizedBox(width: Gap.m),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      entry.name ?? tool.title(l10n),
                      style: theme.textTheme.titleSmall,
                    ),
                    Text(
                      summary.headline,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                    Text(summary.detail, style: muted),
                    Text(time, style: muted),
                  ],
                ),
              ),
              ?menu,
            ],
          ),
        ),
      ),
    );
  }
}
