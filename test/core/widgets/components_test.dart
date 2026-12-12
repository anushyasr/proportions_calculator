import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:proportions_calculator/core/theme/app_colors.dart';
import 'package:proportions_calculator/core/theme/app_spacing.dart';
import 'package:proportions_calculator/core/widgets/app_number_field.dart';
import 'package:proportions_calculator/core/widgets/change_badge.dart';
import 'package:proportions_calculator/core/widgets/choice_segment.dart';
import 'package:proportions_calculator/core/widgets/donut_chart.dart';
import 'package:proportions_calculator/core/widgets/empty_state.dart';
import 'package:proportions_calculator/core/widgets/inline_message.dart';
import 'package:proportions_calculator/core/widgets/result_hero.dart';
import 'package:proportions_calculator/core/widgets/section_card.dart';
import 'package:proportions_calculator/core/widgets/square_icon_button.dart';
import 'package:proportions_calculator/core/widgets/stat_tile.dart';

import '../../helpers/pump_app.dart';

Future<void> pump(
  WidgetTester t,
  Widget child, {
  ThemeMode mode = ThemeMode.light,
  double width = 360,
  double textScale = 1,
}) async {
  setScreen(t, Size(width, 800), textScale: textScale);
  final settings = await memorySettings();
  await t.pumpWidget(
    scopedApp(
      settings,
      Scaffold(
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(Gap.l),
          child: child,
        ),
      ),
    ),
  );
  // scopedApp reads the theme mode from settings: force it.
  await settings.setThemeMode(mode);
  await t.pumpAndSettle();
}

