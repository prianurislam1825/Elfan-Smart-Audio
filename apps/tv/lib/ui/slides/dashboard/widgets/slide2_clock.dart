import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../core/format/indonesian_date.dart';
import '../../../components/digital_clock.dart' show NowProvider;
import '../motion.dart';

/// Slide 2 clock: `HH:mm` with a crossfaded seconds field.
///
/// This is a Slide 2 copy rather than a change to the shared `DigitalClock`,
/// because Slide 1 (and its clock) is frozen. Behaviour is the same — ticks are
/// aligned to the wall-clock second and tabular figures keep the width stable —
/// with one addition: only the two-digit seconds field crossfades, so the
/// minutes never blink and the layout never moves.
class Slide2Clock extends StatefulWidget {
  const Slide2Clock({
    super.key,
    required this.timeStyle,
    required this.secondsStyle,
    this.now,
  });

  final TextStyle timeStyle;
  final TextStyle secondsStyle;
  final NowProvider? now;

  @override
  State<Slide2Clock> createState() => _Slide2ClockState();
}

class _Slide2ClockState extends State<Slide2Clock> {
  late DateTime _now;
  Timer? _alignmentTimer;
  Timer? _ticker;

  DateTime _read() => (widget.now ?? DateTime.now)();

  @override
  void initState() {
    super.initState();
    _now = _read();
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
    final reduceMotion =
        MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    final seconds = formatSecondsId(_now);

    return Semantics(
      label: 'Jam ${formatClockId(_now)} lewat $seconds detik',
      excludeSemantics: true,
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
            SizedBox(width: timeSize * 0.08),
            SizedBox(
              width: secondsSize * 1.32,
              child: AnimatedSwitcher(
                duration: reduceMotion ? Duration.zero : Slide2Motion.tick,
                switchInCurve: Curves.easeOut,
                switchOutCurve: Curves.easeIn,
                layoutBuilder: (current, previous) => Stack(
                  alignment: Alignment.centerLeft,
                  children: [...previous, if (current != null) current],
                ),
                child: Text(
                  seconds,
                  key: ValueKey(seconds),
                  maxLines: 1,
                  style: widget.secondsStyle.copyWith(fontFeatures: tabular),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
