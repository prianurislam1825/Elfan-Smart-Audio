import 'package:flutter/painting.dart';

/// Semantic color tokens for ELFAN TV.
///
/// Values come from `docs/01-project/DESIGN_SPECIFICATION.md` §6.1 (dark-first
/// palette). The palette is still **PROPOSED** (open item P-01), so widgets must
/// read these tokens and never embed raw hex values.
abstract final class ElfanColors {
  /// Page background behind the slide canvas (also fills TV letterboxing).
  static const Color background = Color(0xFF0B1220);

  /// Slightly lifted background used for the slide gradient's top edge.
  static const Color backgroundRaised = Color(0xFF0F1A2B);

  /// Card / panel surface.
  static const Color surface = Color(0xFF111C2E);

  /// Nested surface (chips, logo wells).
  static const Color surfaceVariant = Color(0xFF16243A);

  static const Color border = Color(0xFF24405A);
  static const Color borderStrong = Color(0xFF2F5474);

  static const Color text = Color(0xFFE6F4F1);
  static const Color textMuted = Color(0xFF94A3B8);
  static const Color textOnAccent = Color(0xFF04211E);

  static const Color primary = Color(0xFF2DD4BF);
  static const Color primaryDim = Color(0xFF0D9488);
  static const Color accent = Color(0xFFF59E0B);

  static const Color success = Color(0xFF4ADE80);
  static const Color warning = Color(0xFFFBBF24);
  static const Color danger = Color(0xFFF87171);
  static const Color info = Color(0xFF60A5FA);
}
