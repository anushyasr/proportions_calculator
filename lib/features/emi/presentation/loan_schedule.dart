import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/format/app_number_format.dart';
import '../../../core/settings/settings_scope.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/choice_segment.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/emi.dart' as domain;
import 'loan_form.dart';

/// `January` in the number-format locale; falls back to English.
String monthName(AppNumberFormat f, int month) =>
    _safeDate((l) => DateFormat.MMMM(l).format(DateTime(2000, month)), f);

/// `2027` in the number-format locale.
String yearName(AppNumberFormat f, int year) =>
    _safeDate((l) => DateFormat.y(l).format(DateTime(year)), f);

/// `Jan 2027` in the number-format locale.
String monthYearName(AppNumberFormat f, int year, int month) =>
    _safeDate((l) => DateFormat.yMMM(l).format(DateTime(year, month)), f);

String _safeDate(String Function(String? locale) format, AppNumberFormat f) {
  try {
    return format(f.intlLocale);
  } on Object {
    return format('en');
  }
}

/// A row of the schedule: a year (or calendar year) or a single month.
class _Entry {
  const _Entry.year(this.year) : month = null, indented = false;
  const _Entry.month(this.month, {required this.indented}) : year = null;

  final domain.EmiYearSummary? year;
  final domain.EmiInstalment? month;
  final bool indented;
}

/// The repayment schedule as slivers: a header (title, Yearly / Monthly
/// switch, legend, column titles), the rows (built only when visible) and a
/// closing edge. Drop them into `CalculatorLayout.belowSlivers`.
///
/// [expanded] holds the [domain.EmiYearSummary.year] values whose months are
/// shown; [onToggle] flips one.
List<Widget> repaymentScheduleSlivers(
  BuildContext context, {
  required domain.EmiResult result,
  required ScheduleView view,
  required ValueChanged<ScheduleView> onViewChanged,
  required int? startMonth,
  required int? startYear,
  required Set<int> expanded,
  required ValueChanged<int> onToggle,
}) {
  final l10n = AppLocalizations.of(context);
  final f = context.numberFormat;
  final hasStart = startMonth != null && startYear != null;
  final yearly = view == ScheduleView.yearly;
  final schedule = result.schedule;

  final List<_Entry> entries;
  if (yearly) {
    final groups = hasStart
        ? domain.scheduleByCalendarYear(
            schedule,
            startYear: startYear,
            startMonth: startMonth,
          )
        : domain.scheduleByYear(schedule);
    entries = [
      for (final g in groups) ...[
        _Entry.year(g),
        if (expanded.contains(g.year))
          for (var i = g.firstMonth; i < g.firstMonth + g.monthCount; i++)
            _Entry.month(schedule[i - 1], indented: true),
      ],
    ];
  } else {
    entries = [for (final m in schedule) _Entry.month(m, indented: false)];
  }

  String monthLabel(domain.EmiInstalment m) {
    if (!hasStart) return f.plain(m.month, maxDecimals: 0);
    final index = startMonth - 1 + m.month - 1;
    return monthYearName(f, startYear + index ~/ 12, index % 12 + 1);
  }

  return [
    SliverToBoxAdapter(
      child: _Header(yearly: yearly, onViewChanged: onViewChanged, view: view),
    ),
    SliverList.builder(
      itemCount: entries.length,
      itemBuilder: (context, i) {
        final e = entries[i];
        final y = e.year;
        if (y != null) {
          final partial = y.monthCount < 12;
          return _Row(
            key: ValueKey('schedule-year-${y.year}'),
            label: hasStart
                ? yearName(f, y.year)
                : f.plain(y.year, maxDecimals: 0),
            note: partial ? l10n.scheduleMonthCount(y.monthCount) : null,
            principal: y.principalPaid,
            interest: y.interestPaid,
            balance: y.closingBalance,
            showBar: true,
            expanded: expanded.contains(y.year),
            onTap: () => onToggle(y.year),
          );
        }
        final m = e.month!;
        return _Row(
          key: ValueKey('schedule-month-${m.month}'),
          label: monthLabel(m),
          principal: m.principalPart,
          interest: m.interestPart,
          balance: m.closingBalance,
          indented: e.indented,
        );
      },
    ),
    const SliverToBoxAdapter(child: _Edge(bottom: true)),
  ];
}

