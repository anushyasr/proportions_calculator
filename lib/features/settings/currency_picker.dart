import 'package:material_ui/material_ui.dart';

import '../../core/format/currency_data.dart';
import '../../core/format/number_style.dart';
import '../../core/theme/app_spacing.dart';
import '../../l10n/app_localizations.dart';

/// Searchable currency list in a bottom sheet. [autoCode] is what "Auto"
/// currently resolves to. Resolves to the picked [CurrencyChoice].
Future<CurrencyChoice?> showCurrencyPicker(
  BuildContext context, {
  required CurrencyChoice current,
  required String? autoCode,
}) {
  return showModalBottomSheet<CurrencyChoice>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => _CurrencySheet(current: current, autoCode: autoCode),
  );
}

class _CurrencySheet extends StatefulWidget {
  const _CurrencySheet({required this.current, required this.autoCode});
  final CurrencyChoice current;
  final String? autoCode;

  @override
  State<_CurrencySheet> createState() => _CurrencySheetState();
}

class _CurrencySheetState extends State<_CurrencySheet> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final q = _query.trim().toLowerCase();
    final list = [
      for (final c in allCurrencies)
        if (q.isEmpty ||
            c.code.toLowerCase().contains(q) ||
            c.name.toLowerCase().contains(q) ||
            c.symbol.toLowerCase().contains(q))
          c,
    ];
    final showSpecial = q.isEmpty;
    final theme = Theme.of(context);

    Widget check(bool on) => on
        ? Icon(Icons.check, color: theme.colorScheme.primary)
        : const SizedBox.shrink();

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.9,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      builder: (context, scroll) => Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(Gap.l, 0, Gap.l, Gap.s),
            child: TextField(
              autofocus: false,
              decoration: InputDecoration(
                hintText: l10n.currencySearchHint,
                prefixIcon: const Icon(Icons.search),
              ),
              onChanged: (v) => setState(() => _query = v),
            ),
          ),
          Expanded(
            child: ListView(
              controller: scroll,
              children: [
                if (showSpecial) ...[
                  ListTile(
                    title: Text(
                      widget.autoCode == null
                          ? l10n.currencyAuto
                          : l10n.currencyAutoValue(widget.autoCode!),
                    ),
                    trailing: check(widget.current == CurrencyChoice.auto),
                    onTap: () => Navigator.pop(context, CurrencyChoice.auto),
                  ),
                  ListTile(
                    title: Text(l10n.currencyNoneValue),
                    trailing: check(widget.current == CurrencyChoice.none),
                    onTap: () => Navigator.pop(context, CurrencyChoice.none),
                  ),
                  const Divider(),
                ],
                if (list.isEmpty)
                  Padding(
                    padding: const EdgeInsets.all(Gap.xxl),
                    child: Center(child: Text(l10n.currencyNoResults)),
                  ),
                for (final c in list)
                  ListTile(
                    leading: SizedBox(
                      width: 48,
                      child: Text(
                        c.symbol,
                        style: theme.textTheme.titleMedium,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    title: Text(c.name),
                    subtitle: Text(c.code),
                    trailing: check(
                      widget.current.kind == CurrencyKind.code &&
                          widget.current.code == c.code,
                    ),
                    onTap: () =>
                        Navigator.pop(context, CurrencyChoice.code(c.code)),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
