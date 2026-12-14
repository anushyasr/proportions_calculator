import 'package:material_ui/material_ui.dart';

import '../../../core/format/app_number_format.dart';
import '../../../core/settings/settings_scope.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_number_field.dart';
import '../../../core/widgets/calculator_layout.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/inline_message.dart';
import '../../../core/widgets/result_hero.dart';
import '../../../core/widgets/section_card.dart';
import '../../../core/widgets/stat_tile.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/proportion.dart' as domain;
import 'rule_of_three_form.dart';

const int _maxDecimals = 6;

String _termName(AppLocalizations l10n, domain.ProportionTerm t) => switch (t) {
  domain.ProportionTerm.a => l10n.ruleTermA,
  domain.ProportionTerm.b => l10n.ruleTermB,
  domain.ProportionTerm.c => l10n.ruleTermC,
  domain.ProportionTerm.d => l10n.ruleTermD,
};

/// Rule of three: A : B = C : D with one value missing.
class RuleOfThreeScreen extends StatefulWidget {
  const RuleOfThreeScreen({super.key, this.form});

  /// Given by the shell; without it the screen owns its form.
  final RuleOfThreeForm? form;

  @override
  State<RuleOfThreeScreen> createState() => _RuleOfThreeScreenState();
}

class _RuleOfThreeScreenState extends State<RuleOfThreeScreen> {
  late final RuleOfThreeForm _form = widget.form ?? RuleOfThreeForm();

  @override
  void dispose() {
    if (widget.form == null) _form.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ListenableBuilder(
      listenable: _form,
      builder: (context, _) {
        final outcome = domain.solve(_form.a, _form.b, _form.c, _form.d);
        return CalculatorLayout(
          inputs: SectionCard(
            title: l10n.inputsTitle,
            trailing: TextButton(
              onPressed: _form.isDefault ? null : _form.reset,
              child: Text(l10n.actionReset),
            ),
            child: _Inputs(
              form: _form,
              solved: outcome is domain.ProportionSolved ? outcome : null,
            ),
          ),
          results: _results(l10n, outcome),
        );
      },
    );
  }

  Widget _results(AppLocalizations l10n, domain.ProportionOutcome outcome) {
    switch (outcome) {
      case domain.ProportionSolved():
        return _Results(form: _form, solved: outcome);
      case domain.ProportionFailure(:final error):
        switch (error) {
          case domain.ProportionError.allFilled:
            return SectionCard(child: InlineMessage(text: l10n.ruleAllFilled));
          case domain.ProportionError.cannotSolve:
            final missing = [
              for (final t in domain.ProportionTerm.values)
                if (_form.valueOf(t) == null) t,
            ];
            final divisor = missing.length == 1
                ? domain.divisorOf(missing.single)
                : null;
            final zero = divisor != null && _form.valueOf(divisor) == 0;
            return SectionCard(
              child: InlineMessage(
                kind: MessageKind.warning,
                text: zero
                    ? l10n.ruleDivideByZero(_termName(l10n, divisor))
                    : l10n.errorTooLarge,
              ),
            );
          case domain.ProportionError.tooFewValues:
            final filled = [
              for (final t in domain.ProportionTerm.values)
                if (_form.valueOf(t) != null) t,
            ].length;
            return SectionCard(
              child: EmptyState(message: l10n.ruleEmptyMore(3 - filled)),
            );
        }
    }
  }
}

class _Inputs extends StatelessWidget {
  const _Inputs({required this.form, required this.solved});

  final RuleOfThreeForm form;
  final domain.ProportionSolved? solved;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final f = context.numberFormat;
    final rev = form.revision;

    Widget field(domain.ProportionTerm t, {required bool last}) {
      final isSolved = solved?.missing == t;
      final name = _termName(l10n, t);
      return AppNumberField(
        key: ValueKey('rule-${t.name}-$rev'),
        label: isSolved ? l10n.ruleTermSolved(name) : name,
        maxDecimals: _maxDecimals,
        initialValue: form.valueOf(t),
        highlighted: isSolved,
        hintText: isSolved
            ? f.plain(solved!.value, maxDecimals: _maxDecimals)
            : null,
        textInputAction: last ? TextInputAction.done : TextInputAction.next,
        onChanged: (v) => form.setTerm(t, v),
      );
    }

    final a = field(domain.ProportionTerm.a, last: false);
    final b = field(domain.ProportionTerm.b, last: false);
    final c = field(domain.ProportionTerm.c, last: false);
    final d = field(domain.ProportionTerm.d, last: true);

