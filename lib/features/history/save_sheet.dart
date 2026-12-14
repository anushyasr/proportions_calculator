import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/data/app_data.dart';
import '../../core/data/history_controller.dart';
import '../../core/data/history_entry.dart';
import '../../core/settings/settings_scope.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/tools/tool_definition.dart';
import '../../core/tools/tool_form.dart';
import '../../core/widgets/dismiss_keyboard.dart';
import '../../l10n/app_localizations.dart';

void showSnack(ScaffoldMessengerState messenger, String text) => messenger
  ..hideCurrentSnackBar()
  ..showSnackBar(SnackBar(content: Text(text)));

void showSaveLimit(BuildContext context) => showSnack(
  ScaffoldMessenger.of(context),
  AppLocalizations.of(context).saveLimit(HistoryController.maxSaved),
);

/// The hero's bookmark: saves the inputs, or offers to remove them.
Future<void> toggleSaved(
  BuildContext context,
  ToolDefinition tool,
  ToolForm form,
) async {
  final l10n = AppLocalizations.of(context);
  final history = AppDataScope.of(context).history;
  final messenger = ScaffoldMessenger.of(context);
  final json = form.toJson();
  dismissKeyboard();
  final existing = history.savedMatch(tool.id, json);
  if (existing != null) {
    final remove = await showModalBottomSheet<bool>(
      context: context,
      builder: (ctx) => SafeArea(
        child: ListTile(
          leading: const Icon(Icons.bookmark_remove_outlined),
          title: Text(l10n.actionRemoveSaved),
          onTap: () => Navigator.pop(ctx, true),
        ),
      ),
    );
    if (remove == true) history.unsave(existing.id);
    return;
  }
  if (history.saved.length >= HistoryController.maxSaved) {
    return showSaveLimit(context);
  }
  final summary = tool.summarise(form, l10n, context.numberFormat);
  if (summary == null) return;
  final name = await showNameSheet(
    context,
    hint: l10n.saveHint(tool.title(l10n), summary.headline),
    title: l10n.saveTitle,
  );
  if (name == null) return;
  if (history.save(tool.id, json, name: name)) {
    showSnack(messenger, l10n.snackSaved);
  }
}

/// A name field and Save. `null` when dismissed, '' for no name.
Future<String?> showNameSheet(
  BuildContext context, {
  required String hint,
  String initial = '',
  String? title,
}) => showModalBottomSheet<String>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  builder: (_) => _NameSheet(hint: hint, initial: initial, title: title),
);

class _NameSheet extends StatefulWidget {
  const _NameSheet({required this.hint, required this.initial, this.title});

  final String hint;
  final String initial;
  final String? title;

  @override
  State<_NameSheet> createState() => _NameSheetState();
}

class _NameSheetState extends State<_NameSheet> {
  late final _name = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _done() => Navigator.pop(context, _name.text);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        Gap.l,
        Gap.l,
        Gap.l,
        Gap.l + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (widget.title != null) ...[
            Semantics(
              header: true,
              child: Text(
                widget.title!,
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
            const SizedBox(height: Gap.l),
          ],
          TextField(
            controller: _name,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _done(),
            inputFormatters: [
              LengthLimitingTextInputFormatter(HistoryEntry.maxNameLength),
            ],
            decoration: InputDecoration(
              labelText: l10n.saveNameLabel,
              hintText: widget.hint,
              floatingLabelBehavior: FloatingLabelBehavior.always,
            ),
          ),
          const SizedBox(height: Gap.l),
          FilledButton(onPressed: _done, child: Text(l10n.actionSave)),
        ],
      ),
    );
  }
}
