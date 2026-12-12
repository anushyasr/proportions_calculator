import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';

/// Groups of tools on the home screen, in display order.
enum ToolCategory {
  trading(Icons.candlestick_chart_outlined),
  investing(Icons.savings_outlined),
  loans(Icons.account_balance_outlined),
  everyday(Icons.calculate_outlined);

  const ToolCategory(this.icon);
  final IconData icon;

  String title(AppLocalizations l10n) => switch (this) {
    trading => l10n.categoryTrading,
    investing => l10n.categoryInvesting,
    loans => l10n.categoryLoans,
    everyday => l10n.categoryEveryday,
  };
}
