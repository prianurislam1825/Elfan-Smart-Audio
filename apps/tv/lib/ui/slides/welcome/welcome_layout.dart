import 'package:flutter/painting.dart';

import '../../../core/adaptive/adaptive.dart';
import '../../../core/layout/slide_canvas.dart';
import '../../../design/elfan_typography.dart';

/// Layout contract for Slide 1.
///
/// One composition, two hosts:
/// * [WelcomeLayout.tv] — fixed 1920×1080 canvas, scaled once by `SlideStage`.
///   Geometry uses the approved K-1 split (998 + 24 + 706).
/// * [WelcomeLayout.adaptive] — fluid sizes for desktop, tablet, and mobile
///   windows. Nothing here is locked to 16:9 or to 1920×1080 (ADR-0003).
///
/// All numbers are canvas units on TV and logical pixels elsewhere, so the same
/// widget tree works in both hosts.
class WelcomeLayout {
  const WelcomeLayout({
    required this.type,
    required this.twoPanel,
    required this.outerPadding,
    required this.headerHeight,
    required this.footerHeight,
    required this.regionGap,
    required this.panelGap,
    required this.cardPadding,
    required this.cardRadius,
    required this.logoBox,
    required this.indicatorBarWidth,
    required this.indicatorBarHeight,
    required this.indicatorBarGap,
    this.showWeekday = true,
  });

  final ElfanTypeScale type;

  /// Side-by-side greeting + identity panels instead of a stacked column.
  final bool twoPanel;

  /// Insets from the slide edge (overscan-safe on TV).
  final EdgeInsets outerPadding;

  final double headerHeight;
  final double footerHeight;

  /// Vertical gap between header/content/footer regions.
  final double regionGap;

  /// Horizontal gap between the two panels.
  final double panelGap;

  final double cardPadding;
  final double cardRadius;
  final double logoBox;
  final double indicatorBarWidth;
  final double indicatorBarHeight;
  final double indicatorBarGap;

  /// Long date (`Kamis, 3 Desember 2026`) vs short date (`3 Desember 2026`).
  /// Only the compact header is too narrow for the weekday.
  final bool showWeekday;

  /// Android TV: 1920×1080 canvas, K-1 split, fixed type scale.
  static const WelcomeLayout tv = WelcomeLayout(
    type: ElfanTypeScale.tv,
    twoPanel: true,
    outerPadding: SlideCanvas.safeInsets,
    headerHeight: SlideCanvas.headerHeight,
    footerHeight: SlideCanvas.footerHeight,
    regionGap: SlideCanvas.regionGap,
    panelGap: SlideCanvas.gutter,
    cardPadding: 24,
    cardRadius: 24,
    logoBox: 152,
    indicatorBarWidth: 56,
    indicatorBarHeight: 6,
    indicatorBarGap: 12,
  );

  /// Fluid layout for a resolved [WindowClass].
  ///
  /// Two panels only when the class can carry them; compact and medium stack
  /// inside a scroll view so text reflow never clips (DESIGN_SPECIFICATION §9).
  factory WelcomeLayout.adaptive(WindowClass windowClass) {
    return switch (windowClass) {
      WindowClass.compact => const WelcomeLayout(
        type: ElfanTypeScale.mobile,
        twoPanel: false,
        outerPadding: EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        headerHeight: 56,
        footerHeight: 48,
        regionGap: 12,
        panelGap: 16,
        cardPadding: 20,
        cardRadius: 16,
        logoBox: 56,
        indicatorBarWidth: 24,
        indicatorBarHeight: 5,
        indicatorBarGap: 8,
        showWeekday: false,
      ),
      WindowClass.medium => const WelcomeLayout(
        type: ElfanTypeScale.tablet,
        twoPanel: false,
        outerPadding: EdgeInsets.symmetric(horizontal: 28, vertical: 20),
        headerHeight: 64,
        footerHeight: 56,
        regionGap: 16,
        panelGap: 20,
        cardPadding: 24,
        cardRadius: 20,
        logoBox: 72,
        indicatorBarWidth: 32,
        indicatorBarHeight: 5,
        indicatorBarGap: 10,
      ),
      WindowClass.expanded => const WelcomeLayout(
        type: ElfanTypeScale.tablet,
        twoPanel: true,
        outerPadding: EdgeInsets.symmetric(horizontal: 32, vertical: 24),
        headerHeight: 80,
        footerHeight: 68,
        regionGap: 20,
        panelGap: 24,
        cardPadding: 24,
        cardRadius: 20,
        logoBox: 80,
        indicatorBarWidth: 36,
        indicatorBarHeight: 6,
        indicatorBarGap: 10,
      ),
      WindowClass.large => const WelcomeLayout(
        type: ElfanTypeScale.desktop,
        twoPanel: true,
        outerPadding: EdgeInsets.symmetric(horizontal: 40, vertical: 28),
        headerHeight: 88,
        footerHeight: 72,
        regionGap: 24,
        panelGap: 24,
        cardPadding: 24,
        cardRadius: 24,
        logoBox: 80,
        indicatorBarWidth: 48,
        indicatorBarHeight: 6,
        indicatorBarGap: 12,
      ),
      WindowClass.extraLarge => const WelcomeLayout(
        type: ElfanTypeScale.desktop,
        twoPanel: true,
        outerPadding: EdgeInsets.symmetric(horizontal: 48, vertical: 32),
        headerHeight: 96,
        footerHeight: 80,
        regionGap: 24,
        panelGap: 32,
        cardPadding: 32,
        cardRadius: 24,
        logoBox: 96,
        indicatorBarWidth: 54,
        indicatorBarHeight: 6,
        indicatorBarGap: 12,
      ),
    };
  }

  /// Big clock size: the display role of the active scale.
  double get clockSize => type.display;

  /// Base size of the Arabic greeting — the single visual anchor of the left
  /// panel. It is an upper bound: the greeting block is fitted to its panel
  /// (never ellipsized, never clipped), so the rendered size is the largest
  /// that keeps both lines inside the safe area on any font.
  double get arabicGreetingSize => type.display * 1.08;

  /// K-1 ratio: left 998 / right 706 of 1728 canvas units.
  double get leftPanelFraction => 998 / (998 + 706);
}
