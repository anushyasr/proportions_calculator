import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/data/app_data.dart';
import '../../core/settings/settings_scope.dart';
import '../../core/theme/app_spacing.dart';
import '../../l10n/app_localizations.dart';
import 'history_row.dart';
import 'history_time.dart';

/// The three newest recents on the home screen, with "See all".
class HomeRecent extends StatelessWidget {
  const HomeRecent({super.key});

  static const int count = 3;

  @override
  Widget build(BuildContext context) {
    final history = AppDataScope.maybeOf(context)?.history;
    if (history == null || !context.settings.keepHistory) {
      return const SizedBox.shrink();
    }
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return ListenableBuilder(
      listenable: history,
      builder: (context, _) {
        final rows = <Widget>[];
        for (final entry in history.recent) {
          final summary = summaryOf(context, entry);
          if (summary == null) continue;
          rows.add(
            Padding(
              padding: const EdgeInsets.only(bottom: Gap.s),
              child: HistoryRow(
                key: ValueKey('recent-${entry.id}'),
                entry: entry,
                summary: summary,
                time: dayAndTime(context, entry.createdAt, history.now),
              ),
            ),
          );
          if (rows.length == count) break;
        }
        if (rows.isEmpty) return const SizedBox.shrink();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: Gap.s),
            Row(
              children: [
                Expanded(
                  child: Semantics(
                    header: true,
                    child: Text(
                      l10n.historyRecent,
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ),
                TextButton(
                  onPressed: () => context.push('/history'),
                  child: Text(l10n.historySeeAll),
                ),
              ],
            ),
            ...rows,
          ],
        );
      },
    );
  }
}
