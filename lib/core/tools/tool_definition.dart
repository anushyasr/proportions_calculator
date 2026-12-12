import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import 'tool_category.dart';

/// One calculator: what the home screen shows and how to build its body.
class ToolDefinition {
  const ToolDefinition({
    required this.id,
    required this.title,
    required this.description,
    required this.keywords,
    required this.category,
    required this.icon,
    required this.builder,
    this.maxBodyWidth = 720,
  });

  /// Stable: used in routes (`/tool/<id>`) and in storage.
  final String id;
  final String Function(AppLocalizations l10n) title;
  final String Function(AppLocalizations l10n) description;

  /// Extra words the search matches, separated by spaces.
  final String Function(AppLocalizations l10n) keywords;
  final ToolCategory category;
  final IconData icon;

  /// The tool's body (no app bar: the shell provides it).
  final WidgetBuilder builder;

  /// Widest the shell lets the body get. Tools built on `CalculatorLayout`
  /// raise it so the two-column layout has room.
  final double maxBodyWidth;

  /// True when [query] (already trimmed and lower-cased) matches.
  bool matches(AppLocalizations l10n, String query) {
    if (query.isEmpty) return true;
    return title(l10n).toLowerCase().contains(query) ||
        description(l10n).toLowerCase().contains(query) ||
        keywords(l10n).toLowerCase().contains(query);
  }
}
