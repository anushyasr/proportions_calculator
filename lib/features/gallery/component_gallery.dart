import 'package:material_ui/material_ui.dart';

import '../../core/format/app_number_format.dart';
import '../../core/format/number_style.dart';
import '../../core/settings/settings_scope.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/widgets/app_number_field.dart';
import '../../core/widgets/brand_mark.dart';
import '../../core/widgets/calculator_layout.dart';
import '../../core/widgets/change_badge.dart';
import '../../core/widgets/choice_segment.dart';
import '../../core/widgets/donut_chart.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/inline_message.dart';
import '../../core/widgets/more_options.dart';
import '../../core/widgets/result_hero.dart';
import '../../core/widgets/section_card.dart';
import '../../core/widgets/square_icon_button.dart';
import '../../core/widgets/stat_tile.dart';
import '../../core/widgets/unit_number_field.dart';
import '../../core/tools/tool_category.dart';

/// Debug-only: every shared component in every variant and state. Strings
/// here are intentionally not localised (developer tool, never shipped).
class ComponentGallery extends StatefulWidget {
  const ComponentGallery({super.key});

  @override
  State<ComponentGallery> createState() => _ComponentGalleryState();
}

class _ComponentGalleryState extends State<ComponentGallery> {
  String _mode = 'a';
  bool _percent = true;
  List<double> _donut = const [60, 25, 15];

  @override
  Widget build(BuildContext context) {
    final f = context.numberFormat;
    final colors = context.appColors;
    final theme = Theme.of(context);

    Widget h(String t) => Padding(
      padding: const EdgeInsets.only(top: Gap.x3 - Gap.s, bottom: Gap.s),
      child: Text(t, style: theme.textTheme.titleMedium),
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Component gallery')),
      body: ListView(
        padding: const EdgeInsets.all(Gap.l),
        children: [
          h('BrandMark'),
          const Wrap(
            spacing: Gap.l,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              BrandMark(size: 40),
              BrandMark(size: 96),
              BrandMark(size: 96, monochrome: true),
            ],
          ),

          h('SectionCard'),
          const SectionCard(title: 'With title', child: Text('Body text')),
          const SizedBox(height: Gap.s),
          SectionCard(
            title: 'With action',
            trailing: TextButton(onPressed: () {}, child: const Text('Reset')),
            child: const Text('Body text'),
          ),
          const SizedBox(height: Gap.s),
          const SectionCard(child: Text('No title')),

          h('ResultHero'),
          ResultHero(
            label: 'Monthly instalment',
            value: f.currencyAmount(8678.23),
            subLine: 'for 240 months · total ${f.currencyAmount(2082775.76)}',
            trailing: const DonutChart.compact(
              values: [48, 52],
              semanticsLabel: 'Principal 48 percent, interest 52 percent',
            ),
          ),
          const SizedBox(height: Gap.m),
          ResultHero(
            label: 'New price',
            value: f.currencyAmount(112.5),
            badge: ChangeBadge(value: 12.5, text: f.signedPercent(12.5)),
          ),
          const SizedBox(height: Gap.m),
          ResultHero(
            label: 'Change',
            value: f.signedPercent(-12.5),
            valueIcon: Icons.arrow_downward,
          ),
          const SizedBox(height: Gap.m),
          ResultHero(
            label: 'Very large value',
            value: f.currencyAmount(123456789012.34),
          ),

          h('Hero and tool-tint tokens'),
          _Swatches(colors: colors),

          h('App-bar icon buttons'),
          Row(
            children: [
              SquareIconButton(
                icon: Icons.arrow_back,
                tooltip: 'Back',
                onPressed: () {},
              ),
              const SizedBox(width: Gap.s),
              SquareIconButton(
                icon: Icons.star_outline,
                selectedIcon: Icons.star,
                isSelected: true,
                tooltip: 'Favourite',
                onPressed: () {},
              ),
              const SizedBox(width: Gap.s),
              SquareIconButton(
                icon: Icons.settings_outlined,
                tooltip: 'Settings',
                onPressed: () {},
              ),
            ],
          ),

          h('StatRow (2, 3 and 4 tiles)'),
          SectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                StatRow(
                  children: [
                    StatTile(
                      dot: colors.chartColor(0),
                      label: 'Principal · 48%',
                      value: f.currencyAmount(1000000),
                    ),
                    StatTile(
                      dot: colors.chartColor(2),
                      label: 'Interest · 52%',
                      value: f.currencyAmount(1082775.76),
                    ),
                  ],
                ),
                const SizedBox(height: Gap.l),
                StatRow(
                  children: [
                    StatTile(label: 'Initial', value: f.currencyAmount(100)),
                    StatTile(
                      label: 'Change',
                      value: f.signedAmount(-12.5, withCurrency: true),
                    ),
                    StatTile(label: 'Multiplier', value: f.multiplier(0.875)),
                  ],
                ),
                const SizedBox(height: Gap.l),
                StatRow(
                  children: [
                    StatTile(label: 'One', value: f.plain(1)),
                    StatTile(label: 'Two', value: f.plain(2.5)),
                    StatTile(label: 'Three', value: f.plain(3.1416)),
                    StatTile(
                      label: 'Four',
                      value: f.currencyAmount(4000000),
                      valueColor: colors.gain,
                    ),
                  ],
                ),
              ],
            ),
          ),

