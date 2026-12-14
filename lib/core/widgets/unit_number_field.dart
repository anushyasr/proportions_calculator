import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../settings/settings_scope.dart';
import '../theme/app_spacing.dart';
import 'app_number_field.dart';
import 'choice_segment.dart';

/// A number with a small `%` | amount toggle beside it (a fee, or a risk).
///
/// The toggle's amount side shows the currency symbol. The field itself
/// shows `%` or the currency as its affix.
class UnitNumberField extends StatelessWidget {
  const UnitNumberField({
    required this.label,
    required this.isPercent,
    required this.onUnitChanged,
    super.key,
    this.initialValue,
    this.onChanged,
    this.percentLabel,
    this.amountLabel,
    this.errorText,
    this.helperText,
    this.textInputAction = TextInputAction.next,
    this.maxDecimals = 4,
  });

  /// Width of the toggle.
  static const double toggleWidth = 100;

  final String label;
  final double? initialValue;
  final ValueChanged<double?>? onChanged;
  final bool isPercent;
  final ValueChanged<bool> onUnitChanged;

  /// Screen-reader names of the two sides; default "Percent" / "Fixed amount".
  final String? percentLabel;
  final String? amountLabel;
  final String? errorText;
  final String? helperText;
  final TextInputAction textInputAction;
  final int maxDecimals;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final f = context.numberFormat;
    final symbol = f.currencySymbol ?? l10n.unitToggleAmountShort;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: AppNumberField(
            label: label,
            initialValue: initialValue,
            onChanged: onChanged,
            maxDecimals: maxDecimals,
            suffix: isPercent ? '%' : null,
            currency: !isPercent,
            errorText: errorText,
            helperText: helperText,
            textInputAction: textInputAction,
          ),
        ),
        const SizedBox(width: Gap.s),
        // Lined up with the 56 dp field (44 dp toggle).
        Padding(
          padding: const EdgeInsets.only(top: 0),
          child: SizedBox(
            width: toggleWidth,
            child: ChoiceSegment<bool>(
              compact: true,
              selected: isPercent,
              onChanged: onUnitChanged,
              options: [
                ChoiceOption(
                  true,
                  '%',
                  semanticsLabel: percentLabel ?? l10n.unitTogglePercent,
                ),
                ChoiceOption(
                  false,
                  symbol,
                  semanticsLabel: amountLabel ?? l10n.unitToggleAmount,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
