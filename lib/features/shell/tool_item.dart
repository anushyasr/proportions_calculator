import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_spacing.dart';
import '../../core/tools/favourites_controller.dart';
import '../../core/tools/tool_definition.dart';
import '../../l10n/app_localizations.dart';

/// Tool icon in a tonal rounded square.
class ToolIconTile extends StatelessWidget {
  const ToolIconTile({required this.icon, this.size = 48, super.key});

  final IconData icon;
  final double size;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: scheme.primaryContainer,
          borderRadius: BorderRadius.circular(size / 3.5),
        ),
        child: Icon(icon, size: size * 0.5, color: scheme.onPrimaryContainer),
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

/// Full-width card: icon, title, two-line description, chevron.
class ToolCard extends StatelessWidget {
  const ToolCard({required this.tool, required this.onOpen, super.key});

  final ToolDefinition tool;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: ToolInkWell(
        tool: tool,
        onTap: onOpen,
        borderRadius: BorderRadius.circular(Radii.card),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 72),
          child: Padding(
            padding: const EdgeInsets.all(Gap.l),
            child: Row(
              children: [
                ToolIconTile(icon: tool.icon),
                const SizedBox(width: Gap.l),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        tool.title(l10n),
                        style: theme.textTheme.titleMedium,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        tool.description(l10n),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: Gap.s),
                Icon(
                  Icons.chevron_right,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Small card for the horizontal favourites row.
class FavouriteCard extends StatelessWidget {
  const FavouriteCard({
    required this.tool,
    required this.onOpen,
    required this.width,
    required this.height,
    super.key,
  });

  final ToolDefinition tool;
  final VoidCallback onOpen;
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SizedBox(
      width: width,
      height: height,
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: ToolInkWell(
          tool: tool,
          onTap: onOpen,
          borderRadius: BorderRadius.circular(Radii.card),
          child: Padding(
            padding: const EdgeInsets.all(Gap.m),
            child: Row(
              children: [
                ToolIconTile(icon: tool.icon, size: 40),
                const SizedBox(width: Gap.m),
                Expanded(
                  child: Text(
                    tool.title(l10n),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Compact row for the list-detail pane; highlights the selected tool.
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
    final radius = BorderRadius.circular(Radii.input);
    return Semantics(
      selected: selected,
      child: Material(
        color: selected
            ? theme.colorScheme.primaryContainer
            : Colors.transparent,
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
                  ToolIconTile(icon: tool.icon, size: 36),
                  const SizedBox(width: Gap.m),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          tool.title(l10n),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodyLarge?.copyWith(
                            fontWeight: selected ? FontWeight.w600 : null,
                            color: selected
                                ? theme.colorScheme.onPrimaryContainer
                                : null,
                          ),
                        ),
                        Text(
                          tool.description(l10n),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: selected
                                ? theme.colorScheme.onPrimaryContainer
                                : theme.colorScheme.onSurfaceVariant,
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
