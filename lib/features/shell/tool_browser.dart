import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../core/layout/window_size.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/tools/favourites_controller.dart';
import '../../core/tools/tool_definition.dart';
import '../../core/tools/tool_registry.dart';
import '../../core/widgets/empty_state.dart';
import '../../l10n/app_localizations.dart';
import 'tool_item.dart';

enum ToolListStyle {
  /// Cards (1 or 2 columns): home on phones and small tablets.
  cards,

  /// Compact rows: the list pane of the list-detail layout.
  rows,
}

/// Search, favourites and the categories. Shared by the home screen and the
/// list pane of the expanded layout.
class ToolBrowser extends StatefulWidget {
  const ToolBrowser({
    required this.style,
    required this.onOpen,
    super.key,
    this.selectedId,
    this.headerSlivers = const [],
  });

  final ToolListStyle style;
  final ValueChanged<String> onOpen;
  final String? selectedId;

  /// Slivers above the search field (the large app bar, or the pane header).
  final List<Widget> headerSlivers;

  @override
  State<ToolBrowser> createState() => _ToolBrowserState();
}

class _ToolBrowserState extends State<ToolBrowser> {
  static const double _maxContentWidth = 1040;

  final _search = TextEditingController();
  String _query = '';

  @override
  void initState() {
    super.initState();
    _search.addListener(() {
      if (_search.text != _query) setState(() => _query = _search.text);
    });
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Widget _item(ToolDefinition t, {required int columns}) {
    void open() => widget.onOpen(t.id);
    return widget.style == ToolListStyle.rows
        ? ToolRow(tool: t, onOpen: open, selected: t.id == widget.selectedId)
        : ToolCard(tool: t, onOpen: open);
  }

  /// 1 or 2 columns of equal-height cards.
  Widget _grid(List<ToolDefinition> tools, int columns) {
    if (widget.style == ToolListStyle.rows || columns == 1) {
      return Column(
        children: [
          for (var i = 0; i < tools.length; i++) ...[
            if (i > 0)
              SizedBox(height: widget.style == ToolListStyle.rows ? 2 : Gap.m),
            _item(tools[i], columns: columns),
          ],
        ],
      );
    }
    return Column(
      children: [
        for (var i = 0; i < tools.length; i += 2) ...[
          if (i > 0) const SizedBox(height: Gap.m),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: _item(tools[i], columns: columns)),
                const SizedBox(width: Gap.m),
                Expanded(
                  child: i + 1 < tools.length
                      ? _item(tools[i + 1], columns: columns)
                      : const SizedBox.shrink(),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _favourites(List<ToolDefinition> tools) {
    if (widget.style == ToolListStyle.rows) return _grid(tools, 1);
    final scale = MediaQuery.textScalerOf(context);
    final height = math.max(64.0, scale.scale(20) * 2 + 24 + 4);
    final width = 176 * math.min(scale.scale(1), 1.5).toDouble();
    return SizedBox(
      height: height,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: tools.length,
        separatorBuilder: (_, _) => const SizedBox(width: Gap.m),
        itemBuilder: (_, i) => FavouriteCard(
          tool: tools[i],
          width: width,
          height: height,
          onOpen: () => widget.onOpen(tools[i].id),
        ),
      ),
    );
  }

  Widget _header(String title, {IconData? icon}) {
    final theme = Theme.of(context);
    return Semantics(
      header: true,
      child: Padding(
        padding: const EdgeInsets.only(top: Gap.l, bottom: Gap.s),
        child: Row(
          children: [
            if (icon != null) ...[
              Icon(icon, size: 18, color: theme.colorScheme.onSurfaceVariant),
              const SizedBox(width: Gap.s),
            ],
            Expanded(
              child: Text(
                title,
                style: theme.textTheme.titleSmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final favourites = context.favourites;
    final query = _query.trim().toLowerCase();
    final matching = [
      for (final t in toolRegistry)
        if (t.matches(l10n, query)) t,
    ];
    final favTools = query.isEmpty
        ? [for (final id in favourites.ids) ?toolById(id)]
        : const <ToolDefinition>[];

    return LayoutBuilder(
      builder: (context, c) {
        final inset = MediaQuery.paddingOf(context);
        final isCards = widget.style == ToolListStyle.cards;
        final columns =
            isCards && WindowSize.fromWidth(c.maxWidth) != WindowSize.compact
            ? 2
            : 1;
        final side = isCards ? (c.maxWidth - _maxContentWidth) / 2 : 0.0;
        final left = math.max(Gap.l + inset.left, side);
        final right = math.max(Gap.l + inset.right, side);
        EdgeInsets pad([double top = 0, double bottom = 0]) =>
            EdgeInsets.fromLTRB(left, top, right, bottom);

        return CustomScrollView(
          slivers: [
            ...widget.headerSlivers,
            SliverPadding(
              padding: pad(Gap.s, Gap.s),
              sliver: SliverToBoxAdapter(child: _searchField(l10n)),
            ),
            if (favTools.isNotEmpty)
              SliverPadding(
                padding: pad(),
                sliver: SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _header(l10n.favouritesTitle, icon: Icons.star_outline),
                      _favourites(favTools),
                    ],
                  ),
                ),
              ),
            for (final cat in usedCategories)
              if (matching.any((t) => t.category == cat))
                SliverPadding(
                  padding: pad(),
                  sliver: SliverToBoxAdapter(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _header(cat.title(l10n), icon: cat.icon),
                        _grid([
                          for (final t in matching)
                            if (t.category == cat) t,
                        ], columns),
                      ],
                    ),
                  ),
                ),
            if (matching.isEmpty)
              SliverPadding(
                padding: pad(Gap.x3),
                sliver: SliverToBoxAdapter(
                  child: EmptyState(
                    icon: Icons.search_off,
                    message: l10n.searchNoMatches(_query.trim()),
                  ),
                ),
              ),
            SliverToBoxAdapter(child: SizedBox(height: inset.bottom + Gap.x3)),
          ],
        );
      },
    );
  }

  Widget _searchField(AppLocalizations l10n) => TextField(
    controller: _search,
    textInputAction: TextInputAction.search,
    decoration: InputDecoration(
      hintText: l10n.searchHint,
      prefixIcon: const Icon(Icons.search),
      suffixIcon: _query.isEmpty
          ? null
          : IconButton(
              tooltip: l10n.actionClear,
              icon: const Icon(Icons.cancel),
              onPressed: _search.clear,
            ),
    ),
  );
}
