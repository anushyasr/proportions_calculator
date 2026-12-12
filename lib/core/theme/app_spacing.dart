import 'package:material_ui/material_ui.dart';

/// Spacing on a 4-pt scale.
abstract final class Gap {
  static const double xs = 4;
  static const double s = 8;
  static const double m = 12;
  static const double l = 16;
  static const double xl = 20;
  static const double xxl = 24;
  static const double x3 = 32;
  static const double x4 = 40;
}

/// Corner radii.
abstract final class Radii {
  static const double card = 24;
  static const double hero = 28;
  static const double tile = 24;
  static const double stat = 20;
  static const double input = 14;
  static const double button = 14;
  static const double iconButton = 14;
  static const double pill = 999;
}

/// Minimum touch target (dp).
const double minTouchTarget = 48;

/// Vertical spacer helpers.
SizedBox vGap(double h) => SizedBox(height: h);

/// Horizontal spacer helper.
SizedBox hGap(double w) => SizedBox(width: w);
