import 'package:material_ui/material_ui.dart';

import '../../core/data/app_data.dart';
import '../../core/data/history_controller.dart';
import '../../core/data/history_entry.dart';
import '../../core/layout/window_size.dart';
import '../../core/settings/settings_scope.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/tools/tool_registry.dart';
import '../../core/tools/tool_summary.dart';
import '../../core/widgets/choice_segment.dart';
import '../../core/widgets/square_icon_button.dart';
import '../../l10n/app_localizations.dart';
import '../shell/list_detail.dart';
import 'clear_recent.dart';
import 'history_row.dart';
import 'history_time.dart';
import 'save_sheet.dart';

enum _Tab { recent, saved }

enum _Action { save, rename, unsave, delete }

/// `/history`: recent and saved calculations. In the detail pane on an
/// expanded screen.
class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  static const double _maxWidth = 720;

  final _search = TextEditingController();
  _Tab? _picked;

  @override
  void initState() {
    super.initState();
    _search.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  HistoryController get _history => AppDataScope.of(context).history;

  void _delete(HistoryEntry entry) {
    final l10n = AppLocalizations.of(context);
    final history = _history;
    history.delete(entry.id);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(l10n.snackDeleted),
          persist: false,
          action: SnackBarAction(
            label: l10n.actionUndo,
            onPressed: () => history.restore(entry),
          ),
        ),
      );
  }

  Future<void> _run(_Action action, HistoryEntry entry, String title) async {
    final history = _history;
    switch (action) {
      case _Action.delete:
        _delete(entry);
      case _Action.unsave:
        history.unsave(entry.id);
      case _Action.save:
      case _Action.rename:
        final name = await showNameSheet(
          context,
          hint: title,
          initial: entry.name ?? '',
        );
        if (name == null || !mounted) return;
        if (action == _Action.rename) {
          history.rename(entry.id, name);
        } else if (!history.saveEntry(entry.id, name: name)) {
          showSaveLimit(context);
        }
    }
  }

  List<PopupMenuEntry<_Action>> _items(HistoryEntry entry) {
    final l10n = AppLocalizations.of(context);
    return [
      if (entry.saved) ...[
        PopupMenuItem(value: _Action.rename, child: Text(l10n.actionRename)),
        PopupMenuItem(
          value: _Action.unsave,
          child: Text(l10n.actionRemoveSaved),
        ),
      ] else
        PopupMenuItem(value: _Action.save, child: Text(l10n.actionSave)),
      PopupMenuItem(value: _Action.delete, child: Text(l10n.actionDelete)),
    ];
  }

  Future<void> _menu(BuildContext row, HistoryEntry entry, String title) async {
    final box = row.findRenderObject() as RenderBox;
    final overlay = Overlay.of(row).context.findRenderObject() as RenderBox;
    final at = box.localToGlobal(
      box.size.center(Offset.zero),
      ancestor: overlay,
    );
    final action = await showMenu<_Action>(
      context: context,
      position: RelativeRect.fromRect(
        at & Size.zero,
        Offset.zero & overlay.size,
      ),
      items: _items(entry),
    );
    if (action != null && mounted) await _run(action, entry, title);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final expanded = WindowSize.of(context) == WindowSize.expanded;
    final history = _history;
    final keep = context.settings.keepHistory;
    final page = Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        leadingWidth: expanded ? 0 : AppBarBackButton.leadingWidth,
        leading: expanded ? null : const AppBarBackButton(),
        titleSpacing: expanded ? Gap.l : Gap.s,
        title: Text(l10n.historyTitle),
        actionsPadding: const EdgeInsetsDirectional.only(end: Gap.l),
        actions: [
          SquareMenuButton<bool>(
            tooltip: l10n.actionMoreActions,
            onSelected: (_) => confirmClearRecent(context),
            itemBuilder: (_) => [
              PopupMenuItem(value: true, child: Text(l10n.historyClearRecent)),
            ],
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: _maxWidth),
            child: ListenableBuilder(
              listenable: history,
              // With history off there are only the saved ones.
              builder: (context, _) => _body(
                l10n,
                history,
                keep ? (_picked ?? _Tab.recent) : _Tab.saved,
                keep,
              ),
            ),
          ),
        ),
      ),
    );
    return expanded ? ListDetail(selectedId: null, detail: page) : page;
  }

  Widget _body(
    AppLocalizations l10n,
    HistoryController history,
    _Tab tab,
    bool keep,
  ) {
    final theme = Theme.of(context);
    final query = _search.text.trim().toLowerCase();
    final entries = tab == _Tab.recent ? history.recent : history.saved;
    final matches = <(HistoryEntry, ToolSummary)>[];
    for (final e in entries) {
      final s = summaryOf(context, e);
      if (s == null) continue;
      final text = [
        toolById(e.toolId)!.title(l10n),
        ?e.name,
        s.headline,
        s.detail,
      ].join('\n').toLowerCase();
      if (query.isEmpty || text.contains(query)) matches.add((e, s));
    }

    final children = <Widget>[];
    String? group;
    for (final (entry, summary) in matches) {
      if (tab == _Tab.recent) {
        final day = dayLabel(context, entry.createdAt, history.now);
        if (day != group) {
          group = day;
          children.add(
            Semantics(
              header: true,
              child: Padding(
                padding: const EdgeInsets.only(top: Gap.m, bottom: Gap.s),
                child: Text(
                  day,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ),
          );
        }
      }
      children.add(_row(entry, summary, tab, history.now));
    }

    if (matches.isEmpty) {
      final recent = tab == _Tab.recent;
      children.add(
        query.isNotEmpty
            ? _Empty(message: l10n.historyNoMatches(_search.text.trim()))
            : _Empty(
                message: recent
                    ? l10n.historyEmptyRecent
                    : l10n.historyEmptySaved,
                hint: recent
                    ? l10n.historyEmptyRecentHint
                    : l10n.historyEmptySavedHint,
              ),
      );
    }

    return ListView(
      padding: const EdgeInsets.all(Gap.l),
      children: [
        if (keep) ...[
          ChoiceSegment<_Tab>(
            selected: tab,
            onChanged: (v) => setState(() => _picked = v),
            options: [
              ChoiceOption(_Tab.recent, l10n.historyRecent),
              ChoiceOption(_Tab.saved, l10n.historySaved),
            ],
          ),
          const SizedBox(height: Gap.m),
        ],
        TextField(
          controller: _search,
          textInputAction: TextInputAction.search,
          decoration: InputDecoration(
            hintText: l10n.historySearchHint,
            prefixIcon: const Icon(Icons.search),
            suffixIcon: _search.text.isEmpty
                ? null
                : IconButton(
                    tooltip: l10n.actionClear,
                    icon: const Icon(Icons.cancel),
                    onPressed: _search.clear,
                  ),
          ),
        ),
        const SizedBox(height: Gap.s),
        ...children,
      ],
    );
  }

  Widget _row(HistoryEntry entry, ToolSummary summary, _Tab tab, DateTime now) {
    final l10n = AppLocalizations.of(context);
    final title = l10n.saveHint(
      toolById(entry.toolId)!.title(l10n),
      summary.headline,
    );
    return Padding(
      key: ValueKey('history-${entry.id}'),
      padding: const EdgeInsets.only(bottom: Gap.s),
      child: Dismissible(
        key: ValueKey('dismiss-${entry.id}'),
        onDismissed: (_) => _delete(entry),
        background: const _SwipeBackground(AlignmentDirectional.centerStart),
        secondaryBackground: const _SwipeBackground(
          AlignmentDirectional.centerEnd,
        ),
        child: Builder(
          builder: (row) => HistoryRow(
            entry: entry,
            summary: summary,
            time: tab == _Tab.recent
                ? timeLabel(context, entry.createdAt)
                : dayAndTime(context, entry.createdAt, now),
            onMenu: () => _menu(row, entry, title),
            menu: PopupMenuButton<_Action>(
              tooltip: l10n.actionMoreActions,
              itemBuilder: (_) => _items(entry),
              onSelected: (a) => _run(a, entry, title),
            ),
          ),
        ),
      ),
    );
  }
}

class _SwipeBackground extends StatelessWidget {
  const _SwipeBackground(this.alignment);

  final AlignmentGeometry alignment;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      alignment: alignment,
      padding: const EdgeInsets.symmetric(horizontal: Gap.l),
      decoration: BoxDecoration(
        color: scheme.errorContainer,
        borderRadius: BorderRadius.circular(Radii.card),
      ),
      child: Icon(Icons.delete_outline, color: scheme.onErrorContainer),
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty({required this.message, this.hint});

  final String message;
  final String? hint;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: Gap.x3),
      child: Column(
        children: [
          Icon(Icons.history, size: 40, color: muted),
          const SizedBox(height: Gap.m),
          Text(
            message,
            textAlign: TextAlign.center,
            style: theme.textTheme.titleSmall,
          ),
          if (hint != null) ...[
            const SizedBox(height: Gap.xs),
            Text(
              hint!,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(color: muted),
            ),
          ],
        ],
      ),
    );
  }
}
