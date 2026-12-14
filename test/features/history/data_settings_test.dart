import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:proportions_calculator/core/data/history_controller.dart';
import 'package:proportions_calculator/core/data/key_value_store.dart';
import 'package:proportions_calculator/core/tools/favourites_controller.dart';
import 'package:proportions_calculator/core/widgets/result_actions.dart';
import 'package:proportions_calculator/core/widgets/result_hero.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/pump_app.dart';

MemoryStore filled() => MemoryStore()
  ..values['form.split.v1'] = '{"schema":1,"total":100}'
  ..values[HistoryController.storageKey] = jsonEncode([
    {
      'id': 'x',
      'toolId': 'split',
      'createdAt': '2026-01-01T00:00:00Z',
      'form': {'total': 100},
      'saved': true,
    },
  ]);

Future<void> openSettings(
  WidgetTester t,
  MemoryStore store, {
  double textScale = 1,
}) => pumpShell(
  t,
  size: const Size(412, 915),
  location: '/settings',
  store: store,
  favourites: ['split'],
  prefs: {'settings.theme': 'dark'},
  textScale: textScale,
);

Future<void> tapText(WidgetTester t, String text) async {
  await t.scrollUntilVisible(
    find.text(text),
    200,
    scrollable: find.byType(Scrollable).first,
  );
  await t.ensureVisible(find.text(text));
  await t.pumpAndSettle();
  await t.tap(find.text(text));
  await t.pumpAndSettle();
}

void main() {
  testWidgets('Delete all data resets everything after a confirm', (t) async {
    final store = filled();
    await openSettings(t, store);
    await tapText(t, 'Delete all app data');
    expect(find.textContaining('pinned tools'), findsOneWidget);
    await t.tap(find.text('Cancel'));
    await t.pumpAndSettle();
    expect(store.values, hasLength(2));

    await tapText(t, 'Delete all app data');
    await t.tap(find.text('Delete'));
    await t.pumpAndSettle();
    expect(store.values, isEmpty);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getStringList(FavouritesController.storageKey), isNull);
    expect(prefs.getString('settings.theme'), isNull);
  });

  testWidgets('turning Remember inputs off confirms and deletes', (t) async {
    final store = filled();
    await openSettings(t, store);
    await tapText(t, 'Remember inputs');
    await t.tap(find.text('Turn off'));
    await t.pumpAndSettle();
    expect(store.values.keys, [HistoryController.storageKey]);
  });

  testWidgets('turning Keep history off deletes nothing', (t) async {
    final store = filled();
    await openSettings(t, store);
    await tapText(t, 'Keep history');
    expect(store.values, hasLength(2));
  });

  testWidgets('no overflow at 2.0×', (t) async {
    await loadAppFont(t);
    await openSettings(t, filled(), textScale: 2);
    await tapText(t, 'Delete all app data');
    expect(t.takeException(), isNull);
  });

  for (final (width, collapsed) in [(380.0, false), (328.0, true)]) {
    testWidgets('hero actions on a $width dp card', (t) async {
      await t.pumpWidget(
        testApp(
          Scaffold(
            body: Center(
              child: SizedBox(
                width: width,
                child: ResultActions(
                  isSaved: false,
                  onCopied: () {},
                  onSave: () {},
                  onShare: () {},
                  child: const ResultHero(label: 'Result', value: '1'),
                ),
              ),
            ),
          ),
        ),
      );
      expect(find.byTooltip('Copy Result'), findsOneWidget);
      expect(
        find.byTooltip('Share'),
        collapsed ? findsNothing : findsOneWidget,
      );
      expect(
        find.byTooltip('More actions'),
        collapsed ? findsOneWidget : findsNothing,
      );
      expect(t.takeException(), isNull);
    });
  }
}
