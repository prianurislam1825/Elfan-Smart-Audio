import 'package:flutter/painting.dart';

/// Geometry of the Android TV slide canvas.
///
/// The canvas is a consistency tool for the six TV slides, **not** an app-wide
/// resolution lock (ADR-0003). All values are canvas units and are scaled once
/// by `SlideStage`; the adaptive (non-TV) layout never uses these numbers.
///
/// Source: DESIGN_SPECIFICATION §12.2–§12.4.
abstract final class SlideCanvas {
  static const Size designSize = Size(1920, 1080);
  static const double aspectRatio = 16 / 9;

  /// Overscan-safe insets (5%) and the resulting safe area.
  static const double safeHorizontal = 96;
  static const double safeVertical = 54;
  static const Size safeSize = Size(1728, 972);
  static const EdgeInsets safeInsets = EdgeInsets.symmetric(
    horizontal: safeHorizontal,
    vertical: safeVertical,
  );

  /// Vertical regions inside the safe area: 120 + 24 + 708 + 24 + 96 = 972.
  static const double headerHeight = 120;
  static const double regionGap = 24;
  static const double contentHeight = 708;
  static const double footerHeight = 96;

  /// 12 × 6 grid: column 122, row 98, gutter 24.
  static const double gutter = 24;
  static const double columnWidth = 122;
  static const double rowHeight = 98;

  /// K-1 composition used by Slide 1: 998 + 24 + 706 = 1728.
  static const double panelLeftWidth = 998;
  static const double panelRightWidth = 706;
}