    // Symbols are visual only: the field labels carry the meaning.
    Widget symbol(String text, {bool aligned = true}) => ExcludeSemantics(
      child: Padding(
        padding: EdgeInsets.fromLTRB(Gap.s, aligned ? Gap.m : 0, Gap.s, 0),
        child: Text(
          text,
          style: theme.textTheme.titleLarge?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ),
    );

    Widget pair(Widget x, Widget y) => Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: x),
        symbol(':'),
        Expanded(child: y),
      ],
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.ruleHelp,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: Gap.l),
        LayoutBuilder(
          builder: (context, constraints) {
            final scale = MediaQuery.textScalerOf(context).scale(1);
            if (constraints.maxWidth / scale >= 520) {
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: a),
                  symbol(':'),
                  Expanded(child: b),
                  symbol('='),
                  Expanded(child: c),
                  symbol(':'),
                  Expanded(child: d),
                ],
              );
            }
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                pair(a, b),
                Center(child: symbol('=', aligned: false)),
                pair(c, d),
              ],
            );
          },
        ),
      ],
    );
  }
}

class _Results extends StatelessWidget {
  const _Results({required this.form, required this.solved});

  final RuleOfThreeForm form;
  final domain.ProportionSolved solved;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final f = context.numberFormat;
    final missing = solved.missing;
    final term = _termName(l10n, missing);

    double valueOf(domain.ProportionTerm t) =>
        t == missing ? solved.value : form.valueOf(t)!;
    String text(domain.ProportionTerm t) =>
        f.plain(valueOf(t), maxDecimals: _maxDecimals);

    final a = valueOf(domain.ProportionTerm.a);
    final b = valueOf(domain.ProportionTerm.b);
    final c = valueOf(domain.ProportionTerm.c);
    final d = valueOf(domain.ProportionTerm.d);
    final value = text(missing);

    // D = B × C ÷ A, and the same shape for the others: the two terms that
    // multiply, then the one that divides.
    const t = domain.ProportionTerm.values;
    final divisor = domain.divisorOf(missing);
    final (x, y) = switch (missing) {
      domain.ProportionTerm.a || domain.ProportionTerm.d => (t[1], t[2]),
      domain.ProportionTerm.b || domain.ProportionTerm.c => (t[0], t[3]),
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ResultHero(
          label: l10n.ruleHeroLabel(term),
          value: value,
          semanticsLabel: l10n.ruleHeroSemantics(term, value),
          subLine: l10n.ruleProportion(
            text(domain.ProportionTerm.a),
            text(domain.ProportionTerm.b),
            text(domain.ProportionTerm.c),
            text(domain.ProportionTerm.d),
          ),
        ),
        const SizedBox(height: Gap.m),
        StatRow(
          children: [
            StatTile(label: l10n.ruleStatRatio, value: _ratio(l10n, f, a, b)),
            StatTile(label: l10n.ruleStatScale, value: _scale(f, a, b, c, d)),
          ],
        ),
        const SizedBox(height: Gap.m),
        SectionCard(
          title: l10n.ruleHowTitle,
          child: Text(
            l10n.ruleSolvedLine(
              term,
              _termName(l10n, x),
              _termName(l10n, y),
              _termName(l10n, divisor),
              text(x),
              text(y),
              text(divisor),
            ),
            style: theme.textTheme.bodyMedium,
          ),
        ),
      ],
    );
  }

  /// `1 : 2` for whole numbers, `1 : 2.5` otherwise, `–` when A is 0.
  static String _ratio(
    AppLocalizations l10n,
    AppNumberFormat f,
    double a,
    double b,
  ) {
    final simple = domain.simplifyRatio(a, b);
    if (simple != null) {
      return l10n.ruleRatioValue(
        f.plain(simple.$1, maxDecimals: 0),
        f.plain(simple.$2, maxDecimals: 0),
      );
    }
    if (a == 0) return '–';
    return l10n.ruleRatioValue(
      f.plain(1, maxDecimals: 0),
      f.plain(b / a, maxDecimals: _maxDecimals),
    );
  }

  /// C ÷ A: how many times bigger the second pair is. D ÷ B gives the same
  /// number, and is used when A is 0.
  static String _scale(
    AppNumberFormat f,
    double a,
    double b,
    double c,
    double d,
  ) {
    final v = a != 0 ? c / a : (b != 0 ? d / b : null);
    if (v == null || !v.isFinite) return '–';
    return f.multiplier(v, decimals: 3);
  }
}
