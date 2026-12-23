import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/format/hijri_date.dart';
import '../../design/elfan_colors.dart';
import 'digital_clock.dart' show NowProvider;

/// Live Hijri date for the identity card.
///
/// The value is real: it is converted from the device's local Gregorian date by
/// [hijriDateFor] (Umm al-Qura month starts), not a placeholder. The widget
/// refreshes once a minute so the date flips at local midnight together with
/// the Gregorian date in the header.
class HijriDateLabel extends StatefulWidget {
  const HijriDateLabel({
    super.key,
    required this.caption,
    required this.captionStyle,
    required this.dateStyle,
    required this.gap,
    this.nowProvider,
    this.offsetDays = hijriInstitutionOffsetDays,
  });

  /// Small label above the date, e.g. `Tanggal Hijriah`.
  final String caption;
  final TextStyle captionStyle;
  final TextStyle dateStyle;

  /// Space between caption and date.
  final double gap;

  /// Injectable time source for tests and previews.
  final NowProvider? nowProvider;

  /// Institutional correction in days (see [hijriInstitutionOffsetDays]).
  final int offsetDays;

  @override
  State<HijriDateLabel> createState() => _HijriDateLabelState();
}

class _HijriDateLabelState extends State<HijriDateLabel> {
  late DateTime _now;
  Timer? _timer;

  DateTime _read() => (widget.nowProvider ?? DateTime.now)();

  @override
  void initState() {
    super.initState();
    _now = _read();
    _timer = Timer.periodic(const Duration(minutes: 1), (_) {
      if (!mounted) return;
      setState(() => _now = _read());
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final hijri = hijriDateFor(_now, offsetDays: widget.offsetDays);
    final label = hijri?.formatted;

    return Semantics(
      label: label == null
          ? '${widget.caption} tidak tersedia'
          : '${widget.caption}: $label',
      excludeSemantics: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(
            widget.caption,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: widget.captionStyle,
          ),
          SizedBox(height: widget.gap),
          // Never clipped: a wide date scales down inside the card instead of
          // pushing the clock or the footer out of the safe area.
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              label ?? 'Di luar rentang kalender',
              maxLines: 1,
              style: label == null
                  ? widget.dateStyle.copyWith(color: WelcomeColors.textMuted)
                  : widget.dateStyle,
            ),
          ),
        ],
      ),
    );
  }
}
