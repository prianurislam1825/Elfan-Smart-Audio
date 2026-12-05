import 'package:flutter/material.dart';

/// Displays an official brand logo inside a square slot.
///
/// The artwork is never redrawn, recolored, cropped, or stretched: the original
/// file is rendered with [BoxFit.contain] so its aspect ratio is preserved
/// (DESIGN_SPECIFICATION §12.9.4.1). If the asset is missing, a text wordmark is
/// used instead of a placeholder image — never a generated logo.
class BrandLogo extends StatelessWidget {
  const BrandLogo({
    super.key,
    required this.assetPath,
    required this.semanticLabel,
    required this.fallbackText,
    required this.size,
    required this.fallbackStyle,
  });

  final String assetPath;
  final String semanticLabel;
  final String fallbackText;

  /// Side length of the square slot, in the current unit system (canvas units
  /// on TV, logical pixels elsewhere).
  final double size;

  final TextStyle fallbackStyle;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: semanticLabel,
      image: true,
      child: SizedBox(
        width: size,
        height: size,
        child: Image.asset(
          assetPath,
          fit: BoxFit.contain,
          alignment: Alignment.center,
          excludeFromSemantics: true,
          filterQuality: FilterQuality.high,
          cacheWidth: (size * 3).clamp(72, 1024).round(),
          errorBuilder: (context, error, stackTrace) => Center(
            child: Text(
              fallbackText,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: fallbackStyle,
            ),
          ),
        ),
      ),
    );
  }
}
