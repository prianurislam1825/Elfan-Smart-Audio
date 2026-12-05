import 'package:flutter/material.dart';

import '../../design/elfan_colors.dart';

/// Slide position indicator, e.g. six bars with the active one highlighted plus
/// `1 / 6`. It lives in the footer at the same position on every TV slide.
class SlideIndicator extends StatelessWidget {
  const SlideIndicator({
    super.key,
    required this.current,
    required this.total,
    required this.labelStyle,
    required this.barWidth,
    required this.barHeight,
    required this.barGap,
  });

  /// Zero-based index of the visible slide.
  final int current;
  final int total;
  final TextStyle labelStyle;
  final double barWidth;
  final double barHeight;
  final double barGap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Slide ${current + 1} dari $total',
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var index = 0; index < total; index++) ...[
            if (index > 0) SizedBox(width: barGap),
            Container(
              width: index == current ? barWidth : barWidth * 0.32,
              height: barHeight,
              decoration: BoxDecoration(
                color: index == current
                    ? ElfanColors.primary
                    : ElfanColors.border,
                borderRadius: BorderRadius.all(Radius.circular(barHeight)),
              ),
            ),
          ],
          SizedBox(width: barGap * 1.5),
          Text(
            '${current + 1} / $total',
            maxLines: 1,
            style: labelStyle,
          ),
        ],
      ),
    );
  }
}
