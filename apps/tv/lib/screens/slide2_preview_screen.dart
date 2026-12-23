import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/layout/slide_stage.dart';
import '../design/elfan_colors.dart';
import '../ui/components/digital_clock.dart' show NowProvider;
import '../ui/slides/dashboard/dashboard_models.dart';
import '../ui/slides/dashboard/dashboard_preview_data.dart';
import '../ui/slides/dashboard/dashboard_slide.dart';

/// Host for the Slide 2 visual stage.
///
/// Deliberately **not** wired into `app.dart`: the default app still opens
/// Slide 1, and Slide 2 is reachable only from `lib/main_slide2_preview.dart`.
/// There is no rotation host, no six-slide carousel, and no data source.
///
/// Keys (remote or keyboard) switch the card state so loading, empty and error
/// can be inspected without touching code:
///
/// * `1` ready · `2` loading · `3` empty · `4` error
/// * `←` / `→` cycle through the four states
///
/// The frame is the shared [SlideStage] canvas (1920×1080, `BoxFit.contain`),
/// so nothing here locks the app to 16:9 beyond the TV slide stage itself.
class Slide2PreviewScreen extends StatefulWidget {
  const Slide2PreviewScreen({
    super.key,
    this.initialState = CardDataState.ready,
    this.nowProvider,
  });

  final CardDataState initialState;

  /// Injectable clock for deterministic previews and tests.
  final NowProvider? nowProvider;

  @override
  State<Slide2PreviewScreen> createState() => _Slide2PreviewScreenState();
}

class _Slide2PreviewScreenState extends State<Slide2PreviewScreen> {
  static const List<CardDataState> _cycle = [
    CardDataState.ready,
    CardDataState.loading,
    CardDataState.empty,
    CardDataState.error,
  ];

  late CardDataState _state = widget.initialState;

  void _select(CardDataState state) {
    if (_state == state) return;
    setState(() => _state = state);
  }

  void _step(int delta) {
    final index = _cycle.indexOf(_state);
    final next = (index + delta) % _cycle.length;
    _select(_cycle[next < 0 ? next + _cycle.length : next]);
  }

  @override
  Widget build(BuildContext context) {
    final bindings = <ShortcutActivator, VoidCallback>{
      const SingleActivator(LogicalKeyboardKey.digit1): () =>
          _select(CardDataState.ready),
      const SingleActivator(LogicalKeyboardKey.digit2): () =>
          _select(CardDataState.loading),
      const SingleActivator(LogicalKeyboardKey.digit3): () =>
          _select(CardDataState.empty),
      const SingleActivator(LogicalKeyboardKey.digit4): () =>
          _select(CardDataState.error),
      const SingleActivator(LogicalKeyboardKey.arrowRight): () => _step(1),
      const SingleActivator(LogicalKeyboardKey.arrowLeft): () => _step(-1),
    };

    return Scaffold(
      backgroundColor: ElfanColors.background,
      body: CallbackShortcuts(
        bindings: bindings,
        child: Focus(
          autofocus: true,
          child: SlideStage(
            child: DashboardSlide(
              data: DashboardPreviewData.dashboard,
              states: DashboardCardStates.all(_state),
              nowProvider: widget.nowProvider,
              isPreview: true,
              slideIndex: 1,
              slideCount: 6,
            ),
          ),
        ),
      ),
    );
  }
}
