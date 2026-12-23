import 'package:flutter/widgets.dart';

/// Shared motion tokens for Slide 2.
///
/// One vocabulary for the whole dashboard so no panel invents its own timing.
/// Durations stay in the 250–600 ms band recommended for calm TV motion, while
/// the entrance is a single slow choreography that never loops.
abstract final class Slide2Motion {
  /// Total staged entrance. Panels reveal between 0 and 360 ms.
  static const Duration entrance = Duration(milliseconds: 1000);

  /// Content swap (activity change, audio track change).
  static const Duration swap = Duration(milliseconds: 380);

  /// Color/emphasis change (next prayer, agenda status, service state).
  static const Duration emphasis = Duration(milliseconds: 300);

  /// Seconds digit crossfade.
  static const Duration tick = Duration(milliseconds: 240);

  /// Equalizer loop period (one slow breath, not a strobe).
  static const Duration equalizer = Duration(milliseconds: 2400);

  /// A running equalizer settles back to its resting profile over this long
  /// when audio stops, instead of snapping.
  static const Duration equalizerSettle = Duration(milliseconds: 440);

  /// One-shot attendance ring fill when the panel appears.
  static const Duration attendanceFill = Duration(milliseconds: 760);

  static const Curve enter = Curves.easeOutCubic;
  static const Curve emphasisCurve = Curves.easeOut;

  /// Rise distance of a revealed panel, in layout units.
  static const double revealOffset = 14;

  /// Starts of each revealed panel, normalized to [entrance].
  static const double headerStart = 0;
  static const double activityStart = 0.04;
  static const double prayerStart = 0.10;
  static const double audioStart = 0.16;
  static const double spotlightStart = 0.24;
  static const double quoteStart = 0.29;
  static const double agendaStart = 0.34;

  /// Normalized length of one reveal.
  static const double revealSpan = 0.40;

  /// Whether the platform asks for reduced motion.
  static bool reduced(BuildContext context) =>
      MediaQuery.maybeOf(context)?.disableAnimations ?? false;

  /// [duration], or zero when reduced motion is requested.
  static Duration resolve(BuildContext context, Duration duration) =>
      reduced(context) ? Duration.zero : duration;
}
