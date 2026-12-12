import 'package:material_ui/material_ui.dart';

/// Material 3 window-size classes, decided from the available width.
enum WindowSize {
  /// Under 600 dp.
  compact,

  /// 600–839 dp.
  medium,

  /// 840 dp and wider.
  expanded;

  static const double mediumFrom = 600;
  static const double expandedFrom = 840;

  static WindowSize fromWidth(double width) {
    if (width >= expandedFrom) return expanded;
    if (width >= mediumFrom) return medium;
    return compact;
  }

  static WindowSize of(BuildContext context) =>
      fromWidth(MediaQuery.sizeOf(context).width);
}
