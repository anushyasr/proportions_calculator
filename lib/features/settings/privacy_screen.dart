import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_spacing.dart';
import '../../core/widgets/square_icon_button.dart';
import '../../l10n/app_localizations.dart';

/// The privacy policy, the same text as `docs/privacy-policy.md`.
class PrivacyScreen extends StatelessWidget {
  const PrivacyScreen({super.key});

  static const double _maxWidth = 720;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final sections = [
      (l10n.privacyCollectHeading, l10n.privacyCollectBody),
      (l10n.privacyStoreHeading, l10n.privacyStoreBody),
      (l10n.privacyBackupHeading, l10n.privacyBackupBody),
      (l10n.privacyShareHeading, l10n.privacyShareBody),
      (l10n.privacyDeleteHeading, l10n.privacyDeleteBody),
      (l10n.privacyChangesHeading, l10n.privacyChangesBody),
      (l10n.privacyContactHeading, l10n.privacyContactBody),
    ];
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        leadingWidth: AppBarBackButton.leadingWidth,
        leading: const AppBarBackButton(),
        titleSpacing: Gap.s,
        title: Text(l10n.privacyTitle),
      ),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(Gap.l),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: _maxWidth),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    l10n.privacyEffective,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: Gap.m),
                  Text(l10n.privacyIntro, style: theme.textTheme.bodyLarge),
                  for (final (heading, body) in sections) ...[
                    const SizedBox(height: Gap.xl),
                    Semantics(
                      header: true,
                      child: Text(heading, style: theme.textTheme.titleMedium),
                    ),
                    const SizedBox(height: Gap.s),
                    Text(body, style: theme.textTheme.bodyLarge),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
