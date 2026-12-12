import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:proportions_calculator/core/format/number_style.dart';
import 'package:proportions_calculator/core/widgets/app_number_field.dart';

import '../../helpers/pump_app.dart';

Future<TextEditingController> pumpField(
  WidgetTester t, {
  NumberStyle style = NumberStyle.us,
  ValueChanged<double?>? onChanged,
  bool allowNegative = false,
  int maxDecimals = 2,
  double? min,
  double? max,
  double? initial,
}) async {
  final settings = await memorySettings();
  await settings.setNumberStyle(style);
  final controller = TextEditingController();
  addTearDown(controller.dispose);
  await t.pumpWidget(
    scopedApp(
      settings,
      Scaffold(
        body: AppNumberField(
          label: 'Amount',
          controller: controller,
          onChanged: onChanged,
          allowNegative: allowNegative,
          maxDecimals: maxDecimals,
          min: min,
          max: max,
          initialValue: initial,
        ),
      ),
    ),
  );
  return controller;
}

void main() {
  regressionTests();
  testWidgets('groups while typing and reports the value', (t) async {
    final values = <double?>[];
    final c = await pumpField(t, onChanged: values.add);
    await t.enterText(find.byType(TextField), '1');
    await t.enterText(find.byType(TextField), '10');
    await t.enterText(find.byType(TextField), '100');
    await t.enterText(find.byType(TextField), '1000');
    expect(c.text, '1,000');
    // Single-character edits, like a keyboard sends them.
    await t.enterText(find.byType(TextField), '1,0009');
    expect(c.text, '10,009');
    await t.enterText(find.byType(TextField), '10,0099');
    expect(c.text, '100,099');
    await t.enterText(find.byType(TextField), '100,0990');
    expect(c.text, '1,000,990');
    expect(values.last, 1000990);
    expect(c.selection.baseOffset, c.text.length);
  });

  testWidgets('Indian style groups 3;2;2', (t) async {
    final c = await pumpField(t, style: NumberStyle.indian);
    await t.enterText(find.byType(TextField), '1000000');
    expect(c.text, '10,00,000');
  });

  testWidgets('German style: a typed dot is the decimal key', (t) async {
    final c = await pumpField(t, style: NumberStyle.german);
    await t.enterText(find.byType(TextField), '1234');
    await t.enterText(find.byType(TextField), '1.234.');
    expect(c.text, '1.234,');
    await t.enterText(find.byType(TextField), '1.234,5');
    expect(c.text, '1.234,5');
  });

  testWidgets('clear button empties the field and reports null', (t) async {
    final values = <double?>[];
    final c = await pumpField(t, onChanged: values.add);
    expect(find.byTooltip('Clear'), findsNothing);
    await t.enterText(find.byType(TextField), '42');
    await t.pump();
    await t.tap(find.byTooltip('Clear'));
    await t.pump();
    expect(c.text, '');
    expect(values.last, isNull);
    expect(find.byTooltip('Clear'), findsNothing);
  });

  testWidgets('min / max show a message and never block', (t) async {
    final c = await pumpField(t, min: 0, max: 100);
    await t.enterText(find.byType(TextField), '150');
    await t.pump();
    expect(c.text, '150');
    expect(find.text('Must be at most 100'), findsOneWidget);
    await t.enterText(find.byType(TextField), '50');
    await t.pump();
    expect(find.text('Must be at most 100'), findsNothing);
  });

  testWidgets('pasting text without a number shows an error', (t) async {
    final c = await pumpField(t);
    await t.enterText(find.byType(TextField), 'hello');
    await t.pump();
    await t.pump();
    expect(c.text, '');
    expect(find.text("That isn't a number"), findsOneWidget);
    await t.enterText(find.byType(TextField), '5');
    await t.pump();
    expect(find.text("That isn't a number"), findsNothing);
  });

  testWidgets('pasting formatted text gives a clean value', (t) async {
    final values = <double?>[];
    final c = await pumpField(t, onChanged: values.add);
    await t.enterText(find.byType(TextField), '₹ 12,34,567');
    expect(c.text, '1,234,567');
    expect(values.last, 1234567);
  });

  testWidgets('keyboard type and input action', (t) async {
    await pumpField(t, allowNegative: true);
    final field = t.widget<TextField>(find.byType(TextField));
    expect(
      field.keyboardType,
      const TextInputType.numberWithOptions(decimal: true, signed: true),
    );
    expect(field.textInputAction, TextInputAction.next);
  });

  testWidgets('changing the number style re-renders the value', (t) async {
    final settings = await memorySettings();
    final controller = TextEditingController();
    addTearDown(controller.dispose);
    await t.pumpWidget(
      scopedApp(
        settings,
        Scaffold(
          body: AppNumberField(label: 'A', controller: controller),
        ),
      ),
    );
    await t.enterText(find.byType(TextField), '1234567.5');
    expect(controller.text, '1,234,567.5');
    await settings.setNumberStyle(NumberStyle.german);
    await t.pump();
    expect(controller.text, '1.234.567,5');
  });

  testWidgets('initial value is formatted', (t) async {
    final c = await pumpField(t, initial: 1234567.89);
    expect(c.text, '1,234,567.89');
  });
}

