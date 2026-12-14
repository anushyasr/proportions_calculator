import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_spacing.dart';
import '../../core/widgets/square_icon_button.dart';
import '../../l10n/app_localizations.dart';
import 'tool_browser.dart';

/// The expanded layout: a 360 dp list pane and the selected tool on the
/// right.
class ListDetail extends StatelessWidget {
  const ListDetail({required this.selectedId, required this.detail, super.key});

  static const double paneWidth = 360;

  final String? selectedId;
  final Widget detail;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Scaffold(
      body: Row(
        children: [
          SizedBox(
            width: paneWidth,
            child: SafeArea(
              right: false,
              child: ToolBrowser(
                style: ToolListStyle.rows,
                selectedId: selectedId,
                onOpen: (id) => context.go('/tool/$id'),
                headerSlivers: [
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsetsDirectional.only(
                        start: Gap.l,
                        end: Gap.s,
                        top: Gap.s,
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Semantics(
                              header: true,
                              child: Text(
                                l10n.homeTitle,
                                style: theme.textTheme.titleLarge,
                              ),
                            ),
                          ),
                          SquareIconButton(
                            tooltip: l10n.historyTitle,
                            icon: Icons.history,
                            onPressed: () => context.go('/history'),
                          ),
                          const SizedBox(width: Gap.xs),
                          SquareIconButton(
                            tooltip: l10n.settingsTitle,
                            icon: Icons.settings_outlined,
                            onPressed: () => context.push('/settings'),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          VerticalDivider(width: 1, color: theme.colorScheme.outline),
          Expanded(child: detail),
        ],
      ),
    );
  }
}