          h('ChangeBadge: gain, loss, neutral'),
          Wrap(
            spacing: Gap.s,
            runSpacing: Gap.s,
            children: [
              ChangeBadge(value: 12.5, text: f.signedPercent(12.5)),
              ChangeBadge(value: -3.1, text: f.signedPercent(-3.1)),
              ChangeBadge(value: 0, text: f.signedPercent(0)),
              ChangeBadge(
                value: 250,
                text: f.signedAmount(250, withCurrency: true),
              ),
              ChangeBadge(
                value: -1000,
                text: f.signedAmount(-1000, withCurrency: true),
              ),
            ],
          ),

          h('ChoiceSegment'),
          ChoiceSegment<String>(
            selected: _mode,
            onChanged: (v) => setState(() => _mode = v),
            options: const [
              ChoiceOption('a', 'Compare values'),
              ChoiceOption('b', 'Target %'),
            ],
          ),
          const SizedBox(height: Gap.s),
          ChoiceSegment<String>(
            selected: _mode,
            onChanged: (v) => setState(() => _mode = v),
            options: const [
              ChoiceOption('a', 'Years', icon: Icons.calendar_today),
              ChoiceOption('b', 'Months', icon: Icons.date_range),
              ChoiceOption('c', 'Days', icon: Icons.today),
            ],
          ),

          h('InlineMessage'),
          const InlineMessage(text: 'Rates are annual and compounded monthly.'),
          const SizedBox(height: Gap.s),
          const InlineMessage(
            text: 'Total is 98%. Adjust values to equal 100%.',
            kind: MessageKind.warning,
          ),
          const SizedBox(height: Gap.s),
          const InlineMessage(
            text: 'Target % can’t be below −100%.',
            kind: MessageKind.error,
          ),

