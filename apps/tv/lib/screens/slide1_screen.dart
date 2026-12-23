import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/adaptive/adaptive.dart';
import '../core/layout/slide_stage.dart';
import '../design/elfan_colors.dart';
import '../ui/components/digital_clock.dart';
import '../ui/slides/welcome/welcome_layout.dart';
import '../ui/slides/welcome/welcome_slide.dart';

/// Host for Slide 1.
///
/// * [PresentationMode.tvSlides] hosts the slide on the fixed 1920×1080 stage
///   (Android TV; one uniform scale, no per-device composition).
/// * [PresentationMode.adaptive] resolves a [WindowClass] from the available
///   space and lays the same composition out fluidly — two panels on wide
///   windows, a stacked scrollable column on tablet/mobile.
///
/// D-pad/remote: when the rotation host passes [onNextRequested] /
/// [onPreviousRequested], the left/right arrow keys are wired to it, so the
/// remote works without any pointer. Slide 1 itself has no interactive control
/// (nothing to focus, nothing to scroll), which keeps the 10-foot UI calm.
class Slide1Screen extends StatelessWidget {
  const Slide1Screen({
    super.key,
    this.mode,
    this.nowProvider,
    this.onNextRequested,
    this.onPreviousRequested,
    this.slideIndex = 0,
    this.slideCount = 6,
  });

  /// Overrides the resolved presentation mode (tests, previews).
  final PresentationMode? mode;

  final NowProvider? nowProvider;
  final VoidCallback? onNextRequested;
  final VoidCallback? onPreviousRequested;
  final int slideIndex;
  final int slideCount;

  @override
  Widget build(BuildContext context) {
    final presentation = mode ?? PresentationMode.resolve();

    final bindings = <ShortcutActivator, VoidCallback>{
      if (onNextRequested != null)
        const SingleActivator(LogicalKeyboardKey.arrowRight):
            onNextRequested!,
      if (onPreviousRequested != null)
        const SingleActivator(LogicalKeyboardKey.arrowLeft):
            onPreviousRequested!,
    };

    final Widget content = presentation == PresentationMode.tvSlides
        ? SlideStage(
            letterboxColor: WelcomeColors.background,
            child: WelcomeSlide(
              layout: WelcomeLayout.tv,
              nowProvider: nowProvider,
              slideIndex: slideIndex,
              slideCount: slideCount,
            ),
          )
        : _AdaptiveSlide1(
            nowProvider: nowProvider,
            slideIndex: slideIndex,
            slideCount: slideCount,
          );

    return Scaffold(
      backgroundColor: WelcomeColors.background,
      body: CallbackShortcuts(
        bindings: bindings,
        child: Focus(autofocus: true, child: content),
      ),
    );
  }
}

class _AdaptiveSlide1 extends StatelessWidget {
  const _AdaptiveSlide1({
    required this.nowProvider,
    required this.slideIndex,
    required this.slideCount,
  });

  final NowProvider? nowProvider;
  final int slideIndex;
  final int slideCount;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final windowClass = WindowClass.resolve(
            constraints.maxWidth,
            height: constraints.maxHeight,
          );
          return WelcomeSlide(
            layout: WelcomeLayout.adaptive(windowClass),
            nowProvider: nowProvider,
            slideIndex: slideIndex,
            slideCount: slideCount,
          );
        },
      ),
    );
  }
}
