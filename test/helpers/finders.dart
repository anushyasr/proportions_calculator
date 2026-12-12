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
