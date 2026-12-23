import 'package:flutter/material.dart';

import '../../../../design/elfan_typography.dart';
import '../dashboard_copy.dart';
import '../dashboard_layout.dart';
import '../dashboard_models.dart';
import '../../../../design/elfan_colors.dart';

/// Shared building blocks for the six Slide 2 panels.
///
/// Every panel has the same radius, hairline, flat navy surface, padding,
/// 44-unit identity line, and cyan icon tile. Only the content inside differs,
/// which is what makes the dashboard read as one product surface instead of six
/// loose widgets.
class Slide2Panel extends StatelessWidget {
  const Slide2Panel({super.key, required this.child, this.padding});

  final Widget child;

  /// Defaults to 24 on every side.
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: ElfanColors.surface,
        borderRadius: BorderRadius.all(
          Radius.circular(DashboardLayout.panelRadius),
        ),
        border: Border.fromBorderSide(BorderSide(color: ElfanColors.border)),
      ),
      child: Padding(
        padding: padding ?? const EdgeInsets.all(DashboardLayout.panelPadding),
        child: child,
      ),
    );
  }
}

/// Icon tile + section name + optional trailing chip, 44 units high.
class Slide2SectionHeader extends StatelessWidget {
  const Slide2SectionHeader({
    super.key,
    required this.icon,
    required this.title,
    this.trailing,
  });

  final IconData icon;
  final String title;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final type = ElfanTypeScale.tv;
    return SizedBox(
      height: DashboardLayout.sectionHeaderHeight,
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: const BoxDecoration(
              color: ElfanColors.primaryWash,
              borderRadius: BorderRadius.all(Radius.circular(12)),
              border: Border.fromBorderSide(
                BorderSide(color: ElfanColors.primaryBorder),
              ),
            ),
            child: Icon(icon, size: 22, color: ElfanColors.primary),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              title.toUpperCase(),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: type
                  .style(
                    TextRole.caption,
                    color: ElfanColors.textMuted,
                    weight: FontWeight.w600,
                    height: 1.1,
                    letterSpacing: 1.7,
                  )
                  .copyWith(fontSize: 19),
            ),
          ),
          if (trailing != null) ...[const SizedBox(width: 8), trailing!],
        ],
      ),
    );
  }
}

/// Tone of a small status chip.
///
/// [accent] carries neutral brand emphasis (cyan), [active] is the only
/// emerald tone and is reserved for a genuinely running/playing state.
enum Slide2ChipTone { accent, active, neutral, danger }

/// Compact status chip: optional dot, uppercase label, 26 units high.
class Slide2Chip extends StatelessWidget {
  const Slide2Chip(
    this.label, {
    super.key,
    this.tone = Slide2ChipTone.neutral,
    this.dot = false,
    this.icon,
  });

  final String label;
  final Slide2ChipTone tone;
  final bool dot;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final type = ElfanTypeScale.tv;
    final color = switch (tone) {
      Slide2ChipTone.accent => ElfanColors.primary,
      Slide2ChipTone.active => ElfanColors.success,
      Slide2ChipTone.danger => ElfanColors.danger,
      Slide2ChipTone.neutral => ElfanColors.textMuted,
    };
    final background = switch (tone) {
      Slide2ChipTone.accent => ElfanColors.primaryWash,
      Slide2ChipTone.active => ElfanColors.successWash,
      Slide2ChipTone.danger => ElfanColors.dangerWash,
      Slide2ChipTone.neutral => ElfanColors.surfaceMuted,
    };
    final borderColor = switch (tone) {
      Slide2ChipTone.accent => ElfanColors.primaryBorder,
      Slide2ChipTone.active => ElfanColors.successBorder,
      Slide2ChipTone.danger => ElfanColors.danger.withValues(alpha: 0.3),
      Slide2ChipTone.neutral => ElfanColors.border,
    };
    return Semantics(
      label: label,
      excludeSemantics: true,
      child: Container(
        height: 26,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        decoration: BoxDecoration(
          color: background,
          borderRadius: const BorderRadius.all(Radius.circular(999)),
          border: Border.all(color: borderColor),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (dot) ...[
              Container(
                width: 6,
                height: 6,
                decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              ),
              const SizedBox(width: 6),
            ],
            if (icon != null) ...[
              Icon(icon, size: 14, color: color),
              const SizedBox(width: 5),
            ],
            Text(
              label.toUpperCase(),
              maxLines: 1,
              style: type
                  .style(
                    TextRole.caption,
                    color: color,
                    weight: FontWeight.w600,
                    height: 1.1,
                    letterSpacing: 0.9,
                  )
                  .copyWith(fontSize: 15),
            ),
          ],
        ),
      ),
    );
  }
}

