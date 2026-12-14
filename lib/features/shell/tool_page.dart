import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/data/app_data.dart';
import '../../core/settings/settings_scope.dart';
import '../../core/tools/tool_form.dart';
import '../../core/widgets/dismiss_keyboard.dart';
import '../../core/widgets/result_actions.dart';
import '../history/save_sheet.dart';

import '../../core/layout/window_size.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/tools/tool_definition.dart';
import '../../core/widgets/square_icon_button.dart';
import '../../core/tools/tool_registry.dart';
import '../../l10n/app_localizations.dart';
import 'favourite_star.dart';
import 'list_detail.dart';

/// `/tool/:id`: one tool, as a page (phone, small tablet) or as the right
/// pane of the list-detail layout (expanded).
///
/// **State across layout changes.** The tool's body sits under a
/// [GlobalKey] owned by this page's state. When the window crosses a
/// breakpoint the same page rebuilds with a different layout and the body
/// is moved (not rebuilt), so whatever the user typed survives rotation and
/// resizing. The key belongs to the page, not to the app, so two pages can
/// never claim the same key (for example while a popped page is still
/// animating away).
class ToolPage extends StatefulWidget {
  const ToolPage({required this.toolId, super.key});

  final String toolId;

  @override
  State<ToolPage> createState() => _ToolPageState();
}

class _ToolPageState extends State<ToolPage> {
  final Map<String, GlobalKey> _bodyKeys = {};
  AppData? _data;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _data = AppDataScope.of(context);
    _data!.sessions.activeToolId = widget.toolId;
  }

  @override
  void didUpdateWidget(ToolPage old) {
    super.didUpdateWidget(old);
    if (old.toolId == widget.toolId) return;
    // Another tool was picked in the list pane: the old one is left.
    _data!.sessions
      ..record(old.toolId, defer: true)
      ..activeToolId = widget.toolId;
  }

  @override
  void dispose() {
    final sessions = _data?.sessions;
    if (sessions != null) {
      sessions.record(widget.toolId, defer: true);
      if (sessions.activeToolId == widget.toolId) sessions.activeToolId = null;
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tool = toolById(widget.toolId);
    if (tool == null) return const SizedBox.shrink();
    final expanded = WindowSize.of(context) == WindowSize.expanded;
    final key = _bodyKeys.putIfAbsent(tool.id, () => GlobalKey());

    final data = _data!;
    final page = ListenableBuilder(
      listenable: data.sessions,
      builder: (context, _) {
        final form = data.sessions.formFor(tool.id);
        return _ToolScaffold(
          tool: tool,
          form: form,
          showBack: !expanded,
          body: _ToolBody(tool: tool, form: form, bodyKey: key),
        );
      },
    );
    return PopScope(
      // In list-detail the list is always visible, so "back" leaves the app.
      canPop: !expanded,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) SystemNavigator.pop();
      },
      child: expanded ? ListDetail(selectedId: tool.id, detail: page) : page,
    );
  }
}

class _ToolScaffold extends StatefulWidget {
  const _ToolScaffold({
    required this.tool,
    required this.form,
    required this.showBack,
    required this.body,
  });

  final ToolDefinition tool;
  final ToolForm form;
  final bool showBack;
  final Widget body;

  @override
  State<_ToolScaffold> createState() => _ToolScaffoldState();
}

class _ToolScaffoldState extends State<_ToolScaffold> {
  bool _scrolled = false;

  bool _onScroll(ScrollNotification n) {
    if (n.metrics.axis != Axis.vertical) return false;
    final scrolled = n.metrics.pixels > 0;
    if (scrolled != _scrolled) setState(() => _scrolled = scrolled);
    return false;
  }

  /// Above this text scale a title that does not fit beside the buttons gets
  /// its own line(s) under the toolbar, instead of shrinking.
  static const double _moveTitleFrom = 1.3;

  /// The height the title needs under a toolbar [width] wide, or `null` when
  /// it stays in the toolbar.
  double? _titleBelow(BuildContext context, double width, String title) {
    final scaler = MediaQuery.textScalerOf(context);
    if (scaler.scale(1) <= _moveTitleFrom) return null;
    final theme = Theme.of(context);
    TextPainter painter(TextScaler scaler, double maxWidth) => TextPainter(
      text: TextSpan(
        text: title,
        style: theme.appBarTheme.titleTextStyle ?? theme.textTheme.titleLarge,
      ),
      textDirection: Directionality.of(context),
      textScaler: scaler,
      maxLines: 2,
    )..layout(maxWidth: maxWidth);

    // Back, the two or three buttons and their spacing.
    final buttons = widget.showBack
        ? AppBarBackButton.leadingWidth +
              Gap.s +
              3 * minTouchTarget +
              2 * Gap.xs +
              Gap.l
        : Gap.l + 2 * minTouchTarget + Gap.xs + Gap.l;
    // The app bar itself caps its title at 1.34.
    final inline = painter(scaler.clamp(maxScaleFactor: 1.34), double.infinity);
    final fits = inline.width <= width - buttons;
    inline.dispose();
    if (fits) return null;
    final below = painter(
      scaler.clamp(maxScaleFactor: _maxTitleScale),
      width - Gap.l * 2,
    );
    final height = below.height + Gap.s;
    below.dispose();
    return height;
  }

