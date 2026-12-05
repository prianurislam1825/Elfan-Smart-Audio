import 'package:flutter/material.dart';

import '../../design/elfan_colors.dart';

/// Static dark-first backdrop for a slide.
///
/// Two soft radial glows on top of a linear gradient. All layers are static
/// `DecoratedBox`es: no blur filters, no per-frame painting, so it stays cheap
/// on TV GPUs (DESIGN_SPECIFICATION §7.3, §12.7).
class SlideBackdrop extends StatelessWidget {
  const SlideBackdrop({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [ElfanColors.backgroundRaised, ElfanColors.background],
        ),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          const IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment(-0.85, -1.05),
                  radius: 1.35,
                  colors: [Color(0x262DD4BF), Color(0x002DD4BF)],
                ),
              ),
            ),
          ),
          const IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment(1.1, 1.15),
                  radius: 1.15,
                  colors: [Color(0x1AF59E0B), Color(0x00F59E0B)],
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