class _Parent extends StatefulWidget {
  const _Parent({this.initial});
  final double? initial;
  @override
  State<_Parent> createState() => _ParentState();
}

class _ParentState extends State<_Parent> {
  double? value;
  @override
  Widget build(BuildContext context) => Column(
    children: [
      Text('parent: ${value ?? 'none'}', key: const Key('parent')),
      AppNumberField(
        label: 'Amount',
        initialValue: widget.initial,
        onChanged: (v) => setState(() => value = v),
      ),
    ],
  );
}

void regressionTests() {
  group('initial value and the parent', () {
    testWidgets('initialValue: 5 + setState in onChanged: no exception, '
        'parent ends up with 5', (t) async {
      final settings = await memorySettings();
      await t.pumpWidget(
        scopedApp(settings, const Scaffold(body: _Parent(initial: 5))),
      );
      expect(t.takeException(), isNull);
      // Reported after the first frame, not during it.
      await t.pump();
      expect(t.takeException(), isNull);
      expect(find.text('parent: 5.0'), findsOneWidget);
      expect(find.widgetWithText(TextField, '5'), findsOneWidget);
    });

    testWidgets('switching the number style keeps the value, no exception', (
      t,
    ) async {
      final settings = await memorySettings();
      await settings.setNumberStyle(NumberStyle.us);
      await t.pumpWidget(
        scopedApp(settings, const Scaffold(body: _Parent(initial: 1234.5))),
      );
      await t.pump();
      expect(find.text('parent: 1234.5'), findsOneWidget);
      expect(find.widgetWithText(TextField, '1,234.5'), findsOneWidget);

      for (final style in [
        NumberStyle.german,
        NumberStyle.indian,
        NumberStyle.french,
        NumberStyle.us,
      ]) {
        await settings.setNumberStyle(style);
        await t.pump();
        await t.pump();
        expect(t.takeException(), isNull, reason: '$style');
        expect(find.text('parent: 1234.5'), findsOneWidget, reason: '$style');
      }
      expect(find.widgetWithText(TextField, '1,234.5'), findsOneWidget);
    });

    testWidgets('currency: true puts the symbol on the right side', (t) async {
      final settings = await memorySettings();
      await settings.setCurrency(const CurrencyChoice.code('EUR'));
      await settings.setNumberStyle(NumberStyle.us);
      await t.pumpWidget(
        scopedApp(
          settings,
          const Scaffold(body: AppNumberField(label: 'A', currency: true)),
        ),
      );
      TextField field() => t.widget<TextField>(find.byType(TextField));
      expect(field().decoration!.prefixText, '€');
      expect(field().decoration!.suffixText, isNull);
      await settings.setNumberStyle(NumberStyle.german);
      await t.pump();
      expect(field().decoration!.prefixText, isNull);
      expect(field().decoration!.suffixText, matches(RegExp(r'^\s€$')));
      await settings.setCurrency(CurrencyChoice.none);
      await t.pump();
      expect(field().decoration!.suffixText, isNull);
    });
  });
}
