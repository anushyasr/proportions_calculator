import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../core/layout/window_size.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/tools/favourites_controller.dart';
import '../../core/tools/tool_category.dart';
import '../../core/tools/tool_definition.dart';
import '../../core/tools/tool_registry.dart';
import '../../core/widgets/empty_state.dart';
import '../../l10n/app_localizations.dart';
import '../history/home_recent.dart';
import 'tool_item.dart';

enum ToolListStyle {
  /// A grid of tinted tiles (2 columns on phones, 3 on small tablets): home.
  cards,

  /// Compact rows: the list pane of the list-detail layout.
  rows,
}

/// Search, category chips, pinned tools and the categories. Shared by the
/// home screen and the list pane of the expanded layout.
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

  /// Slivers above the search field (the large header, or the pane header).
  final List<Widget> headerSlivers;

  @override
  State<ToolBrowser> createState() => _ToolBrowserState();
}

class _ToolBrowserState extends State<ToolBrowser> {
  static const double _maxContentWidth = 1040;

  final _search = TextEditingController();
  String _query = '';

  /// The selected filter chip; `null` is "All".
  ToolCategory? _category;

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

  Widget _item(ToolDefinition t) {
    void open() => widget.onOpen(t.id);
    return widget.style == ToolListStyle.rows
        ? ToolRow(tool: t, onOpen: open, selected: t.id == widget.selectedId)
        : ToolTile(key: ValueKey('tile-${t.id}'), tool: t, onOpen: open);
  }

  /// Tiles in [columns] columns of equal-height rows, or plain rows.
  Widget _grid(List<ToolDefinition> tools, int columns) {
    if (widget.style == ToolListStyle.rows) {
      return Column(
        children: [
          for (var i = 0; i < tools.length; i++) ...[
            if (i > 0) const SizedBox(height: 2),
            _item(tools[i]),
          ],
        ],
      );
    }
    return Column(
      children: [
        for (var i = 0; i < tools.length; i += columns) ...[
          if (i > 0) const SizedBox(height: Gap.m),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var j = 0; j < columns; j++) ...[
                  if (j > 0) const SizedBox(width: Gap.m),
                  Expanded(
                    child: i + j < tools.length
                        ? _item(tools[i + j])
                        : const SizedBox.shrink(),
                  ),
                ],
              ],
            ),
          ),
        ],
      ],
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
                style: theme.textTheme.labelMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _chips(AppLocalizations l10n) {
    final scheme = Theme.of(context).colorScheme;
    final labelStyle = Theme.of(context).textTheme.labelLarge;
    Widget chip(String label, ToolCategory? value) {
      final on = _category == value;
      return ChoiceChip(
        label: Text(label),
        selected: on,
        showCheckmark: false,
        labelStyle: labelStyle?.copyWith(
          color: on ? scheme.onPrimary : scheme.onSurface,
        ),
        onSelected: (_) => setState(() => _category = value),
      );
    }

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          chip(l10n.categoryAll, null),
          for (final c in usedCategories) ...[
            const SizedBox(width: Gap.s),
            chip(c.title(l10n), c),
          ],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final favourites = context.favourites;
    final query = _query.trim().toLowerCase();
    final searching = query.isNotEmpty;
    // Searching ignores the chip.
    final filter = searching ? null : _category;
    final matching = [
      for (final t in toolRegistry)
        if (t.matches(l10n, query) && (filter == null || t.category == filter))
          t,
    ];
    final favTools = searching
        ? const <ToolDefinition>[]
        : [for (final id in favourites.ids) ?toolById(id)];

    return LayoutBuilder(
      builder: (context, c) {
        final inset = MediaQuery.paddingOf(context);
        final isCards = widget.style == ToolListStyle.cards;
        // One column fewer at large text, so names do not break mid-word.
        final large = MediaQuery.textScalerOf(context).scale(1) > 1.3;
        final columns =
            (isCards && WindowSize.fromWidth(c.maxWidth) != WindowSize.compact
                ? 3
                : 2) -
            (large ? 1 : 0);
        final side = isCards ? (c.maxWidth - _maxContentWidth) / 2 : 0.0;
        final left = math.max(Gap.l + inset.left, side);
        final right = math.max(Gap.l + inset.right, side);
        EdgeInsets pad([double top = 0, double bottom = 0]) =>
            EdgeInsets.fromLTRB(left, top, right, bottom);
        // Headers over groups when the list is not narrowed to one chip.
        final showHeaders = filter == null;

        return CustomScrollView(
          slivers: [
            ...widget.headerSlivers,
            SliverPadding(
              padding: pad(Gap.s, Gap.s),
              sliver: SliverToBoxAdapter(child: _searchField(l10n)),
            ),
            SliverPadding(
              padding: pad(Gap.xs),
              sliver: SliverToBoxAdapter(child: _chips(l10n)),
            ),
            if (isCards && !searching)
              SliverPadding(
                padding: pad(),
                sliver: const SliverToBoxAdapter(child: HomeRecent()),
              ),
            if (favTools.isNotEmpty)
              SliverPadding(
                padding: pad(),
                sliver: SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _header(l10n.favouritesTitle, icon: Icons.star_outline),
                      _grid(favTools, columns),
                    ],
                  ),
                ),
              ),
            for (final cat in usedCategories)
              if (matching.any((t) => t.category == cat))
                SliverPadding(
                  padding: pad(showHeaders ? 0 : Gap.l),
                  sliver: SliverToBoxAdapter(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (showHeaders) _header(cat.title(l10n)),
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

  Widget _searchField(AppLocalizations l10n) {
    final scheme = Theme.of(context).colorScheme;
    OutlineInputBorder none() => OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: BorderSide.none,
    );
    return TextField(
      controller: _search,
      textInputAction: TextInputAction.search,
      decoration: InputDecoration(
        hintText: l10n.searchHint,
        filled: true,
        fillColor: scheme.surfaceContainerLowest,
        contentPadding: const EdgeInsets.symmetric(vertical: 13),
        prefixIcon: const Icon(Icons.search),
        border: none(),
        enabledBorder: none(),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: scheme.primary, width: 2),
        ),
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
}
