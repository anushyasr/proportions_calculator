import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/format/app_number_format.dart';
import '../../../core/settings/settings_scope.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_number_field.dart';
import '../../../core/widgets/calculator_layout.dart';
import '../../../core/widgets/choice_segment.dart';
import '../../../core/widgets/donut_chart.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/focus_next.dart';
import '../../../core/widgets/inline_message.dart';
import '../../../core/widgets/result_actions.dart';
import '../../../core/widgets/section_card.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/split.dart' as domain;
import 'split_form.dart';

/// Split an amount by percentage or by ratio.
class SplitScreen extends StatefulWidget {
  const SplitScreen({super.key, this.form});

  /// Given by the shell; without it the screen owns its form.
  final SplitForm? form;

  @override
  State<SplitScreen> createState() => _SplitScreenState();
}

class _SplitScreenState extends State<SplitScreen> {
  late final SplitForm _form = widget.form ?? SplitForm();

  @override
  void dispose() {
    if (widget.form == null) _form.dispose();
    super.dispose();
  }

  String _name(AppLocalizations l10n, int i) =>
      _form.shares[i].name ?? l10n.splitShareDefaultName(i + 1);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ListenableBuilder(
      listenable: _form,
      builder: (context, _) {
        final percentMode = _form.mode == SplitMode.percent;
        return CalculatorLayout(
          jumpToResult: true,
          mode: ChoiceSegment<SplitMode>(
            selected: _form.mode,
            onChanged: _form.setMode,
            options: [
              ChoiceOption(SplitMode.percent, l10n.splitModePercent),
              ChoiceOption(SplitMode.ratio, l10n.splitModeRatio),
            ],
          ),
          inputs: _inputs(context, l10n, percentMode),
          results: SectionCard(
            title: l10n.splitResultTitle,
            trailing: _outcome(percentMode) is domain.SplitResult
                ? const ResultActionButtons()
                : null,
            child: _results(context, l10n, percentMode),
          ),
        );
      },
    );
  }

  // ---------------------------------------------------------------- inputs

  Widget _inputs(BuildContext context, AppLocalizations l10n, bool percent) {
    final f = context.numberFormat;
    final rev = _form.revision;
    final total = _form.total;
    final outcome = _outcome(percent);
    final result = outcome is domain.SplitResult ? outcome : null;
    final n = _form.shares.length;
    return SectionCard(
      title: l10n.inputsTitle,
      trailing: TextButton(
        onPressed: _form.isDefault ? null : _form.reset,
        child: Text(l10n.actionReset),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppNumberField(
            key: ValueKey('total-$rev'),
            label: l10n.splitTotalLabel,
            currency: true,
            initialValue: _form.total,
            errorText: total != null && total <= 0
                ? l10n.splitTotalError
                : null,
            onChanged: _form.setTotal,
          ),
          const SizedBox(height: Gap.l),
          for (var i = 0; i < n; i++) ...[
            _ShareRow(
              // Rebuilt whenever rows are added or removed (revision), so a
              // default name always matches the row's position.
              key: ValueKey('share-$rev-${_form.shares[i].id}'),
              index: i,
              entry: _form.shares[i],
              percentMode: percent,
              isLast: i == n - 1,
              canRemove: _form.canRemove,
              amount: result == null || i >= result.shares.length
                  ? null
                  : f.currencyAmount(result.shares[i].amountCents / 100),
              onName: (t) => _form.setName(i, t),
              onValue: (v) => _form.setValue(i, v),
              onRemove: () => _form.removeShare(i),
            ),
            if (i < n - 1) const Divider(height: Gap.xxl),
          ],
          const SizedBox(height: Gap.m),
          Wrap(
            spacing: Gap.s,
            runSpacing: Gap.s,
            children: [
              OutlinedButton.icon(
                onPressed: _form.canAdd ? _form.addShare : null,
                icon: const Icon(Icons.add),
                label: Text(l10n.splitAddShare),
              ),
              OutlinedButton.icon(
                onPressed: _form.splitEqually,
                icon: const Icon(Icons.balance),
                label: Text(l10n.splitEqually),
              ),
            ],
          ),
          if (percent) ...[
            const SizedBox(height: Gap.l),
            _Allocation(sum: _form.percentSum, onAddToLast: _addToLast),
          ],
        ],
      ),
    );
  }

  void _addToLast() => _form.addRemainderToLast();

  domain.SplitOutcome _outcome(bool percent) {
    final total = _form.total ?? 0;
    return percent
        ? domain.byPercent(total, _form.values)
        : domain.byRatio(total, _form.values);
  }

  // -------------------------------------------------------------- results

  Widget _results(BuildContext context, AppLocalizations l10n, bool percent) {
    final outcome = _outcome(percent);
    if (outcome is domain.SplitFailure) {
      return EmptyState(
        message: switch (outcome.error) {
          domain.SplitError.allZero => l10n.splitEmptyShares,
          _ => l10n.splitEmptyTotal,
        },
      );
    }
    final result = outcome as domain.SplitResult;
    if (percent && result.percentSum > 100.01) {
      return EmptyState(
        icon: Icons.pie_chart_outline,
        message: l10n.splitEmptyOver,
      );
    }
    return _Breakdown(
      result: result,
      names: [for (var i = 0; i < result.shares.length; i++) _name(l10n, i)],
      showUnallocated: percent && !result.isBalanced,
    );
  }
}

