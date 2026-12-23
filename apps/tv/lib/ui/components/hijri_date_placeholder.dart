import 'package:flutter/material.dart';

import '../../design/elfan_colors.dart';

/// Explicit placeholder for the Hijri date.
///
/// The Hijri calendar has no approved format, time zone, or conversion source
/// yet (DESIGN_SPECIFICATION §12.9.4, open item P-10). Fabricating a date is
/// forbidden, so this slot says so plainly instead of showing a guessed year.
class HijriDatePlaceholder extends StatelessWidget {
  const HijriDatePlaceholder({
    super.key,
    required this.label,
    required this.note,
    required this.labelStyle,
    required this.noteStyle,
    this.badgeSize = 8,
    this.badgeGap = 10,
    this.noteGap = 6,
  });

  final String label;
  final String note;
  final TextStyle labelStyle;
  final TextStyle noteStyle;
  final double badgeSize;
  final double badgeGap;
  final double noteGap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: '$label. $note',
      excludeSemantics: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          DecoratedBox(
            decoration: const BoxDecoration(
              color: WelcomeColors.surfaceVariant,
              borderRadius: BorderRadius.all(Radius.circular(999)),
              border: Border.fromBorderSide(
                BorderSide(color: WelcomeColors.border),
              ),
            ),
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: badgeGap * 1.6,
                vertical: badgeGap * 0.6,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: badgeSize,
                    height: badgeSize,
                    decoration: const BoxDecoration(
                      color: WelcomeColors.accent,
                      shape: BoxShape.circle,
                    ),
                  ),
                  SizedBox(width: badgeGap),
                  Flexible(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: labelStyle,
                    ),
                  ),
                ],
              ),
            ),
          ),
          SizedBox(height: noteGap),
          Text(note, style: noteStyle),
        ],
      ),
    );
  }
}