          h('DonutChart + legend'),
          SectionCard(
            child: Column(
              children: [
                DonutChart(
                  values: _donut,
                  semanticsLabel: 'Split chart',
                  center: Text(
                    f.currencyAmount(2082775.76, decimals: 0),
                    style: theme.textTheme.titleMedium,
                    textAlign: TextAlign.center,
                  ),
                ),
                const SizedBox(height: Gap.l),
                DonutLegend(
                  items: [
                    for (var i = 0; i < _donut.length; i++)
                      LegendItem(
                        label: 'Series ${i + 1}',
                        color: colors.chartColor(i),
                        value: f.percent(_donut[i], decimals: 0),
                      ),
                  ],
                ),
                const SizedBox(height: Gap.s),
                Wrap(
                  spacing: Gap.s,
                  children: [
                    OutlinedButton(
                      onPressed: () =>
                          setState(() => _donut = const [60, 25, 15]),
                      child: const Text('3 slices'),
                    ),
                    OutlinedButton(
                      onPressed: () => setState(
                        () => _donut = const [30, 20, 15, 10, 10, 5, 5, 5],
                      ),
                      child: const Text('8 slices'),
                    ),
                    OutlinedButton(
                      onPressed: () => setState(() => _donut = const [0, 0]),
                      child: const Text('Empty'),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: Gap.s),
          const Text('Chart palette'),
          const SizedBox(height: Gap.s),
          Wrap(
            spacing: Gap.s,
            children: [
              for (var i = 0; i < colors.chart.length; i++)
                CircleAvatar(
                  radius: 14,
                  backgroundColor: colors.chartColor(i),
                  child: Text('${i + 1}', style: theme.textTheme.labelSmall),
                ),
            ],
          ),

          h('CalculatorLayout (1 column below 720 dp, 2 above)'),
          const SizedBox(height: 420, child: _LayoutDemo()),

          h('MoreOptions'),
          const SectionCard(
            child: MoreOptions(
              children: [AppNumberField(label: 'An optional input')],
            ),
          ),

          h('UnitNumberField (% | amount)'),
          UnitNumberField(
            label: 'Fee',
            initialValue: 0.5,
            isPercent: _percent,
            onUnitChanged: (v) => setState(() => _percent = v),
          ),

          h('"See result" pill (results below the fold)'),
          const SizedBox(height: 260, child: _PillDemo()),

          h('EmptyState'),
          const SectionCard(child: EmptyState()),

          h('Buttons & chips'),
          Wrap(
            spacing: Gap.s,
            runSpacing: Gap.s,
            children: [
              FilledButton(onPressed: () {}, child: const Text('Filled')),
              const FilledButton(onPressed: null, child: Text('Disabled')),
              OutlinedButton(onPressed: () {}, child: const Text('Outlined')),
              TextButton(onPressed: () {}, child: const Text('Text')),
              const Chip(label: Text('Chip')),
              ChoiceChip(
                label: const Text('All'),
                selected: true,
                showCheckmark: false,
                labelStyle: TextStyle(color: theme.colorScheme.onPrimary),
                onSelected: (_) {},
              ),
              ChoiceChip(
                label: const Text('Loans'),
                selected: false,
                showCheckmark: false,
                onSelected: (_) {},
              ),
            ],
          ),
          const SizedBox(height: Gap.s),
          SwitchListTile(
            value: true,
            onChanged: (_) {},
            title: const Text('Switch'),
          ),
          SwitchListTile(
            value: false,
            onChanged: (_) {},
            title: const Text('Switch off'),
          ),

          h('AppNumberField: states'),
          const _FieldStates(),

          for (final style in NumberStyle.values) ...[
            h(
              'AppNumberField: ${style == NumberStyle.auto ? 'Auto (device)' : style.example}',
            ),
            NumberFormatOverride(
              format: AppNumberFormat.resolve(
                deviceLocale: 'en-US',
                style: style == NumberStyle.auto ? NumberStyle.auto : style,
                currency: const CurrencyChoice.code('EUR'),
              ),
              child: Builder(
                builder: (context) => AppNumberField(
                  key: ValueKey(style),
                  label: 'Amount',
                  initialValue: 1234567.89,
                  maxDecimals: 2,
                  allowNegative: true,
                  currency: true,
                ),
              ),
            ),
          ],
          const SizedBox(height: Gap.x4),
        ],
      ),
    );
  }
}

class _FieldStates extends StatelessWidget {
  const _FieldStates();

