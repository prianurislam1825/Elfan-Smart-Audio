import 'package:flutter/painting.dart';

/// Unified color tokens for ELFAN TV (all six slides).
///
/// Source of truth: the unified palette approved for the design-system task
/// (2026-12-07). Widgets must read these tokens and never embed raw hex values.
///
/// | Role | Token | Value |
/// | --- | --- | --- |
/// | Main background | [background] | `#07172B` Deep Navy |
/// | Panel / card | [surface] | `#102B46` Navy Blue |
/// | Primary accent | [primary] | `#27C7D9` Electric Cyan |
/// | Primary text | [text] | `#E8F2F7` Soft White |
/// | Secondary text | [textMuted] | `#8FA6BA` Slate |
/// | Active status | [success] | `#38D6A5` Emerald |
///
/// Emerald is reserved for active/success states (audio playing, activity or
/// agenda running, completed success figures). Cyan carries the ELFAN identity
/// and all neutral emphasis. No decorative second accent exists.
///
/// Contrast on [surface] `#102B46`: [text] ≈ 12.4:1, [textMuted] ≈ 5.3:1,
/// [textFaint] ≈ 4.7:1, [primary] ≈ 6.9:1, [success] ≈ 7.9:1.
abstract final class ElfanColors {
  // ── Canvas ───────────────────────────────────────────────────────────────

  /// Page background behind the slide canvas (also fills TV letterboxing).
  static const Color background = Color(0xFF07172B);

  /// Slightly lifted background used for the backdrop gradient's top edge.
  static const Color backgroundRaised = Color(0xFF0A2038);

  // ── Surfaces ─────────────────────────────────────────────────────────────

  /// Card / panel surface.
  static const Color surface = Color(0xFF102B46);

  /// Raised surface for headers and emphasized chips.
  static const Color surfaceRaised = Color(0xFF143454);

  /// Nested / quieter surface (strips, skeletons, avatar wells).
  static const Color surfaceMuted = Color(0xFF0B2137);

  /// Progress tracks, shortcut wells.
  static const Color track = Color(0xFF17324B);

  static const Color border = Color(0xFF1D3A54);
  static const Color borderStrong = Color(0xFF2C5474);

  // ── Text ─────────────────────────────────────────────────────────────────

  static const Color text = Color(0xFFE8F2F7);
  static const Color textMuted = Color(0xFF8FA6BA);

  /// Tertiary labels only. Kept at 4.7:1 on [surface] so small uppercase
  /// kickers still pass the 4.5:1 text threshold.
  static const Color textFaint = Color(0xFF7E97AB);
  static const Color textOnAccent = Color(0xFF04222B);

  // ── Accent ───────────────────────────────────────────────────────────────

  /// Electric Cyan — the ELFAN identity accent.
  static const Color primary = Color(0xFF27C7D9);
  static const Color primaryDim = Color(0xFF1A93A1);

  /// 12 % cyan wash for icon tiles, chips, and selected rows.
  static const Color primaryWash = Color(0x1F27C7D9);

  /// 30 % cyan border paired with [primaryWash].
  static const Color primaryBorder = Color(0x4D27C7D9);

  /// 20 % cyan fill used as the second stop of the avatar well.
  static const Color primaryWashStrong = Color(0x3327C7D9);

  // ── Status ───────────────────────────────────────────────────────────────

  /// Emerald — active, playing, running, success. Never a theme colour.
  static const Color success = Color(0xFF38D6A5);
  static const Color successWash = Color(0x1F38D6A5);
  static const Color successBorder = Color(0x4D38D6A5);

  static const Color warning = Color(0xFFFBBF24);
  static const Color danger = Color(0xFFFCA5A5);
  static const Color dangerWash = Color(0x1FFCA5A5);
  static const Color info = Color(0xFF60A5FA);

  // ── Gradients ────────────────────────────────────────────────────────────

  /// One barely-there cyan wash behind the upper-left of a slide. Slides do not
  /// stack multiple decorative glows.
  static const Color primaryGlow = Color(0x1427C7D9);
  static const Color primaryGlowFade = Color(0x0027C7D9);

  static const LinearGradient backdrop = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [backgroundRaised, background],
  );
}

/// Frozen palette for **Slide 1 only**.
///
/// Slide 1 was approved on 2026-12-03 and must keep its exact render while the
/// rest of ELFAN TV moves to [ElfanColors] (brief §2: "Jangan mengubah Slide 1
/// secara visual"). These are the approved hex values, kept in the same token
/// file so there is still a single colour source. Do not use them for new work.
///
/// Once a Slide 1 visual update is approved, migrate its widgets to
/// [ElfanColors] and delete this class.
abstract final class WelcomeColors {
  static const Color background = Color(0xFF0B1220);
  static const Color backgroundRaised = Color(0xFF0F1A2B);
  static const Color surface = Color(0xFF111C2E);
  static const Color surfaceVariant = Color(0xFF16243A);
  static const Color border = Color(0xFF24405A);
  static const Color text = Color(0xFFE6F4F1);
  static const Color textMuted = Color(0xFF94A3B8);
  static const Color primary = Color(0xFF2DD4BF);
  static const Color accent = Color(0xFFF59E0B);
  static const Color danger = Color(0xFFF87171);

  // Backdrop glows, kept as tokens so Slide 1 embeds no raw hex either.
  static const Color primaryGlow = Color(0x262DD4BF);
  static const Color primaryGlowFade = Color(0x002DD4BF);
  static const Color accentGlow = Color(0x1AF59E0B);
  static const Color accentGlowFade = Color(0x00F59E0B);
}
