import 'package:flutter/material.dart';

import '../../../core/layout/slide_canvas.dart';
import '../../../design/elfan_colors.dart';
import '../../components/digital_clock.dart' show NowProvider;
import 'dashboard_layout.dart';
import 'dashboard_models.dart';
import 'motion.dart';
import 'widgets/activity_card.dart';
import 'widgets/agenda_card.dart';
import 'widgets/audio_card.dart';
import 'widgets/prayer_card.dart';
import 'widgets/quote_card.dart';
import 'widgets/slide2_chrome.dart';
import 'widgets/spotlight_card.dart';

/// Slide 2 — Dashboard Aktivitas Hari Ini, redesign v3 (Home Assistant
/// reference).
///
/// Six framed panels on the unified Deep Navy canvas, three per row, following
/// the approved K-4 pattern:
///
/// ``` text
/// header 120   ELFAN identity | tanggal + Hijriah | jam
/// gap 24
/// content 708
/// ├─ 342  aktivitas 706 | salat 414 | audio 560
/// ├─ 24
/// └─ 342  santri 560 | kutipan 560 | agenda 560
/// gap 24
/// footer 96
/// ```
///
/// Motion: one staged entrance (fade + 14-unit rise between 0 and 360 ms), a
/// crossfaded seconds field, in-place activity and track swaps, a next-prayer
/// emphasis that changes colour without changing row geometry, an equalizer
/// that settles when audio stops, and an agenda "running now" marker derived
/// from the clock. Reduced motion skips the entrance and freezes the
/// equalizer.
class DashboardSlide extends StatefulWidget {
  const DashboardSlide({
    super.key,
    required this.data,
    this.states = const DashboardCardStates(),
    this.nowProvider,
    this.isPreview = true,
    this.slideIndex = 1,
    this.slideCount = 6,
  });

  final DashboardData data;

  /// Per-panel visual state; defaults to all-ready.
  final DashboardCardStates states;

  /// Injectable clock for tests and previews.
  final NowProvider? nowProvider;

  /// Shows the `PRATINJAU · DATA CONTOH` marker while sample data is rendered.
  final bool isPreview;

  /// Zero-based position of this slide in the six-slide rotation (Slide 2 = 1).
  final int slideIndex;
  final int slideCount;

  @override
  State<DashboardSlide> createState() => _DashboardSlideState();
}

class _DashboardSlideState extends State<DashboardSlide>
    with SingleTickerProviderStateMixin {
  late final AnimationController _entrance = AnimationController(
    vsync: this,
    duration: Slide2Motion.entrance,
  );

  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (Slide2Motion.reduced(context)) {
      _entrance.value = 1;
    } else if (!_started) {
      _started = true;
      _entrance.forward();
    }
  }

  @override
  void dispose() {
    _entrance.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return _Slide2Backdrop(
      child: Padding(
        padding: SlideCanvas.safeInsets,
        child: ClipRect(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                height: SlideCanvas.headerHeight,
                child: _Reveal(
                  animation: _entrance,
                  start: Slide2Motion.headerStart,
                  child: Slide2Header(nowProvider: widget.nowProvider),
                ),
              ),
              const SizedBox(height: SlideCanvas.regionGap),
              SizedBox(
                height: SlideCanvas.contentHeight,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SizedBox(
                      height: DashboardLayout.rowHeight,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          SizedBox(
                            width: DashboardLayout.activityWidth,
                            child: _Reveal(
                              animation: _entrance,
                              start: Slide2Motion.activityStart,
                              child: ActivityCard(
                                state: widget.states.activity,
                                data: widget.data.activity,
                                nowProvider: widget.nowProvider,
                              ),
                            ),
                          ),
                          const SizedBox(width: DashboardLayout.columnGap),
                          SizedBox(
                            width: DashboardLayout.prayerWidth,
                            child: _Reveal(
                              animation: _entrance,
                              start: Slide2Motion.prayerStart,
                              child: PrayerCard(
                                state: widget.states.prayer,
                                data: widget.data.prayer,
                                nowProvider: widget.nowProvider,
                              ),
                            ),
                          ),
                          const SizedBox(width: DashboardLayout.columnGap),
                          SizedBox(
                            width: DashboardLayout.audioWidth,
                            child: _Reveal(
                              animation: _entrance,
                              start: Slide2Motion.audioStart,
                              child: AudioCard(
                                state: widget.states.audio,
                                data: widget.data.audio,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: DashboardLayout.rowGap),
                    SizedBox(
                      height: DashboardLayout.rowHeight,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          SizedBox(
                            width: DashboardLayout.cardWidth,
                            child: _Reveal(
                              animation: _entrance,
                              start: Slide2Motion.spotlightStart,
                              child: SpotlightCard(
                                state: widget.states.spotlight,
                                data: widget.data.spotlight,
                              ),
                            ),
                          ),
                          const SizedBox(width: DashboardLayout.columnGap),
                          SizedBox(
                            width: DashboardLayout.cardWidth,
                            child: _Reveal(
                              animation: _entrance,
                              start: Slide2Motion.quoteStart,
                              child: QuoteCard(
                                state: widget.states.quote,
                                data: widget.data.quote,
                              ),
                            ),
                          ),
                          const SizedBox(width: DashboardLayout.columnGap),
                          SizedBox(
                            width: DashboardLayout.cardWidth,
                            child: _Reveal(
                              animation: _entrance,
                              start: Slide2Motion.agendaStart,
                              child: AgendaCard(
                                state: widget.states.agenda,
                                data: widget.data.agenda,
                                nowProvider: widget.nowProvider,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: SlideCanvas.regionGap),
              SizedBox(
                height: SlideCanvas.footerHeight,
                child: Slide2Footer(
                  slideIndex: widget.slideIndex,
                  slideCount: widget.slideCount,
                  isPreview: widget.isPreview,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Deep emerald backdrop for Slide 2.
/// One static gradient plus a single, barely visible cyan wash in the upper
/// left. No stacked glows, no panel gradients. All layers are static
/// `DecoratedBox`es, so the backdrop costs no per-frame painting.
class _Slide2Backdrop extends StatelessWidget {
  const _Slide2Backdrop({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(gradient: ElfanColors.backdrop),
      child: Stack(
        fit: StackFit.expand,
        children: [
          const IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment(-0.9, -1.1),
                  radius: 1.35,
                  colors: [
                    ElfanColors.primaryGlow,
                    ElfanColors.primaryGlowFade,
                  ],
                ),
              ),
            ),
          ),
          child,
        ],
      ),
    );
  }
}

/// Fade + short rise for one panel of the staged entrance.
class _Reveal extends StatelessWidget {
  const _Reveal({
    required this.animation,
    required this.start,
    required this.child,
  });

  final Animation<double> animation;
  final double start;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final end = (start + Slide2Motion.revealSpan).clamp(0.0, 1.0);
    final curved = CurvedAnimation(
      parent: animation,
      curve: Interval(start, end, curve: Slide2Motion.enter),
    );
    return AnimatedBuilder(
      animation: curved,
      builder: (context, inner) {
        final value = curved.value;
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, (1 - value) * Slide2Motion.revealOffset),
            child: inner,
          ),
        );
      },
      child: child,
    );
  }
}
