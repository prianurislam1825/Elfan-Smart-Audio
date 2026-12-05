import 'package:flutter/painting.dart';

import 'elfan_colors.dart';

/// Typographic roles. Screens pick a role, never a raw font size.
enum TextRole { display, heading1, heading2, heading3, bodyLarge, body, caption }

/// A complete type scale for one presentation context.
///
/// The token layer stays device-agnostic: it exposes named scales (TV,
/// desktop, tablet, mobile) and the layout layer decides which one a given
/// `WindowClass` uses (DESIGN_SPECIFICATION §10.2).
class ElfanTypeScale {
  const ElfanTypeScale({
    required this.display,
    required this.heading1,
    required this.heading2,
    required this.heading3,
    required this.bodyLarge,
    required this.body,
    required this.caption,
  });

  final double display;
  final double heading1;
  final double heading2;
  final double heading3;
  final double bodyLarge;
  final double body;
  final double caption;

  /// Android TV — locked canvas units (DESIGN_SPECIFICATION §5.2, §12.5).
  /// Minimum absolute size on the TV canvas is 28.
  static const ElfanTypeScale tv = ElfanTypeScale(
    display: 104,
    heading1: 80,
    heading2: 64,
    heading3: 48,
    bodyLarge: 40,
    body: 36,
    caption: 28,
  );

  /// Desktop / large window (logical pixels).
  static const ElfanTypeScale desktop = ElfanTypeScale(
    display: 48,
    heading1: 36,
    heading2: 28,
    heading3: 20,
    bodyLarge: 17,
    body: 14,
    caption: 12,
  );

  /// Tablet / medium and expanded windows.
  static const ElfanTypeScale tablet = ElfanTypeScale(
    display: 44,
    heading1: 32,
    heading2: 26,
    heading3: 22,
    bodyLarge: 17,
    body: 15,
    caption: 13,
  );

  /// Phone / compact window.
  static const ElfanTypeScale mobile = ElfanTypeScale(
    display: 34,
    heading1: 28,
    heading2: 24,
    heading3: 20,
    bodyLarge: 16,
    body: 14,
    caption: 12,
  );

  double sizeOf(TextRole role) => switch (role) {
    TextRole.display => display,
    TextRole.heading1 => heading1,
    TextRole.heading2 => heading2,
    TextRole.heading3 => heading3,
    TextRole.bodyLarge => bodyLarge,
    TextRole.body => body,
    TextRole.caption => caption,
  };

  /// Default line height per role (DESIGN_SPECIFICATION §5.2).
  double heightOf(TextRole role) => switch (role) {
    TextRole.display => 1.12,
    TextRole.heading1 => 1.15,
    TextRole.heading2 => 1.2,
    TextRole.heading3 => 1.25,
    TextRole.bodyLarge => 1.35,
    TextRole.body => 1.4,
    TextRole.caption => 1.35,
  };

  /// Builds a [TextStyle] for [role]. Only two weights are used per screen:
  /// 600 for headings/emphasis and 400 for body text.
  TextStyle style(
    TextRole role, {
    Color color = ElfanColors.text,
    FontWeight weight = FontWeight.w400,
    double? height,
    double? letterSpacing,
  }) {
    return TextStyle(
      fontSize: sizeOf(role),
      height: height ?? heightOf(role),
      color: color,
      fontWeight: weight,
      letterSpacing: letterSpacing,
    );
  }
}
