import 'package:material_ui/material_ui.dart';

import '../../../core/settings/settings_scope.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_number_field.dart';
import '../../../core/widgets/calculator_layout.dart';
import '../../../core/widgets/choice_segment.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/inline_message.dart';
import '../../../core/widgets/result_hero.dart';
import '../../../core/widgets/section_card.dart';
import '../../../core/widgets/stat_tile.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/percentage.dart';
import 'percentage_form.dart';
import 'percentage_summary.dart';

/// Percentage: X% of Y, X as a % of Y, or Y plus or minus X%.
class PercentageScreen extends StatefulWidget {
  const PercentageScreen({super.key, this.form});

  /// Given by the shell; without it the screen owns its form.
  final PercentageForm? form;

  @override
  State<PercentageScreen> createState() => _PercentageScreenState();
}

class _PercentageScreenState extends State<PercentageScreen> {
  late final PercentageForm _form = widget.form ?? PercentageForm();

  @override
  void dispose() {
    if (widget.form == null) _form.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final f = context.numberFormat;
    return ListenableBuilder(
      listenable: _form,
      builder: (context, _) {
        final outcome = evaluatePercentage(_form);
        final text = outcome is Percentage
            ? PercentageText(_form, outcome, l10n, f)
            : null;
        return CalculatorLayout(
          jumpToResult: true,
          jumpValue: text?.value,
          mode: ChoiceSegment<PercentageMode>(
            selected: _form.mode,
            onChanged: _form.setMode,
            options: [
              ChoiceOption(PercentageMode.of, l10n.pctModeOf),
              ChoiceOption(PercentageMode.asPercentOf, l10n.pctModeAs),
              ChoiceOption(
                PercentageMode.change,
                l10n.pctModeChange,
                semanticsLabel: l10n.pctModeChangeName,
              ),
            ],
          ),
          inputs: _inputs(l10n),
          results: text != null
              ? _Results(text: text)
              : _failure(l10n, (outcome as PercentageFailure).error),
        );
      },
    );
  }

  Widget _failure(AppLocalizations l10n, PercentageError error) {
    if (error == PercentageError.zeroWhole) {
      return InlineMessage(kind: MessageKind.warning, text: l10n.pctZeroWhole);
    }
    if (error == PercentageError.overHundred) {
      return InlineMessage(
        kind: MessageKind.warning,
        text: l10n.pctOverHundred,
      );
    }
    final mode = _form.mode;
    return SectionCard(
      child: EmptyState(
        message: switch (error) {
          PercentageError.xMissing =>
            mode == PercentageMode.asPercentOf
                ? l10n.pctEmptyPart
                : l10n.pctEmptyPercent,
          PercentageError.yMissing => switch (mode) {
            PercentageMode.of => l10n.pctEmptyNumber,
            PercentageMode.asPercentOf => l10n.pctEmptyWhole,
            PercentageMode.change => l10n.pctEmptyAmount,
          },
          PercentageError.negative => l10n.pctEmptyNegative,
          PercentageError.zeroWhole => l10n.pctZeroWhole,
          PercentageError.overHundred => l10n.pctOverHundred,
          PercentageError.tooLarge => l10n.errorTooLarge,
        },
      ),
    );
  }

  Widget _inputs(AppLocalizations l10n) {
    final rev = _form.revision;
    final mode = _form.mode;
    final change = mode == PercentageMode.change;

    Widget field({
      required bool isX,
      required String label,
      required bool last,
      bool percent = false,
    }) {
      final value = isX ? _form.x : _form.y;
      return AppNumberField(
        // A new field per mode: the allowed sign differs.
        key: ValueKey('${isX ? 'x' : 'y'}-${mode.name}-$rev'),
        label: label,
        suffix: percent ? '%' : null,
        maxDecimals: 4,
        allowNegative: !change,
        initialValue: value,
        errorText: change && value != null && value < 0
            ? l10n.errorNotNegative
            : null,
        textInputAction: last ? TextInputAction.done : TextInputAction.next,
        onChanged: isX ? _form.setX : _form.setY,
      );
    }

    return SectionCard(
      title: l10n.inputsTitle,
      trailing: TextButton(
        onPressed: _form.isDefault ? null : _form.reset,
        child: Text(l10n.actionReset),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: switch (mode) {
          PercentageMode.of => [
            field(
              isX: true,
              label: l10n.pctPercentLabel,
              percent: true,
              last: false,
            ),
            const SizedBox(height: Gap.m),
            field(isX: false, label: l10n.pctNumberLabel, last: true),
          ],
          PercentageMode.asPercentOf => [
            field(isX: true, label: l10n.pctPartLabel, last: false),
            const SizedBox(height: Gap.m),
            field(isX: false, label: l10n.pctWholeLabel, last: true),
          ],
          PercentageMode.change => [
            field(isX: false, label: l10n.pctBaseLabel, last: false),
            const SizedBox(height: Gap.m),
            ChoiceSegment<bool>(
              selected: _form.subtract,
              onChanged: _form.setSubtract,
              options: [
                ChoiceOption(false, l10n.pctAdd),
                ChoiceOption(true, l10n.pctSubtract),
              ],
            ),
            const SizedBox(height: Gap.m),
            field(
              isX: true,
              label: l10n.pctPercentLabel,
              percent: true,
              last: true,
            ),
          ],
        },
      ),
    );
  }
}

class _Results extends StatelessWidget {
  const _Results({required this.text});

  final PercentageText text;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ResultHero(
          label: text.label,
          value: text.value,
          subLine: text.sentence,
          semanticsLabel: text.sentence,
        ),
        if (text.stats.isNotEmpty) ...[
          const SizedBox(height: Gap.m),
          StatRow(
            minTileWidth: 150,
            children: [
              for (final (label, value) in text.stats)
                StatTile(label: label, value: value),
            ],
          ),
        ],
      ],
    );
  }
}
