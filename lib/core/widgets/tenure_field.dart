import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../format/app_number_format.dart';
import '../settings/settings_scope.dart';
import '../theme/app_spacing.dart';
import 'app_number_field.dart';
import 'choice_segment.dart';

/// The unit of a tenure or period input.
enum TenureUnit { years, months }

/// The longest period of the investing tools: 100 years.
const int maxPeriodMonths = 1200;

/// Whole months in [value] of [unit] (years are rounded), or `null`.
int? tenureInMonths(double? value, TenureUnit unit) {
  if (value == null) return null;
  return unit == TenureUnit.years ? (value * 12).round() : value.round();
}

/// [value] converted into [unit]: 2.5 years ↔ 30 months.
double? convertTenure(double? value, TenureUnit unit) {
  if (value == null) return null;
  return unit == TenureUnit.months
      ? (value * 12).roundToDouble()
      : (value / 12 * 10).round() / 10;
}

/// The period in words: `5 years` or `18 months`, as it was entered.
String tenureText(
  AppLocalizations l10n,
  AppNumberFormat f,
  double value,
  TenureUnit unit,
) => unit == TenureUnit.years
    ? l10n.summaryYears(value, f.plain(value, maxDecimals: 1))
    : l10n.loanHeroSubMonths(tenureInMonths(value, unit)!);

/// A number with a Years | Months toggle under it.
///
/// Key it by the form's revision, so a unit switch shows the converted value.
class TenureField extends StatelessWidget {
  const TenureField({
    required this.label,
    required this.value,
    required this.unit,
    required this.onChanged,
    required this.onUnitChanged,
    required this.maxMonths,
    required this.errorMin,
    required this.errorMaxYears,
    required this.errorMaxMonths,
    super.key,
    this.textInputAction = TextInputAction.done,
  });

  /// [label] "Period", 1 month to 100 years.
  factory TenureField.period(
    AppLocalizations l10n, {
    required double? value,
    required TenureUnit unit,
    required ValueChanged<double?> onChanged,
    required ValueChanged<TenureUnit> onUnitChanged,
    Key? key,
    TextInputAction textInputAction = TextInputAction.done,
  }) => TenureField(
    key: key,
    label: l10n.periodLabel,
    value: value,
    unit: unit,
    onChanged: onChanged,
    onUnitChanged: onUnitChanged,
    maxMonths: maxPeriodMonths,
    errorMin: l10n.periodErrorMin,
    errorMaxYears: l10n.periodErrorMaxYears,
    errorMaxMonths: l10n.periodErrorMaxMonths,
    textInputAction: textInputAction,
  );

  final String label;
  final double? value;
  final TenureUnit unit;
  final ValueChanged<double?> onChanged;
  final ValueChanged<TenureUnit> onUnitChanged;
  final int maxMonths;
  final String errorMin;
  final String errorMaxYears;
  final String errorMaxMonths;
  final TextInputAction textInputAction;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final f = context.numberFormat;
    final years = unit == TenureUnit.years;
    final months = tenureInMonths(value, unit);

    String? error;
    String? helper;
    if (months != null) {
      if (months < 1) {
        error = errorMin;
      } else if (months > maxMonths) {
        error = years ? errorMaxYears : errorMaxMonths;
      } else {
        helper = years
            ? l10n.loanTenureAsMonths(months)
            : l10n.loanTenureAsYears(f.plain(months / 12, maxDecimals: 2));
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppNumberField(
          label: label,
          maxDecimals: years ? 1 : 0,
          initialValue: value,
          helperText: helper,
          errorText: error,
          textInputAction: textInputAction,
          onChanged: onChanged,
        ),
        const SizedBox(height: Gap.s),
        ChoiceSegment<TenureUnit>(
          selected: unit,
          onChanged: onUnitChanged,
          options: [
            ChoiceOption(TenureUnit.years, l10n.loanUnitYears),
            ChoiceOption(TenureUnit.months, l10n.loanUnitMonths),
          ],
        ),
      ],
    );
  }
}
