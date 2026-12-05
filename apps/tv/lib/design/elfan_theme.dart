import 'package:flutter/material.dart';

import 'elfan_colors.dart';
import 'elfan_spacing.dart';
import 'elfan_typography.dart';

/// ELFAN TV theme. Dark-first by decision (DESIGN_SPECIFICATION §6.2); there is
/// no light variant for the TV presentation surface.
abstract final class ElfanTheme {
  static ThemeData dark() {
    const scheme = ColorScheme.dark(
      primary: ElfanColors.primary,
      onPrimary: ElfanColors.textOnAccent,
      secondary: ElfanColors.primaryDim,
      onSecondary: ElfanColors.text,
      tertiary: ElfanColors.accent,
      surface: ElfanColors.surface,
      onSurface: ElfanColors.text,
      surfaceContainerHighest: ElfanColors.surfaceVariant,
      outline: ElfanColors.border,
      error: ElfanColors.danger,
    );

    const scale = ElfanTypeScale.desktop;

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: scheme,
      scaffoldBackgroundColor: ElfanColors.background,
      canvasColor: ElfanColors.background,
      splashFactory: NoSplash.splashFactory,
      textTheme: TextTheme(
        displayLarge: scale.style(TextRole.display, weight: FontWeight.w600),
        headlineLarge: scale.style(TextRole.heading1, weight: FontWeight.w600),
        headlineMedium: scale.style(TextRole.heading2, weight: FontWeight.w600),
        titleLarge: scale.style(TextRole.heading3, weight: FontWeight.w600),
        bodyLarge: scale.style(TextRole.bodyLarge),
        bodyMedium: scale.style(TextRole.body),
        labelSmall: scale.style(TextRole.caption),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: ElfanColors.primary,
          foregroundColor: ElfanColors.textOnAccent,
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.all(ElfanRadius.md),
          ),
        ),
      ),
    );
  }
}
