import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../core/format/hijri_date.dart';
import '../../../../core/format/indonesian_date.dart';
import '../../../../design/elfan_colors.dart';
import '../../../../design/elfan_typography.dart';
import '../../../components/digital_clock.dart' show NowProvider;
import '../../../components/slide_indicator.dart';
import '../dashboard_copy.dart';

/// Slide 2 header: ELFAN identity, the day's Gregorian and Hijri dates, and a
/// compact digital clock.
///
/// The visual vocabulary is Slide 1's approved header: a thin cyan bar, the
/// `ELFAN TV` eyebrow in Electric Cyan, and a quiet secondary line. The clock is
/// deliberately smaller than the hero clock inside panel A: the header states
/// the time, the activity panel owns it.
class Slide2Header extends StatefulWidget {
  const Slide2Header({super.key, this.nowProvider});

  final NowProvider? nowProvider;

  @override
  State<Slide2Header> createState() => _Slide2HeaderState();
}

class _Slide2HeaderState extends State<Slide2Header> {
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
    final type = ElfanTypeScale.tv;
    final hijri = hijriDateFor(_now)?.formatted;
    return Row(
      children: [
        // Identity — same eyebrow treatment as the approved Slide 1 header.
        Container(
          width: 5,
          height: 54,
          decoration: const BoxDecoration(
            color: ElfanColors.primary,
            borderRadius: BorderRadius.all(Radius.circular(999)),
          ),
        ),
        const SizedBox(width: 14),
        Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              DashboardCopy.brandWordmark,
              maxLines: 1,
              style: type
                  .style(
                    TextRole.heading3,
                    color: ElfanColors.primary,
                    weight: FontWeight.w600,
                    height: 1,
                  )
                  .copyWith(fontSize: 30, letterSpacing: 3.2),
            ),
            const SizedBox(height: 7),
            Text(
              DashboardCopy.brandSystem,
              maxLines: 1,
              style: type
                  .style(
                    TextRole.caption,
                    color: ElfanColors.textMuted,
                    weight: FontWeight.w600,
                    height: 1,
                    letterSpacing: 2.4,
                  )
                  .copyWith(fontSize: 13),
            ),
          ],
        ),
        const Spacer(),
        // Date + Hijri, centred in the remaining header.
        Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(
              formatLongDateId(_now),
              maxLines: 1,
              style: type
                  .style(
                    TextRole.body,
                    color: ElfanColors.text,
                    weight: FontWeight.w500,
                    height: 1,
                  )
                  .copyWith(fontSize: 23),
            ),
            const SizedBox(height: 7),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.calendar_today_outlined,
                  size: 14,
                  color: ElfanColors.textFaint,
                ),
                const SizedBox(width: 7),
                Text(
                  hijri ?? 'Kalender Hijriah tidak tersedia',
                  maxLines: 1,
                  style: type
                      .style(
                        TextRole.caption,
                        color: ElfanColors.textMuted,
                        height: 1,
                      )
                      .copyWith(fontSize: 16),
                ),
              ],
            ),
          ],
        ),
        const Spacer(),
        Container(width: 1, height: 54, color: ElfanColors.border),
        const SizedBox(width: 26),
        // Compact clock; the hero clock lives in panel A.
        Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              'WAKTU LOKAL',
              maxLines: 1,
              style: type
                  .style(
                    TextRole.caption,
                    color: ElfanColors.textFaint,
                    weight: FontWeight.w600,
                    height: 1,
                    letterSpacing: 1.4,
                  )
                  .copyWith(fontSize: 11),
            ),
            const SizedBox(height: 5),
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(
                  formatClockId(_now),
                  maxLines: 1,
                  style: const TextStyle(
                    fontSize: 44,
                    height: 1,
                    color: ElfanColors.text,
                    fontWeight: FontWeight.w300,
                    letterSpacing: -1.2,
                    fontFeatures: [FontFeature.tabularFigures()],
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  DashboardCopy.clockZone,
                  maxLines: 1,
                  style: type
                      .style(
                        TextRole.caption,
                        color: ElfanColors.primary,
                        weight: FontWeight.w600,
                        height: 1,
                        letterSpacing: 1.2,
                      )
                      .copyWith(fontSize: 13),
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }
}

/// Slide 2 footer: location, preview marker, and slide position.
///
/// Same position, type scale, and indicator as Slide 1's footer, so the two
/// slides share one chrome. The `PRATINJAU · DATA CONTOH` marker stays so a
/// visual stage can never be mistaken for a live dashboard.
class Slide2Footer extends StatelessWidget {
  const Slide2Footer({
    super.key,
    required this.slideIndex,
    required this.slideCount,
    this.isPreview = true,
    this.locationLabel = defaultLocationLabel,
  });

  /// Mirrors `WelcomeCopy.locationPlaceholder`; duplicated here rather than
  /// imported so Slide 1's approved copy file stays untouched and independent.
  static const String defaultLocationLabel = 'Lokasi TV · belum dikonfigurasi';

  final int slideIndex;
  final int slideCount;
  final bool isPreview;
  final String locationLabel;

  @override
  Widget build(BuildContext context) {
    final type = ElfanTypeScale.tv;
    return Row(
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: const BoxDecoration(
            color: ElfanColors.primary,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            locationLabel,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: type
                .style(
                  TextRole.caption,
                  color: ElfanColors.textMuted,
                  height: 1.1,
                )
                .copyWith(fontSize: 17),
          ),
        ),
        if (isPreview)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: const BoxDecoration(
              color: ElfanColors.surfaceMuted,
              borderRadius: BorderRadius.all(Radius.circular(999)),
              border: Border.fromBorderSide(
                BorderSide(color: ElfanColors.border),
              ),
            ),
            child: Text(
              DashboardCopy.previewBadge,
              maxLines: 1,
              style: type
                  .style(
                    TextRole.caption,
                    color: ElfanColors.textMuted,
                    weight: FontWeight.w600,
                    height: 1.1,
                    letterSpacing: 0.9,
                  )
                  .copyWith(fontSize: 13),
            ),
          ),
        Expanded(
          child: Align(
            alignment: Alignment.centerRight,
            child: SlideIndicator(
              current: slideIndex,
              total: slideCount,
              labelStyle: type
                  .style(
                    TextRole.caption,
                    color: ElfanColors.primary,
                    weight: FontWeight.w600,
                  )
                  .copyWith(fontSize: 13),
              barWidth: 56,
              barHeight: 6,
              barGap: 12,
              activeColor: ElfanColors.primary,
              inactiveColor: ElfanColors.border,
            ),
          ),
        ),
      ],
    );
  }
}
