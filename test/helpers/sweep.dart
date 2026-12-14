import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Runs [body] and returns every framework error (overflow included), not
/// only the first one `takeException` would give.
Future<List<String>> collectErrors(Future<void> Function() body) async {
  final errors = <String>[];
  final previous = FlutterError.onError;
  FlutterError.onError = (d) {
    final where = d
        .toString()
        .split('\n')
        .where((l) => l.contains('file:///'))
        .take(2)
        .join(' ');
    errors.add('${d.exceptionAsString().split('\n').first} $where');
  };
  try {
    await body();
  } finally {
    FlutterError.onError = previous;
  }
  return errors;
}

/// Scrolls every vertical scrollable to its end, a screenful at a time, so
/// lazily built content gets laid out too.
Future<void> scrollThrough(WidgetTester t) async {
  final count = find.byType(Scrollable).evaluate().length;
  for (var i = 0; i < count; i++) {
    final all = t.stateList<ScrollableState>(find.byType(Scrollable)).toList();
    if (i >= all.length) break;
    final position = all[i].position;
    if (axisDirectionToAxis(all[i].axisDirection) != Axis.vertical) continue;
    for (var step = 0; step < 60; step++) {
      if (position.pixels >= position.maxScrollExtent) break;
      position.jumpTo(
        (position.pixels + position.viewportDimension * 0.8).clamp(
          0,
          position.maxScrollExtent,
        ),
      );
      await t.pump();
    }
  }
}
