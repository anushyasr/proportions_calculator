import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// The text field whose label is [label].
Finder fieldLabelled(String label) => find.byWidgetPredicate(
  (w) => w is TextField && w.decoration?.labelText == label,
  description: 'field "$label"',
);

/// What is typed in the field labelled [label].
String textOf(WidgetTester t, String label) =>
    t.widget<TextField>(fieldLabelled(label).first).controller!.text;

/// The label of the text field that has the keyboard focus, or `null`.
String? focusedLabel() {
  final context = FocusManager.instance.primaryFocus?.context;
  return context
      ?.findAncestorWidgetOfExactType<TextField>()
      ?.decoration
      ?.labelText;
}

/// Sends the keyboard's "next" key to the focused field.
Future<void> pressNext(WidgetTester t) async {
  await t.testTextInput.receiveAction(TextInputAction.next);
  await t.pump();
}

/// Focuses the field labelled [first], then presses "next" and checks that
/// the focus visits [chain] in order, with the keyboard still open.
Future<void> expectNextChain(
  WidgetTester t,
  String first,
  List<String> chain,
) async {
  await t.tap(fieldLabelled(first).first);
  await t.pump();
  expect(focusedLabel(), first);
  for (final label in chain) {
    await pressNext(t);
    expect(focusedLabel(), label, reason: 'after next');
    expect(t.testTextInput.isVisible, isTrue, reason: 'keyboard open');
  }
}

/// How many lines the single [Text] found by [f] is laid out on: its height
/// over the height of one line.
int lineCount(WidgetTester t, Finder f) {
  final p = t.renderObject<RenderParagraph>(f);
  final boxes = p.getBoxesForSelection(
    const TextSelection(baseOffset: 0, extentOffset: 1),
  );
  return (p.size.height / boxes.first.toRect().height).round();
}