BoxDecoration _frame(
  BuildContext context, {
  bool top = false,
  bool bottom = false,
}) {
  final theme = Theme.of(context);
  final side = BorderSide(color: theme.colorScheme.outline);
  const r = Radius.circular(Radii.card);
  return BoxDecoration(
    color: theme.cardTheme.color ?? theme.colorScheme.surface,
    borderRadius: BorderRadius.vertical(
      top: top ? r : Radius.zero,
      bottom: bottom ? r : Radius.zero,
    ),
    border: Border(
      left: side,
      right: side,
      top: top ? side : BorderSide.none,
      bottom: bottom ? side : BorderSide.none,
    ),
  );
}

class _Edge extends StatelessWidget {
  const _Edge({required this.bottom});

  final bool bottom;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: _frame(context, bottom: bottom),
    child: const SizedBox(height: Gap.m),
  );
}

class _Header extends StatelessWidget {
  const _Header({
    required this.yearly,
    required this.view,
    required this.onViewChanged,
  });

  final bool yearly;
  final ScheduleView view;
  final ValueChanged<ScheduleView> onViewChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = context.appColors;
    final compact = _isCompact(context);
    return DecoratedBox(
      decoration: _frame(context, top: true),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(Gap.l, Gap.l, Gap.l, Gap.s),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              header: true,
              child: Text(
                l10n.scheduleTitle,
                style: theme.textTheme.titleMedium,
              ),
            ),
            const SizedBox(height: Gap.m),
            ChoiceSegment<ScheduleView>(
              selected: view,
              onChanged: onViewChanged,
              options: [
                ChoiceOption(ScheduleView.yearly, l10n.scheduleYearly),
                ChoiceOption(ScheduleView.monthly, l10n.scheduleMonthly),
              ],
            ),
            if (yearly) ...[
              const SizedBox(height: Gap.m),
              Wrap(
                spacing: Gap.l,
                runSpacing: Gap.xs,
                children: [
                  _Key(
                    color: colors.chartColor(0),
                    text: l10n.loanLegendPrincipal,
                  ),
                  _Key(
                    color: colors.chartColor(2),
                    text: l10n.loanLegendInterest,
                  ),
                ],
              ),
            ],
            if (!compact) ...[
              const SizedBox(height: Gap.m),
              _Columns(
                label: yearly ? l10n.scheduleColYear : l10n.scheduleColMonth,
                principal: l10n.scheduleColPrincipal,
                interest: l10n.scheduleColInterest,
                balance: l10n.scheduleColBalance,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Key extends StatelessWidget {
  const _Key({required this.color, required this.text});

  final Color color;
  final String text;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(
        width: 10,
        height: 10,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      ),
      const SizedBox(width: Gap.s),
      Text(text, style: Theme.of(context).textTheme.labelMedium),
    ],
  );
}

/// At large text sizes the four columns no longer fit: each row becomes two
/// lines instead.
bool _isCompact(BuildContext context) =>
    MediaQuery.textScalerOf(context).scale(1) > 1.3;

const int _labelFlex = 3;
const int _amountFlex = 4;

class _Columns extends StatelessWidget {
  const _Columns({
    required this.label,
    required this.principal,
    required this.interest,
    required this.balance,
    required this.style,
  });

