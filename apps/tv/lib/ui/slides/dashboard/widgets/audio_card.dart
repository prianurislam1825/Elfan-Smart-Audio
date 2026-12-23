import 'package:flutter/material.dart';

import '../../../../design/elfan_typography.dart';
import '../dashboard_copy.dart';
import '../dashboard_layout.dart';
import '../dashboard_models.dart';
import '../motion.dart';
import '../../../../design/elfan_colors.dart';
import 'audio_equalizer.dart';
import 'dashboard_card.dart';

/// Panel C — ELFAN Smart Audio, 560 × 342.
///
/// The panel keeps a clear audio identity: mint status, a wide equalizer beside
/// the running track, the next item in its own strip, and the six services as
/// compact chips. The visualizer only breathes while a service is playing.
class AudioCard extends StatelessWidget {
  const AudioCard({super.key, required this.state, required this.data});

  final CardDataState state;
  final AudioSnapshot data;

  bool get _isPlaying => data.services.any(
    (service) => service.state == AudioServiceState.playing,
  );

  @override
  Widget build(BuildContext context) {
    final type = ElfanTypeScale.tv;
    final reduceMotion = Slide2Motion.reduced(context);
    return Slide2Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Slide2SectionHeader(
            icon: Icons.graphic_eq,
            title: DashboardCopy.cardAudio,
            trailing: state == CardDataState.ready
                ? Slide2Chip(
                    _isPlaying
                        ? DashboardCopy.audioNowPlaying
                        : DashboardCopy.audioStandby,
                    tone: _isPlaying
                        ? Slide2ChipTone.active
                        : Slide2ChipTone.neutral,
                    dot: true,
                  )
                : null,
          ),
          const SizedBox(height: DashboardLayout.sectionHeaderGap),
          Expanded(
            child: Slide2CardBody(
              state: state,
              emptyMessage: DashboardCopy.emptyAudio,
              emptyIcon: Icons.volume_off_outlined,
              ready: () => Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(
                    height: 78,
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                (_isPlaying ? 'TRACK AKTIF' : 'SIAP MEMUTAR'),
                                maxLines: 1,
                                style: type
                                    .style(
                                      TextRole.caption,
                                      color: _isPlaying
                                          ? ElfanColors.success
                                          : ElfanColors.textFaint,
                                      weight: FontWeight.w600,
                                      height: 1.1,
                                      letterSpacing: 1.5,
                                    )
                                    .copyWith(fontSize: 12),
                              ),
                              const SizedBox(height: 6),
                              AnimatedSwitcher(
                                duration: reduceMotion
                                    ? Duration.zero
                                    : Slide2Motion.swap,
                                switchInCurve: Curves.easeOutCubic,
                                layoutBuilder: (current, previous) => Stack(
                                  alignment: Alignment.centerLeft,
                                  children: [
                                    ...previous,
                                    if (current != null) current,
                                  ],
                                ),
                                child: Text(
                                  data.headline,
                                  key: ValueKey(data.headline),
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
                                        fontSize: 29,
                                        letterSpacing: -0.3,
                                      ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        AudioEqualizer(
                          active: _isPlaying,
                          barCount: 11,
                          height: 52,
                          barWidth: 5,
                          gap: 5,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  _NextAudio(detail: data.detail),
                  const Spacer(),
                  for (var row = 0; row < 2; row++) ...[
                    if (row > 0) const SizedBox(height: 6),
                    SizedBox(
                      height: 30,
                      child: Row(
                        children: [
                          for (var column = 0; column < 3; column++) ...[
                            if (column > 0) const SizedBox(width: 8),
                            Expanded(
                              child: _ServiceChip(
                                service: _serviceAt(row * 3 + column),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  AudioService? _serviceAt(int index) =>
      index < data.services.length ? data.services[index] : null;
}

class _NextAudio extends StatelessWidget {
  const _NextAudio({required this.detail});

  final String detail;

  @override
  Widget build(BuildContext context) {
    final type = ElfanTypeScale.tv;
    return Container(
      height: 46,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: const BoxDecoration(
        color: ElfanColors.surfaceMuted,
        borderRadius: BorderRadius.all(Radius.circular(14)),
        border: Border.fromBorderSide(BorderSide(color: ElfanColors.border)),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.skip_next_rounded,
            size: 20,
            color: ElfanColors.primary,
          ),
          const SizedBox(width: 10),
          Text(
            DashboardCopy.audioNext.toUpperCase(),
            maxLines: 1,
            style: type
                .style(
                  TextRole.caption,
                  color: ElfanColors.textFaint,
                  weight: FontWeight.w600,
                  height: 1.1,
                  letterSpacing: 1.2,
                )
                .copyWith(fontSize: 12),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              detail,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: type
                  .style(
                    TextRole.caption,
                    color: ElfanColors.text,
                    weight: FontWeight.w500,
                    height: 1.1,
                  )
                  .copyWith(fontSize: 18),
            ),
          ),
        ],
      ),
    );
  }
}

class _ServiceChip extends StatelessWidget {
  const _ServiceChip({this.service});

  final AudioService? service;

  @override
  Widget build(BuildContext context) {
    if (service == null) return const SizedBox.shrink();
    final type = ElfanTypeScale.tv;
    final playing = service!.state == AudioServiceState.playing;
    final queued = service!.state == AudioServiceState.queued;
    final color = playing ? ElfanColors.success : ElfanColors.textMuted;
    final dotColor = playing
        ? ElfanColors.success
        : queued
        ? ElfanColors.primary
        : ElfanColors.borderStrong;
    return Semantics(
      label:
          '${service!.label}, '
          '${playing ? DashboardCopy.audioServicePlaying : DashboardCopy.audioServiceIdle}',
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 9),
        decoration: BoxDecoration(
          color: playing ? ElfanColors.successWash : ElfanColors.surfaceMuted,
          borderRadius: const BorderRadius.all(Radius.circular(999)),
          border: Border.all(
            color: playing ? ElfanColors.successBorder : ElfanColors.border,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(
                color: dotColor,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 7),
            Expanded(
              child: Text(
                service!.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: type
                    .style(
                      TextRole.caption,
                      color: color,
                      weight: playing ? FontWeight.w600 : FontWeight.w400,
                      height: 1.1,
                    )
                    .copyWith(fontSize: 15),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
