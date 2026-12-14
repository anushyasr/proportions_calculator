import 'package:material_ui/material_ui.dart';

import '../theme/app_spacing.dart';
import '../theme/app_theme.dart';
import 'dismiss_keyboard.dart';

/// The app-bar icon button: a 44 dp rounded square on the card colour. The
/// touch target stays 48 dp.
class SquareIconButton extends StatelessWidget {
  const SquareIconButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    super.key,
    this.selectedIcon,
    this.isSelected,
    this.color,
  });

  static const double size = 44;

  final IconData icon;
  final IconData? selectedIcon;
  final bool? isSelected;
  final String tooltip;
  final VoidCallback? onPressed;

  /// Icon colour; defaults to `onSurface`.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Center(
      widthFactor: 1,
      child: SizedBox.square(
        dimension: minTouchTarget,
        child: Center(
          child: IconButton(
            tooltip: tooltip,
            isSelected: isSelected,
            icon: Icon(icon),
            selectedIcon: selectedIcon == null ? null : Icon(selectedIcon),
            onPressed: onPressed,
            style: IconButton.styleFrom(
              fixedSize: const Size.square(size),
              minimumSize: const Size.square(size),
              padding: EdgeInsets.zero,
              tapTargetSize: MaterialTapTargetSize.padded,
              backgroundColor: AppTheme.chipBackground(scheme),
              foregroundColor: color ?? scheme.onSurface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(Radii.iconButton),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A [SquareIconButton]-styled "more" button that opens a menu.
class SquareMenuButton<T> extends StatelessWidget {
  const SquareMenuButton({
    required this.tooltip,
    required this.itemBuilder,
    required this.onSelected,
    super.key,
  });

  final String tooltip;
  final PopupMenuItemBuilder<T> itemBuilder;
  final PopupMenuItemSelected<T> onSelected;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Center(
      widthFactor: 1,
      child: SizedBox.square(
        dimension: minTouchTarget,
        child: Center(
          child: PopupMenuButton<T>(
            tooltip: tooltip,
            icon: const Icon(Icons.more_vert),
            itemBuilder: itemBuilder,
            onSelected: onSelected,
            onOpened: dismissKeyboard,
            style: IconButton.styleFrom(
              fixedSize: const Size.square(SquareIconButton.size),
              minimumSize: const Size.square(SquareIconButton.size),
              padding: EdgeInsets.zero,
              tapTargetSize: MaterialTapTargetSize.padded,
              backgroundColor: AppTheme.chipBackground(scheme),
              foregroundColor: scheme.onSurface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(Radii.iconButton),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The back button for an app bar: pass it as `leading` with
/// `leadingWidth: AppBarBackButton.leadingWidth`.
class AppBarBackButton extends StatelessWidget {
  const AppBarBackButton({super.key});

  static const double leadingWidth = Gap.l + minTouchTarget;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsetsDirectional.only(start: Gap.l),
    child: SquareIconButton(
      tooltip: MaterialLocalizations.of(context).backButtonTooltip,
      icon: Icons.arrow_back,
      onPressed: () => Navigator.maybePop(context),
    ),
  );
}
