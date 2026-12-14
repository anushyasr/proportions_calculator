import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Source checks for things a debug test run cannot see.
void main() {
  final sources = {
    for (final f in Directory('lib').listSync(recursive: true))
      if (f is File && f.path.endsWith('.dart'))
        f.path.replaceAll(r'\', '/'): f.readAsStringSync(),
  };

  test('no print calls in lib/', () {
    final print = RegExp(r'(?<![\w.])print\(');
    expect([
      for (final e in sources.entries)
        if (print.hasMatch(e.value)) e.key,
    ], isEmpty);
  });

  test('the component gallery is only reachable in debug builds', () {
    const gallery = 'lib/features/gallery/component_gallery.dart';
    final users = [
      for (final e in sources.entries)
        if (e.key != gallery && e.value.contains('ComponentGallery(')) e.key,
    ];
    expect(users, ['lib/app_router.dart']);
    expect(
      sources['lib/app_router.dart'],
      contains(RegExp(r'if \(kDebugMode\)\s+GoRoute\(\s+path: .gallery.')),
    );
    expect(
      sources['lib/features/settings/settings_screen.dart'],
      contains(RegExp(r"if \(kDebugMode\) \.\.\.\[[^\]]*'/settings/gallery'")),
    );
  });
}
