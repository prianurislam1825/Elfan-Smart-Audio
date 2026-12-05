import 'package:flutter/painting.dart';

/// Spacing scale (4/8 step) from DESIGN_SPECIFICATION §7.1.
abstract final class ElfanSpace {
  static const double s1 = 4;
  static const double s2 = 8;
  static const double s3 = 12;
  static const double s4 = 16;
  static const double s5 = 24;
  static const double s6 = 32;
  static const double s7 = 48;
  static const double s8 = 64;
  static const double s9 = 96;
  static const double s10 = 128;
}

/// Corner radii from DESIGN_SPECIFICATION §7.2. TV values are larger because
/// shape must read from 3–5 m away.
abstract final class ElfanRadius {
  static const Radius sm = Radius.circular(8);
  static const Radius md = Radius.circular(12);
  static const Radius lg = Radius.circular(16);
  static const Radius xl = Radius.circular(24);
  static const Radius full = Radius.circular(999);
}

/// Motion tokens from DESIGN_SPECIFICATION §7.4.
abstract final class ElfanMotion {
  static const Duration fast = Duration(milliseconds: 120);
  static const Duration base = Duration(milliseconds: 200);
  static const Duration slow = Duration(milliseconds: 300);
  static const Duration slideTransition = Duration(milliseconds: 400);
}