  static const double _maxTitleScale = 1.6;

  @override
  Widget build(BuildContext context) =>
      LayoutBuilder(builder: (context, c) => _scaffold(context, c.maxWidth));

  Widget _scaffold(BuildContext context, double width) {
    final tool = widget.tool;
    final showBack = widget.showBack;
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final titleHeight = _titleBelow(context, width, tool.title(l10n));
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        leadingWidth: showBack ? AppBarBackButton.leadingWidth : 0,
        leading: showBack ? const AppBarBackButton() : null,
        titleSpacing: showBack ? Gap.s : Gap.l,
        // Shrinks, not truncates: three buttons leave little room on a phone.
        title: titleHeight != null
            ? null
            : FittedBox(
                fit: BoxFit.scaleDown,
                alignment: AlignmentDirectional.centerStart,
                child: Text(tool.title(l10n)),
              ),
        bottom: titleHeight == null
            ? null
            : PreferredSize(
                preferredSize: Size.fromHeight(titleHeight),
                child: Container(
                  height: titleHeight,
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(horizontal: Gap.l),
                  child: MediaQuery.withClampedTextScaling(
                    maxScaleFactor: _maxTitleScale,
                    child: Semantics(
                      header: true,
                      child: Text(
                        tool.title(l10n),
                        maxLines: 2,
                        style:
                            theme.appBarTheme.titleTextStyle ??
                            theme.textTheme.titleLarge,
                      ),
                    ),
                  ),
                ),
              ),
        actionsPadding: const EdgeInsetsDirectional.only(end: Gap.l),
        actions: [
          FavouriteStar(toolId: tool.id),
          const SizedBox(width: Gap.xs),
          _Overflow(tool: tool, form: widget.form),
          // In list-detail the list pane has the settings button.
          if (showBack) ...[
            const SizedBox(width: Gap.xs),
            SquareIconButton(
              tooltip: l10n.settingsTitle,
              icon: Icons.settings_outlined,
              onPressed: () => context.push('/settings'),
            ),
          ],
        ],
        // Scrolling changes no colour: just a thin divider.
        shape: Border(
          bottom: BorderSide(
            color: _scrolled ? theme.colorScheme.outline : Colors.transparent,
          ),
        ),
      ),
      body: NotificationListener<ScrollNotification>(
        onNotification: _onScroll,
        child: widget.body,
      ),
    );
  }
}

/// Copy summary, in the app bar.
class _Overflow extends StatelessWidget {
  const _Overflow({required this.tool, required this.form});

  final ToolDefinition tool;
  final ToolForm form;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final format = context.numberFormat;
    final data = AppDataScope.of(context);
    return SquareMenuButton<String>(
      tooltip: l10n.actionMoreActions,
      onSelected: (text) async {
        final messenger = ScaffoldMessenger.of(context);
        data.sessions.record(tool.id);
        await Clipboard.setData(ClipboardData(text: text));
        messenger
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(l10n.actionCopied)));
      },
      itemBuilder: (context) {
        final summary = tool.summarise(form, l10n, format);
        return [
          PopupMenuItem(
            value: summary?.shareText,
            enabled: summary != null,
            child: Text(l10n.actionCopySummary),
          ),
        ];
      },
    );
  }
}

class _ToolBody extends StatelessWidget {
  const _ToolBody({
    required this.tool,
    required this.form,
    required this.bodyKey,
  });

  final ToolDefinition tool;
  final ToolForm form;
  final GlobalKey bodyKey;

  @override
  Widget build(BuildContext context) {
    final data = AppDataScope.of(context);
    return SafeArea(
      top: false,
      child: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: tool.maxBodyWidth),
          child: KeyedSubtree(
            key: bodyKey,
            child: ListenableBuilder(
              listenable: Listenable.merge([form, data.history]),
              builder: (context, child) => ResultActions(
                isSaved:
                    data.history.savedMatch(tool.id, form.toJson()) != null,
                onCopied: () => data.sessions.record(tool.id),
                onSave: () => toggleSaved(context, tool, form),
                onShare: () => _share(context, data),
                child: child!,
              ),
              // A replaced form starts the screen afresh.
              child: KeyedSubtree(
                key: ObjectKey(form),
                child: tool.builder(form),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _share(BuildContext context, AppData data) async {
    final summary = tool.summarise(
      form,
      AppLocalizations.of(context),
      context.numberFormat,
    );
    if (summary == null) return;
    dismissKeyboard();
    data.sessions.record(tool.id);
    await data.share(summary.shareText);
  }
}
