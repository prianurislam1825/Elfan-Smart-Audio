import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/format/indonesian_date.dart';

/// Returns the current local time. Inject a fixed value in tests/previews.
typedef NowProvider = DateTime Function();

/// Large 24-hour digital clock (`HH:mm` + seconds).
///
/// Only this subtree is rebuilt every second, so the slide never relayouts.
/// Tabular figures keep the digits from shifting as the time changes.
///
/// The seconds are part of the clock, not a separate figure: they sit on the
/// same baseline, close to the minutes, and at a fraction of their size. Both
/// fields reserve a fixed width (two tabular digits) so a tick never moves the
/// composition.
class DigitalClock extends StatefulWidget {
  const DigitalClock({
    super.key,
    required this.timeStyle,
    required this.secondsStyle,
    this.now,
  });

  final TextStyle timeStyle;
  final TextStyle secondsStyle;
  final NowProvider? now;

  @override
  State<DigitalClock> createState() => _DigitalClockState();
}

class _DigitalClockState extends State<DigitalClock> {
  late DateTime _now;
  Timer? _alignmentTimer;
  Timer? _ticker;

  DateTime _read() => (widget.now ?? DateTime.now)();

  @override
  void initState() {
    super.initState();
    _now = _read();
    // Align ticks to the wall-clock second so seconds do not lag.
    _alignmentTimer = Timer(
      Duration(milliseconds: 1000 - _now.millisecond),
      () {
        if (!mounted) return;
        setState(() => _now = _read());
        _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
          if (!mounted) return;
          setState(() => _now = _read());
        });
      },
    );
  }

  @override
  void dispose() {
    _alignmentTimer?.cancel();
    _ticker?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tabular = <FontFeature>[FontFeature.tabularFigures()];
    final timeSize = widget.timeStyle.fontSize ?? 48;
    final secondsSize = widget.secondsStyle.fontSize ?? 16;
    return Semantics(
      label: 'Jam ${formatClockId(_now)} lewat ${formatSecondsId(_now)} detik',
      excludeSemantics: true,
      // The clock keeps its fixed size wherever it fits (all TV slides). Only a
      // narrow adaptive card may scale it down instead of clipping it.
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Text(
              formatClockId(_now),
              maxLines: 1,
              style: widget.timeStyle.copyWith(fontFeatures: tabular),
            ),
            // Tight, baseline-aligned gap: the seconds read as the last field of
            // the same clock, not as a separate number next to it.
            SizedBox(width: timeSize * 0.08),
            // Fixed slot for two tabular digits keeps the row width constant.
            SizedBox(
              width: secondsSize * 1.28,
              child: Text(
                formatSecondsId(_now),
                maxLines: 1,
                textAlign: TextAlign.start,
                style: widget.secondsStyle.copyWith(fontFeatures: tabular),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
