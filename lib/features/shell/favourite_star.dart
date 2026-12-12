import 'package:material_ui/material_ui.dart';

import '../../core/tools/favourites_controller.dart';
import '../../core/widgets/square_icon_button.dart';
import '../../l10n/app_localizations.dart';

/// App-bar star that adds or removes a tool from the favourites.
class FavouriteStar extends StatelessWidget {
  const FavouriteStar({required this.toolId, super.key});

  final String toolId;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final favourites = context.favourites;
    final isFav = favourites.isFavourite(toolId);
    final label = isFav ? l10n.favouriteRemove : l10n.favouriteAdd;
    return SquareIconButton(
      tooltip: label,
      isSelected: isFav,
      icon: Icons.star_outline,
      selectedIcon: Icons.star,
      onPressed: () => favourites.toggle(toolId),
    );
  }
}
