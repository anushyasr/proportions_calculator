import 'dart:math' as math;

import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:proportions_calculator/core/theme/app_colors.dart';
import 'package:proportions_calculator/core/theme/app_theme.dart';

double _lin(double c) =>
    c <= 0.03928 ? c / 12.92 : math.pow((c + 0.055) / 1.055, 2.4).toDouble();

double _luminance(Color c) =>
    0.2126 * _lin(c.r) + 0.7152 * _lin(c.g) + 0.0722 * _lin(c.b);

double contrast(Color a, Color b) {
  final la = _luminance(a);
  final lb = _luminance(b);
  return (math.max(la, lb) + 0.05) / (math.min(la, lb) + 0.05);
}

void main() {
  for (final (name, theme, colors) in [
    ('light', AppTheme.light, AppColors.light),
    ('dark', AppTheme.dark, AppColors.dark),
  ]) {
    final s = theme.colorScheme;
    final pairs = <String, (Color, Color)>{
      'text primary on background': (s.onSurface, s.surface),
      'text primary on card': (s.onSurface, s.surfaceContainerLowest),
      'text primary on raised': (s.onSurface, s.surfaceContainer),
      'text secondary on background': (s.onSurfaceVariant, s.surface),
      'text secondary on card': (s.onSurfaceVariant, s.surfaceContainerLowest),
      'text secondary on raised': (s.onSurfaceVariant, s.surfaceContainer),
      'onPrimary on primary': (s.onPrimary, s.primary),
      'primary on card': (s.primary, s.surfaceContainerLowest),
      'primary on background': (s.primary, s.surface),
      'primary on raised': (s.primary, s.surfaceContainer),
      'onPrimaryContainer on primaryContainer': (
        s.onPrimaryContainer,
        s.primaryContainer,
      ),
      'gain on card': (colors.gain, s.surfaceContainerLowest),
      'gain on its container': (colors.gain, colors.gainContainer),
      'loss on card': (colors.loss, s.surfaceContainerLowest),
      'loss on its container': (colors.loss, colors.lossContainer),
      'warning on card': (colors.warning, s.surfaceContainerLowest),
      'warning on its container': (colors.warning, colors.warningContainer),
      'neutral on its container': (colors.neutral, colors.neutralContainer),
      'onError on error': (s.onError, s.error),
      'error on card': (s.error, s.surfaceContainerLowest),
      'error on raised (input)': (s.error, s.surfaceContainer),
      'inverse text on snackbar': (s.onInverseSurface, s.inverseSurface),
    };
    group('WCAG AA 4.5:1 ($name)', () {
      pairs.forEach((label, p) {
        test(label, () {
          final r = contrast(p.$1, p.$2);
          expect(r, greaterThanOrEqualTo(4.5), reason: '$label = $r');
        });
      });
    });
  }

  test('error colour is the loss colour', () {
    expect(AppTheme.light.colorScheme.error, AppColors.light.loss);
    expect(AppTheme.dark.colorScheme.error, AppColors.dark.loss);
  });
}
