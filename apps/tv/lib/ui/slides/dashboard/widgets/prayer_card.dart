import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../design/elfan_typography.dart';
import '../../../components/digital_clock.dart' show NowProvider;
import '../dashboard_copy.dart';
import '../dashboard_layout.dart';
import '../dashboard_models.dart';
import '../motion.dart';
import '../../../../design/elfan_colors.dart';
import 'dashboard_card.dart';

/// Panel B — the five daily prayers, 414 × 342.
///
/// One fixed row per prayer. The next prayer is the only row with a mint wash,
/// accent icon, accent time, and a second line showing how long remains; the
/// row keeps its 44-unit height, so changing `isNext` never reflows the panel.
class PrayerCard extends StatefulWidget {
  const PrayerCard({
    super.key,
    required this.state,
    required this.data,
    this.nowProvider,
  });

  final CardDataState state;
  final PrayerSnapshot data;

  /// Injectable clock for tests and previews.
  final NowProvider? nowProvider;

  @override
  State<PrayerCard> createState() => _PrayerCardState();
}

class _PrayerCardState extends State<PrayerCard> {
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

  /// Remaining time to [timeLabel] in the same local day, or `null` when the
  /// label cannot be parsed.
  String? _remainingFor(String timeLabel) {
    final parts = timeLabel.split('.');
    if (parts.length != 2) return null;
    final hour = int.tryParse(parts[0]);
    final minute = int.tryParse(parts[1]);
    if (hour == null || minute == null || hour < 0 || hour > 23) return null;
    if (minute < 0 || minute > 59) return null;
    final target = hour * 60 + minute;
    final current = _now.hour * 60 + _now.minute;
    final diff = target - current;
    if (diff <= 0) return DashboardCopy.prayerRemaining(0, 0);
    return DashboardCopy.prayerRemaining(diff ~/ 60, diff % 60);
  }

  @override
  Widget build(BuildContext context) {
    return Slide2Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Slide2SectionHeader(
            icon: Icons.mosque,
            title: DashboardCopy.cardPrayer,
          ),
          const SizedBox(height: DashboardLayout.sectionHeaderGap),
          Expanded(
            child: Slide2CardBody(
              state: widget.state,
              emptyMessage: DashboardCopy.emptyPrayer,
              emptyIcon: Icons.mosque,
              ready: () => Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var index = 0; index < widget.data.times.length; index++)
                    _PrayerRow(
                      prayer: widget.data.times[index],
                      remaining: widget.data.times[index].isNext
                          ? _remainingFor(widget.data.times[index].timeLabel)
                          : null,
                    ),
                  const Spacer(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PrayerRow extends StatelessWidget {
  const _PrayerRow({required this.prayer, this.remaining});

  final PrayerTime prayer;
  final String? remaining;

  static IconData _iconFor(String name) {
    return switch (name.toLowerCase()) {
      'subuh' => Icons.wb_twilight,
      'zuhur' => Icons.wb_sunny_outlined,
      'asar' => Icons.wb_sunny,
      'magrib' => Icons.wb_twilight,
      'isya' => Icons.nightlight_outlined,
      _ => Icons.mosque,
    };
  }

  @override
  Widget build(BuildContext context) {
    final type = ElfanTypeScale.tv;
    final isNext = prayer.isNext;
    final duration = Slide2Motion.resolve(context, Slide2Motion.emphasis);
    final accent = ElfanColors.primary;
    final textColor = isNext
        ? accent
        : prayer.isCurrent
        ? ElfanColors.text
        : ElfanColors.textMuted;

    return Semantics(
      label:
          '${prayer.name} ${prayer.timeLabel}'
          '${prayer.isCurrent ? ', waktu salat saat ini' : ''}'
          '${isNext ? ', waktu salat berikutnya' : ''}',
      excludeSemantics: true,
      child: AnimatedContainer(
        duration: duration,
        curve: Slide2Motion.emphasisCurve,
        height: DashboardLayout.prayerRowHeight,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        decoration: BoxDecoration(
          color: isNext ? ElfanColors.primaryWash : Colors.transparent,
          borderRadius: const BorderRadius.all(Radius.circular(12)),
          border: Border.all(
            color: isNext ? ElfanColors.primaryBorder : Colors.transparent,
          ),
        ),
        child: Row(
          children: [
            Icon(_iconFor(prayer.name), size: 18, color: textColor),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      if (prayer.isCurrent && !isNext) ...[
                        Container(
                          width: 5,
                          height: 5,
                          decoration: const BoxDecoration(
                            color: ElfanColors.success,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 6),
                      ],
                      Expanded(
                        child: Text(
                          prayer.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: type
                              .style(
                                TextRole.caption,
                                color: textColor,
                                weight: isNext
                                    ? FontWeight.w600
                                    : FontWeight.w400,
                                height: 1.05,
                              )
                              .copyWith(fontSize: 21),
                        ),
                      ),
                    ],
                  ),
                  if (isNext && remaining != null) ...[
                    const SizedBox(height: 1),
                    Text(
                      '${DashboardCopy.prayerNextCaption} · $remaining',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: type
                          .style(
                            TextRole.caption,
                            color: ElfanColors.primary,
                            height: 1.05,
                          )
                          .copyWith(fontSize: 14),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 8),
            AnimatedDefaultTextStyle(
              duration: duration,
              curve: Slide2Motion.emphasisCurve,
              style: type
                  .style(
                    TextRole.body,
                    color: isNext ? accent : ElfanColors.text,
                    weight: isNext ? FontWeight.w600 : FontWeight.w400,
                    height: 1,
                  )
                  .copyWith(fontSize: 23),
              child: Text(prayer.timeLabel, maxLines: 1),
            ),
          ],
        ),
      ),
    );
  }
}