/// One share: colour dot, name and remove on the first line; value field and
/// computed amount on the second. Stacked like this, a row stays readable at
/// 360 dp with 2× text, where one line would not fit three fields.
class _ShareRow extends StatefulWidget {
  const _ShareRow({
    required super.key,
    required this.index,
    required this.entry,
    required this.percentMode,
    required this.isLast,
    required this.canRemove,
    required this.amount,
    required this.onName,
    required this.onValue,
    required this.onRemove,
  });

  final int index;
  final ShareEntry entry;
  final bool percentMode;
  final bool isLast;
  final bool canRemove;
  final String? amount;
  final ValueChanged<String> onName;
  final ValueChanged<double?> onValue;
  final VoidCallback onRemove;

  @override
  State<_ShareRow> createState() => _ShareRowState();
}

class _ShareRowState extends State<_ShareRow> {
  TextEditingController? _name;

  @override
  void dispose() {
    _name?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = context.appColors;
    final defaultName = l10n.splitShareDefaultName(widget.index + 1);
    // Created once, with the saved or default name.
    _name ??= TextEditingController(text: widget.entry.name ?? defaultName);
    final shown = _name!.text.isEmpty ? defaultName : _name!.text;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            _Dot(color: colors.chartColor(widget.index)),
            const SizedBox(width: Gap.m),
            Expanded(
              child: TextField(
                controller: _name,
                textInputAction: TextInputAction.next,
                onEditingComplete: focusNextTextField,
                inputFormatters: [
                  LengthLimitingTextInputFormatter(SplitForm.maxNameLength),
                ],
                onChanged: (t) {
                  widget.onName(t == defaultName ? '' : t);
                  setState(() {});
                },
                decoration: InputDecoration(
                  labelText: l10n.splitShareNameLabel(widget.index + 1),
                  counterText: '',
                ),
              ),
            ),
            IconButton(
              tooltip: l10n.splitRemoveShare(shown),
              icon: const Icon(Icons.remove_circle_outline),
              onPressed: widget.canRemove ? widget.onRemove : null,
            ),
          ],
        ),
        const SizedBox(height: Gap.m),
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              flex: 5,
              child: AppNumberField(
                label: widget.percentMode
                    ? l10n.splitPercentLabel
                    : l10n.splitRatioLabel,
                suffix: widget.percentMode ? '%' : l10n.splitPartsSuffix,
                initialValue: widget.entry.value,
                textInputAction: widget.isLast
                    ? TextInputAction.done
                    : TextInputAction.next,
                onChanged: widget.onValue,
              ),
            ),
            const SizedBox(width: Gap.m),
            Expanded(
              flex: 4,
              child: Semantics(
                label: widget.amount == null
                    ? null
                    : l10n.splitShareAmount(shown, widget.amount!),
                excludeSemantics: widget.amount != null,
                child: Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: AlignmentDirectional.centerEnd,
                    child: Text(
                      widget.amount ?? '–',
                      maxLines: 1,
                      style: theme.textTheme.titleMedium,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _Dot extends StatelessWidget {
  const _Dot({required this.color});
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    width: 12,
    height: 12,
    decoration: BoxDecoration(color: color, shape: BoxShape.circle),
  );
}

/// "Allocated 90% of 100%" with a bar, and a message when it is not 100.
class _Allocation extends StatelessWidget {
  const _Allocation({required this.sum, required this.onAddToLast});

  final double sum;
  final VoidCallback onAddToLast;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final f = context.numberFormat;
    final colors = context.appColors;
    final theme = Theme.of(context);
    final balanced = (sum - 100).abs() <= 0.01;
    final over = sum > 100.01;
    final color = balanced
        ? colors.gain
        : over
        ? colors.loss
        : colors.warning;
    final track = balanced
        ? colors.gainContainer
        : over
        ? colors.lossContainer
        : colors.warningContainer;
    final label = l10n.splitAllocated('${f.plain(sum, maxDecimals: 2)}%');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          label: label,
          excludeSemantics: true,
          child: Row(
            children: [
              if (balanced) ...[
                Icon(Icons.check_circle, size: 18, color: color),
                const SizedBox(width: Gap.xs),
              ],
              Expanded(
                child: Text(
                  label,
                  style: theme.textTheme.labelLarge?.copyWith(color: color),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: Gap.s),
        ClipRRect(
          borderRadius: BorderRadius.circular(Radii.pill),
          child: LinearProgressIndicator(
            value: math.min(math.max(sum / 100, 0), 1),
            minHeight: 8,
            color: color,
            backgroundColor: track,
          ),
        ),
        if (!balanced) ...[
          const SizedBox(height: Gap.m),
          if (over)
            InlineMessage(
              kind: MessageKind.error,
              text: l10n.splitOver('${f.plain(sum - 100, maxDecimals: 2)}%'),
            )
          else ...[
            InlineMessage(
              kind: MessageKind.warning,
              text: l10n.splitLeft('${f.plain(100 - sum, maxDecimals: 2)}%'),
            ),
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: TextButton(
                onPressed: onAddToLast,
                child: Text(l10n.splitAddToLast),
              ),
            ),
          ],
        ],
      ],
    );
  }
}

/// Donut with the total in the middle, and the legend under it.
class _Breakdown extends StatelessWidget {
  const _Breakdown({
    required this.result,
    required this.names,
    required this.showUnallocated,
  });

  final domain.SplitResult result;
  final List<String> names;
  final bool showUnallocated;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final f = context.numberFormat;
    final colors = context.appColors;
    final theme = Theme.of(context);
    final shares = result.shares;
    final allocatedCents = shares.fold(0, (a, s) => a + s.amountCents);
    final restCents = result.totalCents - allocatedCents;

    final rows = <_LegendRow>[
      for (var i = 0; i < shares.length; i++)
        _LegendRow(
          color: colors.chartColor(i),
          name: names[i],
          percent: _pct(f, shares[i].percentOfTotal),
          amount: f.currencyAmount(shares[i].amountCents / 100),
        ),
      if (showUnallocated)
        _LegendRow(
          color: colors.neutral,
          name: l10n.splitUnallocated,
          percent: _pct(f, result.remainingPercent),
          amount: f.currencyAmount(restCents / 100),
        ),
    ];
    final total = f.currencyAmount(result.totalCents / 100);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(
          child: DonutChart(
            size: 200,
            values: [
              for (final s in shares) s.percentOfTotal,
              if (showUnallocated) math.max(result.remainingPercent, 0),
            ],
            colors: [
              for (var i = 0; i < shares.length; i++) colors.chartColor(i),
              if (showUnallocated) colors.neutral,
            ],
            semanticsLabel: l10n.splitChartSemantics(total, shares.length),
            center: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                total,
                maxLines: 1,
                style: theme.textTheme.titleMedium,
              ),
            ),
          ),
        ),
        const SizedBox(height: Gap.l),
        for (final r in rows) r,
      ],
    );
  }

  static String _pct(AppNumberFormat f, double v) => f.percent(v);
}

class _LegendRow extends StatelessWidget {
  const _LegendRow({
    required this.color,
    required this.name,
    required this.percent,
    required this.amount,
  });

  final Color color;
  final String name;
  final String percent;
  final String amount;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: Gap.xs),
      child: Semantics(
        container: true,
        label: '$name: $percent, $amount',
        excludeSemantics: true,
        child: Row(
          children: [
            _Dot(color: color),
            const SizedBox(width: Gap.m),
            Expanded(
              flex: 5,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodyMedium,
                  ),
                  Text(
                    percent,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: Gap.s),
            Expanded(
              flex: 4,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: AlignmentDirectional.centerEnd,
                child: Text(
                  amount,
                  maxLines: 1,
                  style: theme.textTheme.labelLarge,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
