import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../theme/app_spacing.dart';

/// An icon and a one-line hint, e.g. "Enter values to see the result".
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    this.icon = Icons.calculate_outlined,
    this.message,
  });

  final IconData icon;

  /// Defaults to the localised "Enter values to see the result".
  final String? message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: Gap.x3, horizontal: Gap.l),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 40, color: theme.colorScheme.onSurfaceVariant),
          const SizedBox(height: Gap.m),
          Text(
            message ?? AppLocalizations.of(context).emptyStateHint,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
