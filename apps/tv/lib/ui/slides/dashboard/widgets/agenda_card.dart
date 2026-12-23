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

/// Panel F — today's academic agenda from SI SEKOLAH, 560 × 342.
///
/// A compact timeline of the three nearest entries. The entry that started most
/// recently is marked as running from the clock and the entry labels alone —
/// the payload carries start labels, not durations, so no progress bar or end
/// time is invented. The marker updates once a minute.
class AgendaCard extends StatefulWidget {
  const AgendaCard({
    super.key,
    required this.state,
    required this.data,
    this.nowProvider,
  });

  final CardDataState state;
  final AgendaSnapshot data;

  /// Injectable clock for tests and previews.
  final NowProvider? nowProvider;

  @override
  State<AgendaCard> createState() => _AgendaCardState();
}

class _AgendaCardState extends State<AgendaCard> {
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

  /// Index of the entry whose start time has passed most recently, or `null`
  /// when the day has not started yet.
  int? get _runningIndex {
    final nowMinutes = _now.hour * 60 + _now.minute;
    int? running;
    for (var index = 0; index < widget.data.entries.length; index++) {
      final start = _minutesOf(widget.data.entries[index].timeLabel);
      if (start == null) continue;
      if (start <= nowMinutes) running = index;
    }
    return running;
  }

  static int? _minutesOf(String label) {
    final parts = label.split('.');
    if (parts.length != 2) return null;
    final hour = int.tryParse(parts[0]);
    final minute = int.tryParse(parts[1]);
    if (hour == null || minute == null) return null;
    if (hour < 0 || hour > 23 || minute < 0 || minute > 59) return null;
    return hour * 60 + minute;
  }

  @override
  Widget build(BuildContext context) {
    final type = ElfanTypeScale.tv;
    final entries = widget.data.entries
        .take(DashboardLayout.agendaVisibleEntries)
        .toList();
    final running = _runningIndex;
    return Slide2Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Slide2SectionHeader(
            icon: Icons.calendar_month_outlined,
            title: DashboardCopy.cardAgenda,
            trailing: null,
          ),
          const SizedBox(height: DashboardLayout.sectionHeaderGap),
          Expanded(
            child: Slide2CardBody(
              state: widget.state,
              emptyMessage: DashboardCopy.emptyAgenda,
              emptyIcon: Icons.event_note,
              ready: () => Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var index = 0; index < entries.length; index++)
                    _AgendaRow(
                      entry: entries[index],
                      status: running == null
                          ? _Status.next
                          : index < running
                          ? _Status.done
                          : index == running
                          ? _Status.live
                          : _Status.next,
                      isLast: index == entries.length - 1,
                    ),
                  const Spacer(),
                  Text(
                    DashboardCopy.moreAgenda(widget.data.moreCount),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: type
                        .style(
                          TextRole.caption,
                          color: ElfanColors.textMuted,
                          height: 1.1,
                        )
                        .copyWith(fontSize: 14),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

enum _Status { done, live, next }

class _AgendaRow extends StatelessWidget {
  const _AgendaRow({
    required this.entry,
    required this.status,
    required this.isLast,
  });

  final AgendaEntry entry;
  final _Status status;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final type = ElfanTypeScale.tv;
    final duration = Slide2Motion.resolve(context, Slide2Motion.emphasis);
    final live = status == _Status.live;
    final done = status == _Status.done;
    final titleColor = done
        ? ElfanColors.textMuted.withValues(alpha: 0.72)
        : ElfanColors.text;
    final statusColor = switch (status) {
      _Status.live => ElfanColors.success,
      _Status.next => ElfanColors.primary,
      _Status.done => ElfanColors.textFaint,
    };
    final statusLabel = switch (status) {
      _Status.live => DashboardCopy.agendaStatusLive,
      _Status.next => DashboardCopy.agendaStatusNext,
      _Status.done => DashboardCopy.agendaStatusDone,
    };

    return Semantics(
      label: '${entry.timeLabel}, ${entry.title}, $statusLabel',
      excludeSemantics: true,
      child: SizedBox(
        height: DashboardLayout.agendaRowHeight,
        child: Row(
          children: [
            SizedBox(
              width: 52,
              child: Text(
                entry.timeLabel,
                maxLines: 1,
                style: type
                    .style(
                      TextRole.caption,
                      color: live ? ElfanColors.primary : ElfanColors.textMuted,
                      weight: live ? FontWeight.w600 : FontWeight.w400,
                      height: 1.1,
                    )
                    .copyWith(fontSize: 17),
              ),
            ),
            SizedBox(
              width: 20,
              height: DashboardLayout.agendaRowHeight,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Positioned(
                    top: 0,
                    bottom: isLast ? DashboardLayout.agendaRowHeight / 2 : 0,
                    child: Container(
                      width: 1,
                      color: ElfanColors.border.withValues(alpha: 0.8),
                    ),
                  ),
                  AnimatedContainer(
                    duration: duration,
                    width: live ? 11 : 8,
                    height: live ? 11 : 8,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: live
                          ? ElfanColors.success
                          : done
                          ? ElfanColors.borderStrong
                          : ElfanColors.surfaceMuted,
                      border: Border.all(
                        color: live
                            ? ElfanColors.success
                            : statusColor.withValues(alpha: 0.8),
                        width: 1.5,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AnimatedDefaultTextStyle(
                    duration: duration,
                    curve: Slide2Motion.emphasisCurve,
                    style: type
                        .style(
                          TextRole.body,
                          color: titleColor,
                          weight: live ? FontWeight.w600 : FontWeight.w400,
                          height: 1.1,
                        )
                        .copyWith(fontSize: 21),
                    child: Text(
                      entry.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Row(
                    children: [
                      Container(
                        width: 5,
                        height: 5,
                        decoration: BoxDecoration(
                          color: statusColor,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        statusLabel,
                        maxLines: 1,
                        style: type
                            .style(
                              TextRole.caption,
                              color: statusColor,
                              weight: weightFor(status),
                              height: 1.1,
                              letterSpacing: 0.4,
                            )
                            .copyWith(fontSize: 13),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  static FontWeight weightFor(_Status status) =>
      status == _Status.done ? FontWeight.w400 : FontWeight.w600;
}
