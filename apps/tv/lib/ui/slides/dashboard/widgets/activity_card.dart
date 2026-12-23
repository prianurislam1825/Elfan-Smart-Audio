import 'package:flutter/material.dart';

import '../../../../design/elfan_typography.dart';
import '../../../components/digital_clock.dart' show NowProvider;
import '../dashboard_copy.dart';
import '../dashboard_layout.dart';
import '../dashboard_models.dart';
import '../motion.dart';
import '../../../../design/elfan_colors.dart';
import 'dashboard_card.dart';
import 'slide2_clock.dart';

/// Panel A — the running santri activity and the next one
/// (DESIGN_SPECIFICATION §12.9.5), 706 × 342.
///
/// The clock keeps the left third of the panel; the activity column carries the
/// label, title, teacher, group, and the next activity in a quiet strip at the
/// bottom. When the payload changes, only the activity column crossfades; the
/// clock and panel geometry stay put.
class ActivityCard extends StatelessWidget {
  const ActivityCard({
    super.key,
    required this.state,
    required this.data,
    this.nowProvider,
  });

  final CardDataState state;
  final ActivitySnapshot data;

  /// Injectable clock for tests and previews.
  final NowProvider? nowProvider;

  @override
  Widget build(BuildContext context) {
    return Slide2Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Slide2SectionHeader(
            icon: Icons.school_outlined,
            title: DashboardCopy.cardActivity,
            trailing: state == CardDataState.ready
                ? const Slide2Chip(
                    DashboardCopy.activityLive,
                    tone: Slide2ChipTone.active,
                    dot: true,
                  )
                : null,
          ),
          const SizedBox(height: DashboardLayout.sectionHeaderGap),
          Expanded(
            child: Slide2CardBody(
              state: state,
              emptyMessage: DashboardCopy.emptyActivity,
              emptyIcon: Icons.event_busy,
              ready: () => Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(
                    width: DashboardLayout.activityClockWidth,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'JAM SEKARANG',
                          maxLines: 1,
                          style: _micro(ElfanColors.primary),
                        ),
                        const SizedBox(height: 8),
                        Slide2Clock(
                          timeStyle: TextStyle(
                            fontSize: DashboardLayout.clockSize,
                            height: 1,
                            color: ElfanColors.text,
                            fontWeight: FontWeight.w300,
                            letterSpacing: -DashboardLayout.clockSize * 0.04,
                          ),
                          secondsStyle: TextStyle(
                            fontSize: DashboardLayout.clockSize * 0.28,
                            height: 1,
                            color: ElfanColors.primary,
                            fontWeight: FontWeight.w500,
                          ),
                          now: nowProvider,
                        ),
                        const SizedBox(height: 7),
                        Text(
                          '${DashboardCopy.clockZone} · Waktu setempat',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: ElfanTypeScale.tv
                              .style(
                                TextRole.caption,
                                color: ElfanColors.textFaint,
                                height: 1.1,
                              )
                              .copyWith(fontSize: 16),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: DashboardLayout.activityDividerGap),
                  Container(
                    width: 1,
                    color: ElfanColors.border.withValues(alpha: 0.8),
                  ),
                  const SizedBox(width: DashboardLayout.activityDividerGap),
                  Expanded(
                    child: AnimatedSwitcher(
                      duration: Slide2Motion.resolve(
                        context,
                        Slide2Motion.swap,
                      ),
                      switchInCurve: Curves.easeOutCubic,
                      switchOutCurve: Curves.easeInCubic,
                      layoutBuilder: (current, previous) => Stack(
                        alignment: Alignment.topLeft,
                        children: [...previous, if (current != null) current],
                      ),
                      transitionBuilder: (child, animation) => FadeTransition(
                        opacity: animation,
                        child: Transform.translate(
                          offset: Offset(0, (1 - animation.value) * 8),
                          child: child,
                        ),
                      ),
                      child: Column(
                        key: ValueKey(
                          '${data.current.title}|${data.current.timeRange}|'
                          '${data.next.title}|${data.next.timeRange}',
                        ),
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            DashboardCopy.activityNow.toUpperCase(),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: _micro(ElfanColors.primary),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            data.current.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: ElfanTypeScale.tv
                                .style(
                                  TextRole.heading3,
                                  color: ElfanColors.text,
                                  weight: FontWeight.w600,
                                  height: 1.04,
                                )
                                .copyWith(fontSize: 40, letterSpacing: -0.4),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            data.current.timeRange,
                            maxLines: 1,
                            style: ElfanTypeScale.tv
                                .style(
                                  TextRole.caption,
                                  color: ElfanColors.textMuted,
                                  height: 1.1,
                                )
                                .copyWith(fontSize: 18),
                          ),
                          const SizedBox(height: 10),
                          _MetaRow(
                            icon: Icons.person_outline,
                            text:
                                data.current.teacher ??
                                DashboardCopy.activityTeacherFallback,
                          ),
                          const SizedBox(height: 4),
                          _MetaRow(
                            icon: Icons.groups_outlined,
                            text:
                                data.current.groupLabel ??
                                DashboardCopy.activityGroupFallback,
                          ),
                          const Spacer(),
                          _NextActivity(data: data.next),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  TextStyle _micro(Color color) => ElfanTypeScale.tv
      .style(
        TextRole.caption,
        color: color,
        weight: FontWeight.w600,
        height: 1.1,
        letterSpacing: 1.5,
      )
      .copyWith(fontSize: 13);
}

class _MetaRow extends StatelessWidget {
  const _MetaRow({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 18, color: ElfanColors.textFaint),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: ElfanTypeScale.tv
                .style(
                  TextRole.caption,
                  color: ElfanColors.textMuted,
                  height: 1.1,
                )
                .copyWith(fontSize: 17),
          ),
        ),
      ],
    );
  }
}

/// The next activity, held in a muted strip so it never competes with the
/// running one but still reads as a distinct piece of information.
class _NextActivity extends StatelessWidget {
  const _NextActivity({required this.data});

  final StudentActivity data;

  @override
  Widget build(BuildContext context) {
    final type = ElfanTypeScale.tv;
    return Container(
      height: 50,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: const BoxDecoration(
        color: ElfanColors.surfaceMuted,
        borderRadius: BorderRadius.all(Radius.circular(14)),
        border: Border.fromBorderSide(BorderSide(color: ElfanColors.border)),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.arrow_forward_rounded,
            size: 18,
            color: ElfanColors.primary,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  DashboardCopy.activityNext.toUpperCase(),
                  maxLines: 1,
                  style: type
                      .style(
                        TextRole.caption,
                        color: ElfanColors.textFaint,
                        weight: FontWeight.w600,
                        height: 1.1,
                        letterSpacing: 1.2,
                      )
                      .copyWith(fontSize: 11),
                ),
                const SizedBox(height: 2),
                Text(
                  '${data.startLabel} · ${data.title}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: type
                      .style(
                        TextRole.caption,
                        color: ElfanColors.text,
                        weight: FontWeight.w600,
                        height: 1.1,
                      )
                      .copyWith(fontSize: 18),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
