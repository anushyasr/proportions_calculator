import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:proportions_calculator/core/widgets/stat_tile.dart';

import '../../helpers/finders.dart';
import '../../helpers/pump_app.dart';
import 'investing_tools_test.dart' show openWith;

bool fieldFocused(WidgetTester t) => t
    .stateList<EditableTextState>(find.byType(EditableText))
    .any((s) => s.widget.focusNode.hasFocus);

/// The number of line boxes [text] is painted on.
int lines(WidgetTester t, String text) {
  final p = t.renderObject<RenderParagraph>(
    find.descendant(of: find.text(text), matching: find.byType(RichText)),
  );
  return p
      .getBoxesForSelection(
        TextSelection(baseOffset: 0, extentOffset: text.length),
      )
      .map((b) => b.top.round())
      .toSet()
      .length;
}

void main() {
  const size = Size(412, 1800);
  const form = <String, Object?>{'start': 10000, 'end': 25000, 'period': 5};

  Future<void> focusField(WidgetTester t) async {
    await t.tap(fieldLabelled('Start value'));
    await t.pump();
    expect(fieldFocused(t), isTrue);
  }

  testWidgets('no field has focus after the save sheet closes', (t) async {
    await openWith(t, 'cagr', form, size: size);
    await focusField(t);
    await t.tap(find.byTooltip('Save calculation'));
    await t.pumpAndSettle();
    expect(find.text('Save calculation'), findsOneWidget);
    await t.tapAt(const Offset(10, 10));
    await t.pumpAndSettle();
    expect(find.byType(BottomSheet), findsNothing);
    expect(fieldFocused(t), isFalse);
  });

  testWidgets('no field has focus after the app bar menu closes', (t) async {
    await openWith(t, 'cagr', form, size: size);
    await focusField(t);
    await t.tap(
      find.descendant(
        of: find.byType(AppBar),
        matching: find.byTooltip('More actions'),
      ),
    );
    await t.pumpAndSettle();
    await t.tapAt(const Offset(10, 1000));
    await t.pumpAndSettle();
    expect(fieldFocused(t), isFalse);
  });

  testWidgets('CAGR stat values stay on one line', (t) async {
    await loadAppFont(t);
    await openWith(t, 'cagr', form);
    expect(find.byType(StatTile), findsNWidgets(3));
    for (final tile in t.widgetList<StatTile>(find.byType(StatTile))) {
      expect(lines(t, tile.value), 1, reason: tile.value);
    }
    expect(find.text(r'+$15,000.00'), findsOneWidget);
  });

  testWidgets('a long value shrinks instead of breaking', (t) async {
    await loadAppFont(t);
    setScreen(t, const Size(360, 800));
    const value = r'−$1,234,567.89';
    await t.pumpWidget(
      testApp(
        const Scaffold(
          body: StatRow(
            children: [
              StatTile(label: 'Total profit or loss', value: value),
              StatTile(label: 'Two', value: '2'),
              StatTile(label: 'Three', value: '3'),
            ],
          ),
        ),
      ),
    );
    expect(lines(t, value), 1);
    expect(t.takeException(), isNull);
  });
}