void main() {
  final components = <String, Widget Function()>{
    'SectionCard': () => const SectionCard(
      title: 'A title that may need to wrap onto a second line',
      trailing: Text('Reset'),
      child: Text('Body text'),
    ),
    'ResultHero': () => const ResultHero(
      label: 'Monthly instalment',
      value: r'$8,678,678,678.23',
      subLine: r'for 240 months · total $2,082,775.76',
      trailing: DonutChart.compact(
        values: [48, 52],
        semanticsLabel: 'Principal 48 percent, interest 52 percent',
      ),
    ),
    'ResultHero with badge': () => const ResultHero(
      label: 'New price',
      value: r'$112.50',
      badge: ChangeBadge(value: 12.5, text: '+12.50%'),
    ),
    'ResultHero with icon': () => const ResultHero(
      label: 'Change',
      value: '−12.50%',
      valueIcon: Icons.arrow_downward,
    ),
    'StatRow': () => const StatRow(
      children: [
        StatTile(
          label: 'Principal · 48%',
          value: r'$1,000,000.00',
          dot: Colors.pink,
        ),
        StatTile(label: 'Interest · 52%', value: r'$1,082,775.76'),
        StatTile(label: 'Multiplier', value: '0.875×'),
      ],
    ),
    'AppNumberField': () => const Column(
      children: [
        AppNumberField(
          label: 'Amount',
          initialValue: 1234567.89,
          currency: true,
        ),
        SizedBox(height: Gap.m),
        AppNumberField(label: 'Solved', highlighted: true, hintText: '42'),
      ],
    ),
    'ChoiceSegment': () => ChoiceSegment<int>(
      selected: 1,
      onChanged: (_) {},
      options: const [
        ChoiceOption(1, 'Compare prices'),
        ChoiceOption(2, 'Apply a % change'),
      ],
    ),
    'Chips': () => Wrap(
      spacing: Gap.s,
      children: [
        ChoiceChip(
          label: const Text('All'),
          selected: true,
          onSelected: (_) {},
        ),
        ChoiceChip(
          label: const Text('Loans'),
          selected: false,
          onSelected: (_) {},
        ),
        ActionChip(label: const Text('+10%'), onPressed: () {}),
      ],
    ),
    'DonutChart': () => const DonutChart(
      values: [60, 25, 15],
      semanticsLabel: 'Split',
      center: Text(r'$2,082,775'),
    ),
    'DonutChart.compact': () => const DonutChart.compact(
      values: [48, 52],
      semanticsLabel: 'Principal 48 percent, interest 52 percent',
    ),
    'SquareIconButton': () => Row(
      children: [
        SquareIconButton(
          icon: Icons.arrow_back,
          tooltip: 'Back',
          onPressed: () {},
        ),
        SquareIconButton(
          icon: Icons.star_outline,
          selectedIcon: Icons.star,
          isSelected: true,
          tooltip: 'Favourite',
          onPressed: () {},
        ),
      ],
    ),
    'InlineMessage': () => const Column(
      children: [
        InlineMessage(text: 'Rates are annual and compounded monthly.'),
        InlineMessage(text: 'Total is 98%.', kind: MessageKind.warning),
        InlineMessage(
          text: 'Target % is below −100%.',
          kind: MessageKind.error,
        ),
      ],
    ),
    'EmptyState': () => const EmptyState(),
    'ChangeBadge': () => const Wrap(
      children: [
        ChangeBadge(value: 12.5, text: '+12.50%'),
        ChangeBadge(value: -3.1, text: '−3.10%'),
        ChangeBadge(value: 0, text: '0.00%'),
      ],
    ),
  };

  for (final MapEntry(key: name, value: build) in components.entries) {
    for (final mode in [ThemeMode.light, ThemeMode.dark]) {
      testWidgets(
        '$name builds without overflow at 2.0× on 360 dp (${mode.name})',
        (t) async {
          await pump(t, build(), mode: mode, textScale: 2);
          expect(t.takeException(), isNull);
        },
      );
    }
  }

  group('SectionCard', () {
    for (final mode in [ThemeMode.light, ThemeMode.dark]) {
      testWidgets('is borderless, radius 24, no elevation (${mode.name})', (
        t,
      ) async {
        await pump(t, const SectionCard(child: Text('x')), mode: mode);
        final card = t.widget<Card>(find.byType(Card));
        final scheme = Theme.of(t.element(find.byType(Card))).colorScheme;
        final shape =
            Theme.of(t.element(find.byType(Card))).cardTheme.shape!
                as RoundedRectangleBorder;
        expect(shape.side, BorderSide.none);
        expect(shape.borderRadius, BorderRadius.circular(24));
        expect(card.elevation ?? 0, 0);
        expect(
          Theme.of(t.element(find.byType(Card))).cardTheme.color,
          scheme.surfaceContainerLowest,
        );
      });
    }
  });

  group('ResultHero', () {
    for (final mode in [ThemeMode.light, ThemeMode.dark]) {
      testWidgets('is a solid hero card with onHero text (${mode.name})', (
        t,
      ) async {
        await pump(
          t,
          const ResultHero(label: 'Label', value: '1,234', subLine: 'sub'),
          mode: mode,
        );
        final colors = Theme.of(t.element(find.byType(ResultHero)))
            .extension<AppColors>()!;
        final box = t.widget<Container>(
          find
              .descendant(
                of: find.byType(ResultHero),
                matching: find.byType(Container),
              )
              .first,
        );
        final deco = box.decoration! as BoxDecoration;
        expect(deco.color, colors.heroContainer);
        expect(deco.borderRadius, BorderRadius.circular(Radii.hero));
        expect(t.widget<Text>(find.text('1,234')).style!.color, colors.onHero);
        expect(
          t.widget<Text>(find.text('1,234')).style!.fontWeight,
          FontWeight.w800,
        );
        expect(
          t.widget<Text>(find.text('Label')).style!.color,
          colors.onHeroMuted,
        );
        expect(
          t.widget<Text>(find.text('sub')).style!.color,
          colors.onHeroMuted,
        );
      });
    }

    testWidgets('trailing is hidden below 340 dp of card width', (t) async {
      const hero = ResultHero(
        label: 'L',
        value: '1',
        trailing: SizedBox(key: Key('trail'), width: 84, height: 84),
      );
      await pump(t, hero, width: 400);
      expect(find.byKey(const Key('trail')), findsOneWidget);
      await pump(t, hero, width: 320);
      expect(find.byKey(const Key('trail')), findsNothing);
    });

    testWidgets('gain and loss show the value in onHero with an arrow', (
      t,
    ) async {
      await pump(
        t,
        const ResultHero(
          label: 'Change',
          value: '+5%',
          valueIcon: Icons.arrow_upward,
        ),
      );
      final colors = Theme.of(t.element(find.byType(ResultHero)))
          .extension<AppColors>()!;
      expect(find.byIcon(Icons.arrow_upward), findsOneWidget);
      expect(
        t.widget<Icon>(find.byIcon(Icons.arrow_upward)).color,
        colors.onHero,
      );
    });

    testWidgets('semantics read "label: value"', (t) async {
      final handle = t.ensureSemantics();
      await pump(t, const ResultHero(label: 'Change', value: '+5%'));
      expect(find.bySemanticsLabel('Change: +5%'), findsOneWidget);
      handle.dispose();
    });
  });

  group('StatTile', () {
    testWidgets('is a borderless radius-20 tile with an optional dot', (
      t,
    ) async {
      await pump(
        t,
        const StatTile(label: 'Principal', value: '1', dot: Colors.pink),
      );
      final tile = t.widget<Container>(
        find
            .descendant(
              of: find.byType(StatTile),
              matching: find.byType(Container),
            )
            .first,
      );
      final deco = tile.decoration! as BoxDecoration;
      expect(deco.border, isNull);
      expect(deco.borderRadius, BorderRadius.circular(20));
      expect(
        find.descendant(
          of: find.byType(StatTile),
          matching: find.byWidgetPredicate(
            (w) =>
                w is Container &&
                w.decoration is BoxDecoration &&
                (w.decoration! as BoxDecoration).shape == BoxShape.circle,
          ),
        ),
        findsOneWidget,
      );
    });
  });

  group('ChoiceSegment', () {
    for (final mode in [ThemeMode.light, ThemeMode.dark]) {
      testWidgets('selected segment is a primary pill, 44 dp or taller '
          '(${mode.name})', (t) async {
        int picked = 1;
        await pump(
          t,
          ChoiceSegment<int>(
            selected: picked,
            onChanged: (v) => picked = v,
            options: const [ChoiceOption(1, 'One'), ChoiceOption(2, 'Two')],
          ),
          mode: mode,
        );
        final seg = find.byType(ChoiceSegment<int>);
        expect(t.getSize(seg).height, greaterThanOrEqualTo(44));
        final scheme = Theme.of(t.element(seg)).colorScheme;
        Material pill(String label) => t.widget<Material>(
          find
              .ancestor(of: find.text(label), matching: find.byType(Material))
              .first,
        );
        expect(pill('One').color, scheme.primary);
        expect(pill('One').shape, isA<StadiumBorder>());
        expect(pill('Two').color, Colors.transparent);
        expect(t.widget<Text>(find.text('One')).style!.color, scheme.onPrimary);
        await t.tap(find.text('Two'));
        expect(picked, 2);
      });
    }
  });

  group('StatRow', () {
    testWidgets('tiles of one line share the height of the tallest', (t) async {
      await pump(
        t,
        const StatRow(
          minTileWidth: 150,
          children: [
            StatTile(label: 'Short', value: '1'),
            StatTile(
              label: 'A much longer label that wraps over several lines',
              value: '2',
            ),
            StatTile(label: 'Third', value: '3'),
          ],
        ),
      );
      final tiles = find.byType(StatTile);
      final heights = [
        for (var i = 0; i < 3; i++) t.getSize(tiles.at(i)).height,
      ];
      // Tiles 0 and 1 share a line; tile 2 is alone on the next.
      expect(heights[0], heights[1]);
      expect(heights[0], greaterThan(heights[2]));
      // The short last line keeps the same tile width.
      expect(t.getSize(tiles.at(2)).width, t.getSize(tiles.at(0)).width);
    });
  });

  group('SquareIconButton', () {
    testWidgets('is 44 dp with a 48 dp touch target', (t) async {
      await pump(
        t,
        SquareIconButton(
          icon: Icons.settings_outlined,
          tooltip: 'Settings',
          onPressed: () {},
        ),
      );
      final button = find.byType(IconButton);
      // The touch target is padded to 48; the visible square is 44.
      final style = t.widget<IconButton>(button).style!;
      expect(style.fixedSize!.resolve({}), const Size.square(44));
      expect(t.getSize(button).shortestSide, greaterThanOrEqualTo(48));
      expect(
        t.getSize(find.byType(SquareIconButton)).shortestSide,
        greaterThanOrEqualTo(48),
      );
    });
  });

  group('DonutChart.compact', () {
    testWidgets('is 84 dp, ring only, with the semantics label', (t) async {
      final handle = t.ensureSemantics();
      await pump(
        t,
        const DonutChart.compact(
          values: [48, 52],
          semanticsLabel: 'Principal 48 percent, interest 52 percent',
        ),
      );
      expect(t.getSize(find.byType(DonutChart)), const Size.square(84));
      expect(
        find.descendant(
          of: find.byType(DonutChart),
          matching: find.byType(Text),
        ),
        findsNothing,
      );
      expect(
        find.bySemanticsLabel('Principal 48 percent, interest 52 percent'),
        findsOneWidget,
      );
      handle.dispose();
    });
  });

  group('AppNumberField', () {
    for (final mode in [ThemeMode.light, ThemeMode.dark]) {
      testWidgets('is filled with surfaceContainer; focus is a 2 dp primary '
          'border (${mode.name})', (t) async {
        await pump(t, const AppNumberField(label: 'Amount'), mode: mode);
        final theme = Theme.of(t.element(find.byType(AppNumberField)));
        final decoration = theme.inputDecorationTheme;
        expect(decoration.filled, isTrue);
        expect(decoration.fillColor, theme.colorScheme.surfaceContainer);
        final rest = decoration.enabledBorder! as OutlineInputBorder;
        expect(rest.borderSide, BorderSide.none);
        final focus = decoration.focusedBorder! as OutlineInputBorder;
        expect(focus.borderSide.width, 2);
        expect(focus.borderSide.color, theme.colorScheme.primary);
        expect(focus.borderRadius, BorderRadius.circular(14));
      });
    }

    testWidgets('highlighted uses primaryContainer', (t) async {
      await pump(t, const AppNumberField(label: 'A', highlighted: true));
      final field = t.widget<TextField>(find.byType(TextField));
      final scheme = Theme.of(t.element(find.byType(TextField))).colorScheme;
      expect(field.decoration!.fillColor, scheme.primaryContainer);
    });
  });

  group('ChangeBadge', () {
    testWidgets('carries a word and arrow for screen readers', (t) async {
      final handle = t.ensureSemantics();
      await pump(t, const ChangeBadge(value: -3.1, text: '−3.10%'));
      expect(find.byIcon(Icons.arrow_downward), findsOneWidget);
      expect(
        find.bySemanticsLabel(RegExp('down', caseSensitive: false)),
        findsOneWidget,
      );
      handle.dispose();
    });
  });
}
