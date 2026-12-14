import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:proportions_calculator/core/data/history_controller.dart';
import 'package:proportions_calculator/core/data/key_value_store.dart';
import 'package:proportions_calculator/core/tools/tool_registry.dart';
import 'package:proportions_calculator/core/widgets/result_hero.dart';
import 'package:proportions_calculator/core/widgets/year_bars.dart';

import '../../helpers/finders.dart';
import '../../helpers/pump_app.dart';
import 'history_screen_test.dart' show seeded;
import 'remember_inputs_test.dart' show history;
import 'summaries_test.dart' show l10n, us, valid;

const newTools = [
  'cagr',
  'compound-interest',
  'recurring-investment',
  'percentage',
];

/// Opens [id] with [form] as its remembered inputs.
Future<void> openWith(
  WidgetTester t,
  String id,
  Map<String, Object?> form, {
  Size size = const Size(360, 800),
  ThemeMode mode = ThemeMode.light,
}) async {
  final store = MemoryStore();
  final tool = toolById(id)!;
  store.values['form.$id.v1'] = _encode(tool.createForm(form).toJson());
  await pumpShell(
    t,
    size: size,
    store: store,
    location: '/tool/$id',
    prefs: {'settings.themeMode': mode.name},
  );
}

String _encode(Map<String, Object?> json) => [
  '{',
  [
    for (final e in json.entries)
      '"${e.key}":${e.value is String ? '"${e.value}"' : e.value}',
  ].join(','),
  '}',
].join();