  final String label;
  final String principal;
  final String interest;
  final String balance;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    Widget amount(String t) => Expanded(
      flex: _amountFlex,
      child: Text(
        t,
        style: style,
        textAlign: TextAlign.end,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
    );
    return ExcludeSemantics(
      child: Row(
        children: [
          Expanded(
            flex: _labelFlex,
            child: Text(label, style: style),
          ),
          amount(principal),
          amount(interest),
          amount(balance),
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({
    required this.label,
    required this.principal,
    required this.interest,
    required this.balance,
    super.key,
    this.note,
    this.showBar = false,
    this.expanded,
    this.onTap,
    this.indented = false,
  });

  final String label;

  /// Small text under the label, e.g. "3 months" for a partial year.
  final String? note;
  final double principal;
  final double interest;
  final double balance;
  final bool showBar;

  /// `null` for a row that can't expand.
  final bool? expanded;
  final VoidCallback? onTap;
  final bool indented;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = context.appColors;
    final f = context.numberFormat;
    final compact = _isCompact(context);
    final muted = theme.colorScheme.onSurfaceVariant;

    final p = f.amount(principal);
    final i = f.amount(interest);
    final b = f.amount(balance);
    final figures = const [FontFeature.tabularFigures()];
    final amountStyle = theme.textTheme.bodySmall?.copyWith(
      fontFeatures: figures,
    );
    final labelStyle = theme.textTheme.bodyMedium?.copyWith(
      fontWeight: expanded == null ? null : FontWeight.w600,
    );

    final labelCell = Row(
      children: [
        if (expanded != null)
          Padding(
            padding: const EdgeInsetsDirectional.only(end: Gap.xs),
            child: Icon(
              expanded! ? Icons.expand_less : Icons.expand_more,
              size: 18,
              color: muted,
            ),
          ),
        Flexible(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: labelStyle),
              if (note != null)
                Text(
                  note!,
                  style: theme.textTheme.labelSmall?.copyWith(color: muted),
                ),
            ],
          ),
        ),
      ],
    );

    Widget amount(String t) => Expanded(
      flex: _amountFlex,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        alignment: AlignmentDirectional.centerEnd,
        child: Text(t, maxLines: 1, style: amountStyle),
      ),
    );

    final Widget content;
    if (compact) {
      content = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(child: labelCell),
              const SizedBox(width: Gap.s),
              Flexible(
                child: Text(
                  l10n.scheduleBalanceValue(b),
                  textAlign: TextAlign.end,
                  style: amountStyle,
                ),
              ),
            ],
          ),
          const SizedBox(height: Gap.xs),
          Wrap(
            spacing: Gap.m,
            children: [
              Text(l10n.schedulePrincipalValue(p), style: amountStyle),
              Text(l10n.scheduleInterestValue(i), style: amountStyle),
            ],
          ),
        ],
      );
    } else {
      content = Row(
        children: [
          Expanded(flex: _labelFlex, child: labelCell),
          amount(p),
          amount(i),
          amount(b),
        ],
      );
    }

    final total = principal + interest;
    final bar = showBar && total > 0
        ? Padding(
            padding: const EdgeInsets.only(top: Gap.s),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(Radii.pill),
              child: SizedBox(
                height: 6,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (principal > 0)
                      Expanded(
                        flex: (principal / total * 1000).round().clamp(1, 1000),
                        child: ColoredBox(color: colors.chartColor(0)),
                      ),
                    if (interest > 0)
                      Expanded(
                        flex: (interest / total * 1000).round().clamp(1, 1000),
                        child: ColoredBox(color: colors.chartColor(2)),
                      ),
                  ],
                ),
              ),
            ),
          )
        : null;

    Widget row = Padding(
      padding: EdgeInsetsDirectional.fromSTEB(
        Gap.l + (indented ? Gap.l : 0),
        Gap.s,
        Gap.l,
        Gap.s,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [content, ?bar],
      ),
    );
    if (onTap != null) {
      row = InkWell(onTap: onTap, child: row);
    }

    final semanticsLabel = l10n.scheduleRowSemantics(
      note == null ? label : '$label, $note',
      p,
      i,
      b,
    );
    return Semantics(
      container: true,
      button: onTap != null,
      expanded: expanded,
      label: semanticsLabel,
      hint: expanded == null
          ? null
          : (expanded! ? l10n.scheduleHideMonths : l10n.scheduleShowMonths),
      excludeSemantics: true,
      onTap: onTap,
      child: DecoratedBox(
        decoration: _frame(context),
        child: DecoratedBox(
          decoration: BoxDecoration(
            border: Border(
              top: BorderSide(color: theme.colorScheme.outlineVariant),
            ),
            color: indented ? theme.colorScheme.surfaceContainerLow : null,
          ),
          child: row,
        ),
      ),
    );
  }
}