  @override
  Widget build(BuildContext context) {
    return const Column(
      children: [
        AppNumberField(label: 'Empty'),
        SizedBox(height: Gap.m),
        AppNumberField(label: 'Filled', initialValue: 1000000),
        SizedBox(height: Gap.m),
        AppNumberField(
          label: 'Rate',
          initialValue: 8.5,
          suffix: '%',
          maxDecimals: 2,
          helperText: 'Annual rate',
        ),
        SizedBox(height: Gap.m),
        AppNumberField(
          label: 'Tenure',
          initialValue: 20,
          suffix: 'yrs',
          maxDecimals: 0,
        ),
        SizedBox(height: Gap.m),
        AppNumberField(
          label: 'Min 0, max 100 (value 150)',
          initialValue: 150,
          min: 0,
          max: 100,
        ),
        SizedBox(height: Gap.m),
        AppNumberField(
          label: 'Caller error',
          initialValue: 5,
          errorText: 'Something is wrong',
        ),
        SizedBox(height: Gap.m),
        AppNumberField(
          label: 'Negative allowed',
          initialValue: -2500.5,
          allowNegative: true,
          prefix: '×',
          textInputAction: TextInputAction.done,
        ),
        SizedBox(height: Gap.m),
        AppNumberField(label: 'Disabled', initialValue: 42, enabled: false),
      ],
    );
  }
}

class _LayoutDemo extends StatelessWidget {
  const _LayoutDemo();

  @override
  Widget build(BuildContext context) {
    Widget block(String label, double height) => SectionCard(
      child: SizedBox(
        height: height,
        child: Center(child: Text(label)),
      ),
    );
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border.all(color: Theme.of(context).colorScheme.outline),
        borderRadius: BorderRadius.circular(Radii.card),
      ),
      child: CalculatorLayout(
        mode: ChoiceSegment<String>(
          selected: 'a',
          onChanged: (_) {},
          options: const [
            ChoiceOption('a', 'Mode A'),
            ChoiceOption('b', 'Mode B'),
          ],
        ),
        inputs: Column(
          children: [
            const AppNumberField(label: 'Input 1'),
            const SizedBox(height: Gap.m),
            const AppNumberField(label: 'Input 2'),
            const SizedBox(height: Gap.m),
            block('More inputs', 160),
          ],
        ),
        results: block('Results', 200),
      ),
    );
  }
}

class _PillDemo extends StatelessWidget {
  const _PillDemo();

  @override
  Widget build(BuildContext context) => const CalculatorLayout(
    jumpToResult: true,
    jumpValue: '46.67',
    inputs: SectionCard(
      child: SizedBox(height: 320, child: Center(child: Text('Inputs'))),
    ),
    results: SectionCard(
      child: SizedBox(height: 160, child: Center(child: Text('Results'))),
    ),
  );
}

/// Swatches of the hero tokens and the four tool tints.
class _Swatches extends StatelessWidget {
  const _Swatches({required this.colors});

  final AppColors colors;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    Widget chip(String label, Color bg, Color fg) => Container(
      padding: const EdgeInsets.symmetric(horizontal: Gap.m, vertical: Gap.s),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(Radii.input),
      ),
      child: Text(
        label,
        style: theme.textTheme.labelMedium?.copyWith(color: fg),
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: Gap.s,
          runSpacing: Gap.s,
          children: [
            chip('heroContainer / onHero', colors.heroContainer, colors.onHero),
            chip('onHeroMuted', colors.heroContainer, colors.onHeroMuted),
            chip('heroTrack', colors.heroTrack, colors.onHero),
            chip('heroRing', colors.heroRing, colors.heroContainer),
          ],
        ),
        const SizedBox(height: Gap.m),
        for (final c in ToolCategory.values) ...[
          Builder(
            builder: (context) {
              final t = colors.tint(c);
              return Container(
                padding: const EdgeInsets.all(Gap.m),
                decoration: BoxDecoration(
                  color: t.tile,
                  borderRadius: BorderRadius.circular(Radii.tile),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: t.badge,
                        borderRadius: BorderRadius.circular(Radii.iconButton),
                      ),
                      child: Icon(c.icon, color: t.onBadge),
                    ),
                    const SizedBox(width: Gap.m),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(c.name, style: theme.textTheme.titleMedium),
                          Text(
                            'Muted description text',
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: t.onTileMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
          const SizedBox(height: Gap.s),
        ],
      ],
    );
  }
}
