import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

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

  @override
  Widget build(BuildContext context) {
    final tool = toolById(widget.toolId);
    if (tool == null) return const SizedBox.shrink();
    final expanded = WindowSize.of(context) == WindowSize.expanded;
    final key = _bodyKeys.putIfAbsent(tool.id, () => GlobalKey());

    final page = _ToolScaffold(
      tool: tool,
      showBack: !expanded,
      body: _ToolBody(tool: tool, bodyKey: key),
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
    required this.showBack,
    required this.body,
  });

  final ToolDefinition tool;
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

  @override
  Widget build(BuildContext context) {
    final tool = widget.tool;
    final showBack = widget.showBack;
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        leadingWidth: showBack ? AppBarBackButton.leadingWidth : 0,
        leading: showBack ? const AppBarBackButton() : null,
        titleSpacing: showBack ? Gap.s : Gap.l,
        title: Text(tool.title(l10n)),
        actionsPadding: const EdgeInsetsDirectional.only(end: Gap.l),
        actions: [
          FavouriteStar(toolId: tool.id),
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

class _ToolBody extends StatelessWidget {
  const _ToolBody({required this.tool, required this.bodyKey});

  final ToolDefinition tool;
  final GlobalKey bodyKey;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: tool.maxBodyWidth),
          child: KeyedSubtree(
            key: bodyKey,
            child: Builder(builder: tool.builder),
          ),
        ),
      ),
    );
  }
}
