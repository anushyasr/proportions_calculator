import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/tools/favourites_controller.dart';
import '../../core/tools/tool_definition.dart';
import '../../l10n/app_localizations.dart';

/// The tool icon in a rounded square tinted by its category.
class ToolBadge extends StatelessWidget {
  const ToolBadge({required this.tool, this.size = 42, super.key});

  final ToolDefinition tool;
  final double size;

  @override
  Widget build(BuildContext context) {
    final tint = context.appColors.tint(tool.category);
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: tint.badge,
          borderRadius: BorderRadius.circular(Radii.iconButton),
        ),
        child: Icon(tool.icon, size: size * 0.5, color: tint.onBadge),
      ),
    );
  }
}

/// An [InkWell] that opens the tool on tap and a favourites menu on long
/// press.
class ToolInkWell extends StatefulWidget {
  const ToolInkWell({
    required this.tool,
    required this.onTap,
    required this.borderRadius,
    required this.child,
    super.key,
  });

  final ToolDefinition tool;
  final VoidCallback onTap;
  final BorderRadius borderRadius;
  final Widget child;

  @override
  State<ToolInkWell> createState() => _ToolInkWellState();
}

class _ToolInkWellState extends State<ToolInkWell> {
  Offset? _lastTap;

  Future<void> _menu() async {
    final box = context.findRenderObject() as RenderBox;
    final at = _lastTap ?? box.localToGlobal(box.size.center(Offset.zero));
    final l10n = AppLocalizations.of(context);
    final favourites = context.favourites;
    final overlay = Overlay.of(context).context.findRenderObject() as RenderBox;
    final isFav = favourites.isFavourite(widget.tool.id);
    final choice = await showMenu<bool>(
      context: context,
      position: RelativeRect.fromRect(
        Rect.fromLTWH(at.dx, at.dy, 0, 0),
        Offset.zero & overlay.size,
      ),
      items: [
        PopupMenuItem<bool>(
          value: true,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(isFav ? Icons.star : Icons.star_outline),
              const SizedBox(width: Gap.m),
              Flexible(
                child: Text(isFav ? l10n.favouriteRemove : l10n.favouriteAdd),
              ),
            ],
          ),
        ),
      ],
    );
    if (choice == true) await favourites.toggle(widget.tool.id);
  }

  @override
  Widget build(BuildContext context) => InkWell(
    borderRadius: widget.borderRadius,
    onTap: widget.onTap,
    onTapDown: (d) => _lastTap = d.globalPosition,
    onLongPress: _menu,
    child: widget.child,
  );
}

/// A pastel tool tile for the home grid: badge, title and description on a
/// card tinted by the tool's category. Grows with the text size.
class ToolTile extends StatelessWidget {
  const ToolTile({required this.tool, required this.onOpen, super.key});

  static const double minHeight = 150;

  final ToolDefinition tool;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final tint = context.appColors.tint(tool.category);
    final pinned = context.favourites.isFavourite(tool.id);
    return Material(
      color: tint.tile,
      borderRadius: BorderRadius.circular(Radii.tile),
      clipBehavior: Clip.antiAlias,
      child: ToolInkWell(
        tool: tool,
        onTap: onOpen,
        borderRadius: BorderRadius.circular(Radii.tile),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: minHeight),
          child: IntrinsicHeight(
            child: Padding(
              padding: const EdgeInsets.all(Gap.l),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      ToolBadge(tool: tool),
                      const Spacer(),
                      // Decorative: the star toggles from the tool page or
                      // the long-press menu.
                      if (pinned)
                        ExcludeSemantics(
                          child: Icon(
                            Icons.star,
                            size: 22,
                            color: theme.colorScheme.onSurface,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: Gap.m),
                  const Expanded(child: SizedBox.shrink()),
                  Text(tool.title(l10n), style: theme.textTheme.titleMedium),
                  const SizedBox(height: 2),
                  Text(
                    tool.description(l10n),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: tint.onTileMuted,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Compact row for the list-detail pane; the selected tool gets a
/// `primaryContainer` pill.
class ToolRow extends StatelessWidget {
  const ToolRow({
    required this.tool,
    required this.onOpen,
    required this.selected,
    super.key,
  });

  final ToolDefinition tool;
  final VoidCallback onOpen;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final radius = BorderRadius.circular(Radii.pill);
    final scheme = theme.colorScheme;
    return Semantics(
      selected: selected,
      child: Material(
        color: selected ? scheme.primaryContainer : Colors.transparent,
        borderRadius: radius,
        clipBehavior: Clip.antiAlias,
        child: ToolInkWell(
          tool: tool,
          onTap: onOpen,
          borderRadius: radius,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: minTouchTarget),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: Gap.m,
                vertical: Gap.s,
              ),
              child: Row(
                children: [
                  ToolBadge(tool: tool, size: 36),
                  const SizedBox(width: Gap.m),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          tool.title(l10n),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleSmall?.copyWith(
                            color: selected ? scheme.onPrimaryContainer : null,
                          ),
                        ),
                        Text(
                          tool.description(l10n),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: selected
                                ? scheme.onPrimaryContainer
                                : scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