/// Renders a panel body for its [CardDataState].
///
/// Empty/error content is centred inside the same body box with its own icon,
/// so a missing source leaves a purposeful area instead of a blank panel. The
/// frame, the other five panels and the chrome never move.
class Slide2CardBody extends StatelessWidget {
  const Slide2CardBody({
    super.key,
    required this.state,
    required this.emptyMessage,
    required this.emptyIcon,
    required this.ready,
  });

  final CardDataState state;

  /// Empty-state sentence from DESIGN_SPECIFICATION §12.9.5.
  final String emptyMessage;
  final IconData emptyIcon;

  final Widget Function() ready;

  @override
  Widget build(BuildContext context) {
    return switch (state) {
      CardDataState.ready => ready(),
      CardDataState.loading => const _LoadingBody(),
      CardDataState.empty => _StateBody(
        icon: emptyIcon,
        message: emptyMessage,
        hint: DashboardCopy.emptyHint,
      ),
      CardDataState.error => _StateBody(
        icon: Icons.cloud_off_outlined,
        message: DashboardCopy.errorLabel,
        hint: DashboardCopy.errorHint,
        isError: true,
      ),
    };
  }
}

/// Static skeleton (no shimmer) so the TV GPU stays idle.
class _LoadingBody extends StatelessWidget {
  const _LoadingBody();

  @override
  Widget build(BuildContext context) {
    final type = ElfanTypeScale.tv;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _SkeletonBar(height: 30, widthFactor: 0.72),
        const SizedBox(height: 12),
        const _SkeletonBar(height: 16, widthFactor: 0.52),
        const SizedBox(height: 10),
        const _SkeletonBar(height: 16, widthFactor: 0.38),
        const Spacer(),
        Text(
          DashboardCopy.loadingLabel,
          maxLines: 1,
          style: type
              .style(TextRole.caption, color: ElfanColors.textFaint)
              .copyWith(fontSize: 16),
        ),
      ],
    );
  }
}

class _SkeletonBar extends StatelessWidget {
  const _SkeletonBar({required this.height, required this.widthFactor});

  final double height;
  final double widthFactor;

  @override
  Widget build(BuildContext context) {
    return FractionallySizedBox(
      alignment: Alignment.centerLeft,
      widthFactor: widthFactor,
      child: Container(
        height: height,
        decoration: const BoxDecoration(
          color: ElfanColors.surfaceMuted,
          borderRadius: BorderRadius.all(Radius.circular(8)),
          border: Border.fromBorderSide(BorderSide(color: ElfanColors.border)),
        ),
      ),
    );
  }
}

class _StateBody extends StatelessWidget {
  const _StateBody({
    required this.icon,
    required this.message,
    required this.hint,
    this.isError = false,
  });

  final IconData icon;
  final String message;
  final String hint;
  final bool isError;

  @override
  Widget build(BuildContext context) {
    final type = ElfanTypeScale.tv;
    final accent = isError ? ElfanColors.danger : ElfanColors.primary;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 62,
            height: 62,
            decoration: BoxDecoration(
              color: isError ? ElfanColors.dangerWash : ElfanColors.primaryWash,
              shape: BoxShape.circle,
              border: Border.all(color: accent.withValues(alpha: 0.28)),
            ),
            child: Icon(icon, size: 28, color: accent),
          ),
          const SizedBox(height: 12),
          Text(
            message,
            maxLines: 3,
            textAlign: TextAlign.center,
            overflow: TextOverflow.ellipsis,
            style: type
                .style(TextRole.body, color: ElfanColors.textMuted, height: 1.2)
                .copyWith(fontSize: 22),
          ),
          const SizedBox(height: 6),
          Text(
            hint,
            maxLines: 2,
            textAlign: TextAlign.center,
            overflow: TextOverflow.ellipsis,
            style: type
                .style(
                  TextRole.caption,
                  color: ElfanColors.textFaint,
                  height: 1.2,
                )
                .copyWith(fontSize: 16),
          ),
        ],
      ),
    );
  }
}