void main() {
  test('each new form survives a round trip with the same result', () {
    for (final id in newTools) {
      final tool = toolById(id)!;
      final form = tool.createForm(valid[id]);
      final again = tool.createForm(form.toJson());
      expect(again.identity, form.identity, reason: id);
      final store = MemoryStore();
      HistoryController(store).record(id, form.toJson());
      final entry = HistoryController(store).recent.single;
      expect(
        tool.summarise(tool.createForm(entry.form), l10n, us)!.shareText,
        tool.summarise(form, l10n, us)!.shareText,
        reason: id,
      );
    }
  });

  testWidgets('opening history records the inputs it replaces', (t) async {
    // Remembered inputs of a tool not visited yet: nothing has recorded them.
    final store = seeded()
      ..values['form.rule-of-three.v1'] = '{"a":7,"b":8,"c":9}';
    await pumpShell(
      t,
      size: const Size(412, 1400),
      store: store,
      location: '/history',
    );
    bool recorded() => history(store).any((e) => (e as Map)['form']['a'] == 7);
    expect(recorded(), isFalse);
    await t.tap(find.text('D = 10').first);
    await t.pumpAndSettle();
    await t.pump(DebouncedStore.delay);
    expect(recorded(), isTrue);
  });

  // Every worked example, on screen and in the share text.
  const cagr = <(Map<String, Object?>, List<String>)>[
    (
      {'start': 10000, 'end': 25000, 'period': 5},
      ['+20.11%', '+150.00%', '+\$15,000.00', '2.50×'],
    ),
    (
      {'start': 10000, 'end': 8000, 'period': 3},
      ['−7.17%', '−20.00%', '−\$2,000.00', '0.80×'],
    ),
    (
      {'start': 10000, 'end': 12000, 'period': 18, 'unit': 'months'},
      ['+12.92%', '+20.00%', '+\$2,000.00', '1.20×'],
    ),
  ];
  Map<String, Object?> compound(int period, String unit, String c) => {
    'amount': 10000,
    'rate': 8,
    'period': period,
    'unit': unit,
    'compounding': c,
  };
  Map<String, Object?> sip(Map<String, Object?> options) => {
    'monthly': 5000,
    'annualReturn': 12,
    'period': 10,
    ...options,
  };
  final examples = <String, List<(Map<String, Object?>, List<String>)>>{
    'cagr': cagr,
    'compound-interest': [
      (
        compound(10, 'years', 'monthly'),
        ['\$22,196.40', '\$12,196.40', '8.30%'],
      ),
      (
        compound(10, 'years', 'yearly'),
        ['\$21,589.25', '\$11,589.25', '8.00%'],
      ),
      (compound(10, 'years', 'daily'), ['\$22,253.46', '\$12,253.46', '8.33%']),
      (
        compound(30, 'months', 'quarterly'),
        ['\$12,189.94', '\$2,189.94', '8.24%'],
      ),
    ],
    'recurring-investment': [
      (sip({}), ['\$1,161,695.38', '\$600,000.00', '\$561,695.38']),
      (
        sip({'timing': 'end'}),
        ['\$1,150,193.45', '\$600,000.00', '\$550,193.45'],
      ),
      (
        sip({'stepUp': 10}),
        ['\$1,687,163.13', '\$956,245.48', '\$730,917.65', '\$11,789.74'],
      ),
      (
        sip({'lumpSum': 100000}),
        ['\$1,491,734.07', '\$700,000.00', '\$791,734.07'],
      ),
      (
        sip({'stepUp': 10, 'annualReturn': 0}),
        ['\$956,245.48', '\$0.00', '\$11,789.74'],
      ),
    ],
    'percentage': [
      ({'mode': 'of', 'x': 15, 'y': 200}, ['30']),
      ({'mode': 'asPercentOf', 'x': 30, 'y': 200}, ['15%']),
      ({'mode': 'change', 'x': 18, 'y': 200}, ['236', '36']),
      ({'mode': 'change', 'x': 25, 'y': 200, 'subtract': true}, ['150', '50']),
    ],
  };
  for (final MapEntry(key: id, value: cases) in examples.entries) {
    testWidgets('$id: worked examples on screen and shared', (t) async {
      for (final (form, shown) in cases) {
        await openWith(t, id, form, size: const Size(412, 2400));
        final tool = toolById(id)!;
        final share = tool
            .summarise(tool.createForm(form), l10n, us)!
            .shareText;
        for (final text in shown) {
          expect(find.textContaining(text), findsWidgets, reason: '$form');
          expect(share, contains(text), reason: '$form');
        }
      }
    });
  }

  for (final id in newTools) {
    for (final size in const [Size(360, 800), Size(1280, 800)]) {
      for (final mode in [ThemeMode.light, ThemeMode.dark]) {
        testWidgets('$id lays out at ${size.width.toInt()} (${mode.name})', (
          t,
        ) async {
          await loadAppFont(t);
          await openWith(t, id, valid[id]!, size: size, mode: mode);
          expect(t.takeException(), isNull);
          expect(find.byType(ResultHero), findsOneWidget);
        });
      }
    }
  }

  testWidgets('every percentage mode fits 360 dp', (t) async {
    await loadAppFont(t);
    await openWith(t, 'percentage', valid['percentage']!);
    for (final label in ['X% of Y', 'X as % of Y', 'Y ± X%']) {
      await t.tap(find.text(label));
      await t.pumpAndSettle();
      expect(t.takeException(), isNull);
      expect(lineCount(t, find.text(label)), 1, reason: label);
    }
    expect(find.text('200 plus 18% is 236'), findsOneWidget);
  });

  testWidgets('percentage: Y = 0 shows a message, no result', (t) async {
    await openWith(t, 'percentage', {'mode': 'asPercentOf', 'x': 3, 'y': 0});
    expect(
      find.text("Y can't be 0: nothing is a percentage of zero"),
      findsOneWidget,
    );
    expect(find.byType(ResultHero), findsNothing);
  });

  testWidgets('compounding choices and SIP options fit 360 dp', (t) async {
    await loadAppFont(t);
    await openWith(t, 'compound-interest', valid['compound-interest']!);
    await t.tap(find.text('Monthly'));
    await t.pumpAndSettle();
    await t.tap(find.text('Daily (365 a year)').last);
    await t.pumpAndSettle();
    expect(t.takeException(), isNull);
    expect(find.text('\$22,253.46'), findsWidgets);

    await openWith(t, 'recurring-investment', valid['recurring-investment']!);
    await t.ensureVisible(find.text('End of each month'));
    await t.pumpAndSettle();
    expect(t.takeException(), isNull);
  });

  for (final years in [1, 100]) {
    testWidgets('growth chart with $years years', (t) async {
      await openWith(t, 'compound-interest', {
        'amount': 100,
        'rate': 5,
        'period': years,
      });
      final chart = find.byType(YearBars);
      await t.scrollUntilVisible(
        chart,
        300,
        scrollable: find.byType(Scrollable).first,
      );
      expect(
        find.descendant(of: chart, matching: find.byType(FractionallySizedBox)),
        findsNWidgets(years > 30 ? 30 : years),
      );
      expect(find.text('Year $years'), findsWidgets);
      expect(t.takeException(), isNull);
    });
  }

  testWidgets('taking off over 100% shows a message, not a result', (t) async {
    await openWith(t, 'percentage', {
      'mode': 'change',
      'x': 150,
      'y': 200,
      'subtract': true,
    });
    expect(find.text("You can't take off more than 100%"), findsOneWidget);
    expect(find.byType(ResultHero), findsNothing);
  });
}
