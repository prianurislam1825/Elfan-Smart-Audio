import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../motion.dart';
import '../../../../design/elfan_colors.dart';

/// Minimal audio equalizer for the Smart Audio panel.
///
/// Eleven bars breathe slowly while audio is playing. The widget has a fixed
/// size, so its animation can never change the panel layout. When audio stops
/// the controller is stopped and every bar settles to a calm resting profile
/// over 440 ms — the visualiser does not keep moving when nothing is playing.
/// With reduced motion enabled it never starts.
class AudioEqualizer extends StatefulWidget {
  const AudioEqualizer({
    super.key,
    required this.active,
    this.barCount = 11,
    this.height = 52,
    this.barWidth = 5,
    this.gap = 5,
  });

  final bool active;
  final int barCount;
  final double height;
  final double barWidth;
  final double gap;

  @override
  State<AudioEqualizer> createState() => _AudioEqualizerState();
}

class _AudioEqualizerState extends State<AudioEqualizer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: Slide2Motion.equalizer,
  );

  bool _reduceMotion = false;

  /// Resting profile of a standby equalizer, as a fraction of the box height.
  static const List<double> _restFractions = [
    0.18,
    0.30,
    0.22,
    0.36,
    0.24,
    0.42,
    0.26,
    0.34,
    0.20,
    0.30,
    0.16,
  ];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduceMotion = Slide2Motion.reduced(context);
    _sync();
  }

  @override
  void didUpdateWidget(AudioEqualizer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.active != widget.active) _sync();
  }

  void _sync() {
    final shouldPlay = widget.active && !_reduceMotion;
    if (shouldPlay) {
      if (!_controller.isAnimating) _controller.repeat();
    } else {
      _controller.stop();
      _controller.value = 0;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  double _fraction(int index, double t) {
    final resting = _restFractions[index % _restFractions.length];
    if (!widget.active) return resting;
    final phase = index * 0.9;
    final wave = (math.sin((t * 2 * math.pi) + phase) + 1) / 2;
    final secondary = (math.sin((t * 4 * math.pi) + phase * 1.7) + 1) / 2;
    return 0.22 + 0.58 * (wave * 0.65 + secondary * 0.35);
  }

  @override
  Widget build(BuildContext context) {
    final settleDuration = widget.active || _reduceMotion
        ? Duration.zero
        : Slide2Motion.equalizerSettle;
    return Semantics(
      label: widget.active ? 'Audio sedang diputar' : 'Audio standby',
      excludeSemantics: true,
      child: SizedBox(
        height: widget.height,
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, _) {
            final t = _reduceMotion ? 0.0 : _controller.value;
            return Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisSize: MainAxisSize.min,
              children: [
                for (var index = 0; index < widget.barCount; index++) ...[
                  if (index > 0) SizedBox(width: widget.gap),
                  AnimatedContainer(
                    duration: settleDuration,
                    curve: Curves.easeOutCubic,
                    width: widget.barWidth,
                    height: widget.height * _fraction(index, t),
                    decoration: BoxDecoration(
                      color: widget.active
                          ? ElfanColors.success
                          : ElfanColors.borderStrong,
                      borderRadius: const BorderRadius.all(
                        Radius.circular(999),
                      ),
                    ),
                  ),
                ],
              ],
            );
          },
        ),
      ),
    );
  }
}
