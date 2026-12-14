import 'dart:math' as math;

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/app_info.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/widgets/square_icon_button.dart';
import '../../l10n/app_localizations.dart';

/// The home header: a large headline with the settings button that scrolls
/// away and collapses into a normal app bar showing the app name.
class HomeHeader extends StatelessWidget {
  const HomeHeader({super.key});

  /// History and settings.
  static const double _actionsWidth = minTouchTarget * 2 + Gap.xs;

  /// The headline is already large; beyond this it would fill the screen.
  static const double _maxHeadlineScale = 1.5;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final top = MediaQuery.paddingOf(context).top;
    final scaler = MediaQuery.textScalerOf(context)
        .clamp(maxScaleFactor: _maxHeadlineScale);
    final style = theme.textTheme.headlineMedium!;

    // Room for every line of the headline beside the settings button.
    final textWidth =
        MediaQuery.sizeOf(context).width -
        Gap.l * 2 -
        _actionsWidth -
        Gap.s -
        MediaQuery.paddingOf(context).horizontal;
    final painter = TextPainter(
      text: TextSpan(text: l10n.homeHeadline, style: style),
      textDirection: Directionality.of(context),
      textScaler: scaler,
    )..layout(maxWidth: math.max(textWidth, 100));
    // Always taller than the collapsed bar: on a wide screen the headline is
    // one line (about 52 dp), which used to equal the collapsed height and
    // left the header looking collapsed at the top of the list.
    final expanded = math.max(kToolbarHeight + Gap.l, painter.height + Gap.l);
    painter.dispose();

    return SliverAppBar(
      pinned: true,
      automaticallyImplyLeading: false,
      expandedHeight: expanded,
      collapsedHeight: kToolbarHeight,
      backgroundColor: theme.colorScheme.surface,
      scrolledUnderElevation: 0,
      shape: const Border(),
      actionsPadding: const EdgeInsetsDirectional.only(end: Gap.l),
      actions: [
        SquareIconButton(
          tooltip: l10n.historyTitle,
          icon: Icons.history,
          onPressed: () => context.push('/history'),
        ),
        const SizedBox(width: Gap.xs),
        SquareIconButton(
          tooltip: l10n.settingsTitle,
          icon: Icons.settings_outlined,
          onPressed: () => context.push('/settings'),
        ),
      ],
      flexibleSpace: LayoutBuilder(
        builder: (context, c) {
          final min = kToolbarHeight + top;
          final max = expanded + top;
          final t = max <= min
              ? 0.0
              : (1 - (c.maxHeight - min) / (max - min)).clamp(0.0, 1.0);
          return Stack(
            children: [
              PositionedDirectional(
                start: Gap.l,
                end: Gap.l + _actionsWidth + Gap.s,
                top: top,
                bottom: 0,
                child: Opacity(
                  opacity: 1 - t,
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: Semantics(
                      header: true,
                      child: Text(
                        l10n.homeHeadline,
                        style: style,
                        textScaler: scaler,
                      ),
                    ),
                  ),
                ),
              ),
              PositionedDirectional(
                start: Gap.l,
                end: Gap.l + _actionsWidth + Gap.s,
                top: top,
                height: kToolbarHeight,
                child: Opacity(
                  opacity: t,
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        appName,
                        maxLines: 1,
                        style: theme.appBarTheme.titleTextStyle,
                      ),
                    ),
                  ),
                ),
              ),
              // A thin divider once collapsed.
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: Opacity(
                  opacity: t,
                  child: Divider(height: 1, color: theme.colorScheme.outline),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
