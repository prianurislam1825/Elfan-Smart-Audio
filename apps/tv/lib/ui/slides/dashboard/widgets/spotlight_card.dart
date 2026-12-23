import 'package:flutter/material.dart';

import '../../../../design/elfan_typography.dart';
import '../dashboard_copy.dart';
import '../dashboard_layout.dart';
import '../dashboard_models.dart';
import '../motion.dart';
import '../../../../design/elfan_colors.dart';
import 'dashboard_card.dart';

/// Panel D — santri spotlight and monthly attendance from SI SEKOLAH, 560 × 342.
///
/// The avatar and identity sit at the top; the attendance ring and its note
/// anchor the bottom of the panel, so the column never ends in empty space.
class SpotlightCard extends StatelessWidget {
  const SpotlightCard({super.key, required this.state, required this.data});

  final CardDataState state;
  final StudentSpotlight data;

  @override
  Widget build(BuildContext context) {
    final type = ElfanTypeScale.tv;
    return Slide2Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Slide2SectionHeader(
            icon: Icons.person_outline,
            title: DashboardCopy.cardSpotlight,
            trailing: state == CardDataState.ready
                ? const Slide2Chip('Profil', icon: Icons.verified_outlined)
                : null,
          ),
          const SizedBox(height: DashboardLayout.sectionHeaderGap),
          Expanded(
            child: Slide2CardBody(
              state: state,
              emptyMessage: DashboardCopy.emptySpotlight,
              emptyIcon: Icons.person_off_outlined,
              ready: () => Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(
                    height: 72,
                    child: Row(
                      children: [
                        Container(
                          width: 72,
                          height: 72,
                          alignment: Alignment.center,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [
                                ElfanColors.primaryWash,
                                ElfanColors.primaryWashStrong,
                              ],
                            ),
                            border: Border.fromBorderSide(
                              BorderSide(
                                color: ElfanColors.primaryBorder,
                                width: 1.5,
                              ),
                            ),
                          ),
                          child: Text(
                            data.initials,
                            maxLines: 1,
                            style: type
                                .style(
                                  TextRole.heading3,
                                  color: ElfanColors.primary,
                                  weight: FontWeight.w600,
                                  height: 1,
                                )
                                .copyWith(fontSize: 26, letterSpacing: 1),
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                data.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: type
                                    .style(
                                      TextRole.heading3,
                                      color: ElfanColors.text,
                                      weight: FontWeight.w600,
                                      height: 1.05,
                                    )
                                    .copyWith(
                                      fontSize: 26,
                                      letterSpacing: -0.3,
                                    ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                data.classLabel,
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
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Spacer(),
                  Container(
                    height: 1,
                    color: ElfanColors.border.withValues(alpha: 0.7),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 106,
                    child: Row(
                      children: [
                        _AttendanceRing(percent: data.attendancePercent),
                        const SizedBox(width: 18),
                        Expanded(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                DashboardCopy.attendanceTitle.toUpperCase(),
                                maxLines: 1,
                                style: type
                                    .style(
                                      TextRole.caption,
                                      color: ElfanColors.textFaint,
                                      weight: FontWeight.w600,
                                      height: 1.1,
                                      letterSpacing: 1.3,
                                    )
                                    .copyWith(fontSize: 12),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                data.note,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: type
                                    .style(
                                      TextRole.bodyLarge,
                                      color: ElfanColors.text,
                                      weight: FontWeight.w600,
                                      height: 1.1,
                                    )
                                    .copyWith(fontSize: 21),
                              ),
                              const SizedBox(height: 8),
                              _AttendanceBar(percent: data.attendancePercent),
                              const SizedBox(height: 7),
                              Text(
                                'Sumber: SI SEKOLAH · contoh data',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: type
                                    .style(
                                      TextRole.caption,
                                      color: ElfanColors.textFaint,
                                      height: 1.1,
                                    )
                                    .copyWith(fontSize: 13),
                              ),
                            ],
                          ),
                        ),
                      ],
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
}

class _AttendanceRing extends StatelessWidget {
  const _AttendanceRing({required this.percent});

  final int? percent;

  @override
  Widget build(BuildContext context) {
    final type = ElfanTypeScale.tv;
    final value = (percent ?? 0).clamp(0, 100) / 100;
    final duration = Slide2Motion.resolve(context, Slide2Motion.attendanceFill);
    return SizedBox(
      width: 96,
      height: 96,
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(begin: 0, end: value),
        duration: duration,
        curve: Curves.easeOutCubic,
        builder: (context, animated, _) => Stack(
          fit: StackFit.expand,
          children: [
            CircularProgressIndicator(
              value: animated,
              strokeWidth: 7,
              strokeCap: StrokeCap.round,
              color: ElfanColors.primary,
              backgroundColor: ElfanColors.track,
            ),
            Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    percent == null ? '—' : '${percent!}%',
                    maxLines: 1,
                    style: type
                        .style(
                          TextRole.body,
                          color: ElfanColors.text,
                          weight: FontWeight.w600,
                          height: 1,
                        )
                        .copyWith(fontSize: 24),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    DashboardCopy.attendanceCaption,
                    maxLines: 1,
                    style: type
                        .style(
                          TextRole.caption,
                          color: ElfanColors.textFaint,
                          height: 1,
                        )
                        .copyWith(fontSize: 11),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AttendanceBar extends StatelessWidget {
  const _AttendanceBar({required this.percent});

  final int? percent;

  @override
  Widget build(BuildContext context) {
    final value = (percent ?? 0).clamp(0, 100) / 100;
    return ClipRRect(
      borderRadius: const BorderRadius.all(Radius.circular(999)),
      child: SizedBox(
        height: 7,
        child: Stack(
          fit: StackFit.expand,
          children: [
            const ColoredBox(color: ElfanColors.track),
            FractionallySizedBox(
              alignment: Alignment.centerLeft,
              widthFactor: value,
              child: const ColoredBox(color: ElfanColors.primary),
            ),
          ],
        ),
      ),
    );
  }
}
