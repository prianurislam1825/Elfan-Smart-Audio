import '../../../core/layout/slide_canvas.dart';

/// Geometry of Slide 2 (dashboard redesign v3) on the shared 1920×1080 canvas.
///
/// The frame (canvas, overscan-safe insets, header/footer heights) still comes
/// from [SlideCanvas], so Slide 2 shares the exact frame of Slide 1. Only the
/// composition lives here; Slide 1 stays on K-1 and is untouched.
///
/// The content area uses the approved K-4 dashboard pattern
/// (DESIGN_SPECIFICATION §12.9.3): three columns in each of two equal rows.
///
/// ``` text
/// row 1 (342): aktivitas 706 | 24 | salat 414 | 24 | audio 560
/// row gap 24
/// row 2 (342): santri 560    | 24 | kutipan 560 | 24 | agenda 560
/// ```
///
/// 706 + 24 + 414 + 24 + 560 = 1728; 3 × 560 + 2 × 24 = 1728.
/// 2 × 342 + 24 = 708, the `SlideCanvas.contentHeight`.
abstract final class DashboardLayout {
  // ── Grid ─────────────────────────────────────────────────────────────────

  /// Equal content rows: 342 = 3 × 98 + 2 × 24 (DESIGN_SPECIFICATION §12.4).
  static const double rowHeight = 342;
  static const double rowGap = 24;
  static const double columnGap = 24;

  // ── Panels ───────────────────────────────────────────────────────────────

  static const double panelRadius = 20;
  static const double panelPadding = 24;

  /// Identity line of every panel: icon tile + section name + optional chip.
  static const double sectionHeaderHeight = 44;

  /// Space between the section header and the card body.
  static const double sectionHeaderGap = 12;

  /// 342 − 2 × 24 − 44 − 12.
  static const double bodyHeight =
      rowHeight - panelPadding * 2 - sectionHeaderHeight - sectionHeaderGap;

  // ── Row 1 ────────────────────────────────────────────────────────────────

  /// 706 + 24 + 414 + 24 + 560 = 1728.
  static const double activityWidth = 706;
  static const double prayerWidth = 414;
  static const double audioWidth = 560;

  /// Clock column inside the activity card. 300 + 24 + 1 + 24 + 309 = 658,
  /// the card's inner width.
  static const double activityClockWidth = 300;
  static const double activityDividerGap = 24;

  /// `display` is 104; 92 keeps `HH:mm` + seconds inside the 300-unit column
  /// without per-text scaling. The clock is still the largest figure on the
  /// slide.
  static const double clockSize = 92;

  /// Five fixed-height rows; the next prayer grows its own row's content, never
  /// the row geometry.
  static const double prayerRowHeight = 44;
  static const int prayerRows = 5;

  // ── Row 2 ────────────────────────────────────────────────────────────────

  /// 3 × 560 + 2 × 24 = 1728.
  static const double cardWidth = 560;

  /// Three visible agenda entries, 64 units each.
  static const double agendaRowHeight = 64;
  static const int agendaVisibleEntries = 3;

  // ── Guards ───────────────────────────────────────────────────────────────

  /// Width of the first row including its two gutters.
  static const double rowOneWidth =
      activityWidth + columnGap + prayerWidth + columnGap + audioWidth;

  /// Width of the second row including its two gutters.
  static const double rowTwoWidth = cardWidth * 3 + columnGap * 2;

  static const bool fillsSafeWidth = rowOneWidth == 1728 && rowTwoWidth == 1728;

  static const double contentHeight = SlideCanvas.contentHeight;

  static const bool fillsContentHeight = rowHeight * 2 + rowGap == 708;
}
