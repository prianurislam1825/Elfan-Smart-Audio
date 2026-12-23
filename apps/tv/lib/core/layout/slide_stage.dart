import 'package:flutter/widgets.dart';

import '../../design/elfan_colors.dart';
import 'slide_canvas.dart';

/// Hosts one TV slide on a fixed 1920×1080 canvas.
///
/// The canvas is scaled **once** with `BoxFit.contain`; leftover space becomes
/// letterbox/pillarbox filled with the background token. There is no second
/// scaling inside the slide, so every slide shares identical type sizes and
/// region positions at 720p, 1080p and 4K (DESIGN_SPECIFICATION §12.2, §12.6).
class SlideStage extends StatelessWidget {
  const SlideStage({super.key, required this.child, this.letterboxColor});

  final Widget child;

  /// Fills the space left by letterbox/pillarbox. Defaults to the unified brand
  /// background; Slide 1 passes its frozen approved background so its render is
  /// byte-for-byte unchanged during the design-system migration.
  final Color? letterboxColor;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: letterboxColor ?? ElfanColors.background,
      child: Center(
        child: AspectRatio(
          aspectRatio: SlideCanvas.aspectRatio,
          child: MediaQuery.withNoTextScaling(
            child: FittedBox(
              fit: BoxFit.contain,
              child: SizedBox.fromSize(
                size: SlideCanvas.designSize,
                child: child,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
