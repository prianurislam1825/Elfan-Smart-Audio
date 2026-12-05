import 'package:flutter/foundation.dart';

/// Size class of the available space, not of the physical device.
///
/// Thresholds are the candidates in DESIGN_SPECIFICATION §4.1 (open item P-04).
/// Resolution happens once per shell; presentational widgets must not read the
/// window width themselves (ADR-0003 decision 5).
enum WindowClass {
  compact,
  medium,
  expanded,
  large,
  extraLarge;

  static const double mediumMinWidth = 600;
  static const double expandedMinWidth = 840;
  static const double largeMinWidth = 1200;
  static const double extraLargeMinWidth = 1600;

  /// Shortest height under which a wide-but-short window (landscape phone) is
  /// still treated as `compact` (DESIGN_SPECIFICATION §4.2 rule 4).
  static const double shortHeightThreshold = 600;

  /// Resolves the class from the constraints of the available space.
  static WindowClass resolve(double width, {double? height}) {
    if (width >= expandedMinWidth &&
        height != null &&
        height < shortHeightThreshold) {
      return WindowClass.compact;
    }
    if (width >= extraLargeMinWidth) return WindowClass.extraLarge;
    if (width >= largeMinWidth) return WindowClass.large;
    if (width >= expandedMinWidth) return WindowClass.expanded;
    if (width >= mediumMinWidth) return WindowClass.medium;
    return WindowClass.compact;
  }

  /// Whether a two-panel composition fits comfortably at this width.
  bool get supportsTwoPanel => switch (this) {
    WindowClass.compact || WindowClass.medium => false,
    WindowClass.expanded || WindowClass.large || WindowClass.extraLarge =>
      true,
  };

  bool get isHandheld =>
      this == WindowClass.compact || this == WindowClass.medium;
}

/// Describes how the app is being presented.
///
/// TV is a *presentation mode*, not a width breakpoint (ADR-0003 decision 3).
/// Until device detection is designed (open item P-08), the mode is resolved
/// from an explicit `--dart-define` override and a documented platform
/// assumption: an Android build of ELFAN TV is the TV surface.
enum PresentationMode {
  /// Fixed 1920×1080 slide canvas, scaled uniformly once (TV, 3–5 m viewing).
  tvSlides,

  /// Fluid responsive composition for desktop, tablet, and mobile windows.
  adaptive;

  static const String defineKey = 'ELFAN_PRESENTATION';

  /// Resolves the mode.
  ///
  /// Priority:
  /// 1. `--dart-define=ELFAN_PRESENTATION=tv|adaptive` (explicit override).
  /// 2. Android (non-web) → [tvSlides]. Assumption: this app is the TV surface;
  ///    real leanback detection is still open (P-08).
  /// 3. Everything else → [adaptive].
  static PresentationMode resolve({
    String? define,
    TargetPlatform? platform,
    bool? isWeb,
  }) {
    final override = (define ?? const String.fromEnvironment(defineKey))
        .trim()
        .toLowerCase();
    if (override == 'tv' || override == 'tvslides') {
      return PresentationMode.tvSlides;
    }
    if (override == 'adaptive') return PresentationMode.adaptive;

    final web = isWeb ?? kIsWeb;
    final target = platform ?? defaultTargetPlatform;
    if (!web && target == TargetPlatform.android) {
      return PresentationMode.tvSlides;
    }
    return PresentationMode.adaptive;
  }
}
