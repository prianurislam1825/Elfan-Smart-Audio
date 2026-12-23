import 'dart:async';

import 'package:flutter/material.dart';

import '../../../core/format/indonesian_date.dart';
import '../../../design/elfan_colors.dart';
import '../../../design/elfan_typography.dart';
import '../../components/brand_logo.dart';
import '../../components/digital_clock.dart';
import '../../components/hijri_date_label.dart';
import '../../components/slide_backdrop.dart';
import '../../components/slide_indicator.dart';
import 'welcome_copy.dart';
import 'welcome_layout.dart';

/// Slide 1 — Salam.
///
/// One composition used by both hosts: the TV canvas (`SlideStage` +
/// [WelcomeLayout.tv]) and the adaptive host ([WelcomeLayout.adaptive]).
///
/// Structure:
/// ```
/// SlideBackdrop
/// └─ Padding(overscan-safe insets)
///    └─ Column
///       ├─ header  (brand eyebrow, live Gregorian date)
///       ├─ content (K-1: greeting panel  |  identity + clock card)
///       └─ footer  (TV location placeholder, slide indicator)
/// ```
///
/// Copy is exactly the approved text (DESIGN_SPECIFICATION §12.9.4, revision
/// 2026-12-03): basmalah and the complete Arabic greeting only — no Latin
/// greeting, no Indonesian welcome sentence, no "Welcome / Salam" title.
class WelcomeSlide extends StatelessWidget {
  const WelcomeSlide({
    super.key,
    required this.layout,
    this.nowProvider,
    this.slideIndex = 0,
    this.slideCount = 6,
  });

  final WelcomeLayout layout;

  /// Injectable time source for tests and previews.
  final NowProvider? nowProvider;

  /// Zero-based index shown by the footer indicator (Slide 1 = 0 of 6).
  final int slideIndex;
  final int slideCount;

  @override
  Widget build(BuildContext context) {
    return SlideBackdrop(
      child: Padding(
        padding: layout.outerPadding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              height: layout.headerHeight,
              child: _SlideHeader(layout: layout, nowProvider: nowProvider),
            ),
            SizedBox(height: layout.regionGap),
            Expanded(child: _buildContent()),
            SizedBox(height: layout.regionGap),
            SizedBox(
              height: layout.footerHeight,
              child: _SlideFooter(
                layout: layout,
                slideIndex: slideIndex,
                slideCount: slideCount,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContent() {
    if (!layout.twoPanel) {
      return SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _GreetingPanel(layout: layout),
            SizedBox(height: layout.panelGap * 1.4),
            _IdentityPanel(
              layout: layout,
              nowProvider: nowProvider,
              fillHeight: false,
            ),
          ],
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        // K-1 keeps the approved 998 : 706 ratio on the 1728-unit safe width.
        final panelsWidth = constraints.maxWidth - layout.panelGap;
        return Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              width: panelsWidth * layout.leftPanelFraction,
              child: _GreetingPanel(layout: layout),
            ),
            SizedBox(width: layout.panelGap),
            Expanded(
              child: _IdentityPanel(
                layout: layout,
                nowProvider: nowProvider,
                fillHeight: true,
              ),
            ),
          ],
        );
      },
    );
  }
}

/// Global header: brand eyebrow on the left, live date on the right.
/// No slide title and no digital clock here (D-11); the clock belongs to the
/// identity card.
class _SlideHeader extends StatelessWidget {
  const _SlideHeader({required this.layout, this.nowProvider});

  final WelcomeLayout layout;
  final NowProvider? nowProvider;

  @override
  Widget build(BuildContext context) {
    final type = layout.type;
    return Row(
      children: [
        Container(
          width: (type.caption * 0.15).clamp(2.0, 5.0),
          height: type.heading3 * 1.1,
          decoration: const BoxDecoration(
            color: WelcomeColors.primary,
            borderRadius: BorderRadius.all(Radius.circular(999)),
          ),
        ),
        SizedBox(width: type.body * 0.45),
        Expanded(
          flex: 3,
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text(
              WelcomeCopy.appName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: type.style(
                TextRole.caption,
                color: WelcomeColors.primary,
                weight: FontWeight.w600,
                letterSpacing: type.caption * 0.16,
              ),
            ),
          ),
        ),
        SizedBox(width: type.body * 0.5),
        Expanded(
          flex: 2,
          child: Align(
            alignment: Alignment.centerRight,
            child: _DateLabel(layout: layout, nowProvider: nowProvider),
          ),
        ),
      ],
    );
  }
}

/// Gregorian date that refreshes across midnight without rebuilding the slide.
class _DateLabel extends StatefulWidget {
  const _DateLabel({required this.layout, this.nowProvider});

  final WelcomeLayout layout;
  final NowProvider? nowProvider;

  @override
  State<_DateLabel> createState() => _DateLabelState();
}

class _DateLabelState extends State<_DateLabel> {
  late DateTime _now;
  Timer? _timer;

  DateTime _read() => (widget.nowProvider ?? DateTime.now)();

  @override
  void initState() {
    super.initState();
    _now = _read();
    _timer = Timer.periodic(const Duration(minutes: 1), (_) {
      if (!mounted) return;
      setState(() => _now = _read());
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Text(
      widget.layout.showWeekday ? formatLongDateId(_now) : formatDateId(_now),
      textAlign: TextAlign.right,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: widget.layout.type.style(
        TextRole.body,
        color: WelcomeColors.textMuted,
      ),
    );
  }
}

/// Left panel: basmalah and the complete Arabic greeting.
///
/// The greeting is the single visual anchor of the slide. It is laid out as two
/// balanced display lines (same words, same order) and scaled down to the panel
/// with [FittedBox] so it is never ellipsized and never clipped, on TV and on
/// any smaller window.
class _GreetingPanel extends StatelessWidget {
  const _GreetingPanel({required this.layout});

  final WelcomeLayout layout;

  @override
  Widget build(BuildContext context) {
    final type = layout.type;
    final unit = type.body;
    final centered = layout.twoPanel;

    return Column(
      mainAxisAlignment: centered
          ? MainAxisAlignment.center
          : MainAxisAlignment.start,
      crossAxisAlignment: centered
          ? CrossAxisAlignment.center
          : CrossAxisAlignment.start,
      children: [
        Text(
          WelcomeCopy.basmalah,
          textDirection: TextDirection.rtl,
          textAlign: centered ? TextAlign.center : TextAlign.start,
          maxLines: 2,
          style: type.style(
            TextRole.bodyLarge,
            color: WelcomeColors.primary,
            height: 1.9,
            letterSpacing: 1.2,
          ),
        ),
        SizedBox(height: unit * 1.1),
        Semantics(
          label: WelcomeCopy.arabicGreeting,
          excludeSemantics: true,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.center,
            child: Text(
              WelcomeCopy.arabicGreetingDisplay,
              textDirection: TextDirection.rtl,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: layout.arabicGreetingSize,
                // Room for the harakat: they hang below the first baseline and
                // must not touch the second line.
                height: 1.72,
                color: WelcomeColors.text,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Right panel: brand lockup, system identity, big clock, Hijri date.
class _IdentityPanel extends StatelessWidget {
  const _IdentityPanel({
    required this.layout,
    required this.fillHeight,
    this.nowProvider,
  });

  final WelcomeLayout layout;
  final bool fillHeight;
  final NowProvider? nowProvider;

  @override
  Widget build(BuildContext context) {
    final type = layout.type;
    final fallbackStyle = type.style(
      TextRole.caption,
      color: WelcomeColors.textMuted,
    );
    // Seconds belong to the clock: same accent, one third of the hour/minute
    // size, so `HH:mm` stays the primary element and the digits still read
    // from 3–5 m.
    final secondsStyle = TextStyle(
      fontSize: layout.clockSize * 0.38,
      height: 1.02,
      color: WelcomeColors.primary,
      fontWeight: FontWeight.w500,
      letterSpacing: layout.clockSize * 0.01,
    );

    return DecoratedBox(
      decoration: BoxDecoration(
        color: WelcomeColors.surface,
        borderRadius: BorderRadius.all(Radius.circular(layout.cardRadius)),
        border: Border.all(color: WelcomeColors.border),
      ),
      child: Padding(
        padding: EdgeInsets.all(layout.cardPadding),
        child: Column(
          mainAxisSize: fillHeight ? MainAxisSize.max : MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            _BrandLockup(layout: layout, fallbackStyle: fallbackStyle),
            SizedBox(height: type.body * 0.85),
            const SizedBox(
              height: 1,
              width: double.infinity,
              child: ColoredBox(color: WelcomeColors.border),
            ),
            SizedBox(height: type.body * 0.8),
            Text(
              WelcomeCopy.systemName.toUpperCase(),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: type.style(
                TextRole.heading3,
                color: WelcomeColors.text,
                weight: FontWeight.w600,
                letterSpacing: (type.heading3 * 0.05).clamp(0.4, 3.0),
              ),
            ),
            if (fillHeight)
              const Spacer()
            else
              SizedBox(height: type.body * 1.1),
            // The identity block stays at the top of the card; the clock and
            // Hijri date keep the remaining space split evenly, so the void
            // between the identity and the clock is no longer the biggest gap
            // in the card.
            DigitalClock(
              timeStyle: TextStyle(
                fontSize: layout.clockSize,
                height: 1.02,
                color: WelcomeColors.text,
                fontWeight: FontWeight.w400,
                letterSpacing: -layout.clockSize * 0.02,
              ),
              secondsStyle: secondsStyle,
              now: nowProvider,
            ),
            SizedBox(height: type.caption * 0.55),
            HijriDateLabel(
              caption: WelcomeCopy.hijriLabel,
              captionStyle: type.style(
                TextRole.caption,
                color: WelcomeColors.textMuted,
              ),
              dateStyle: type.style(
                TextRole.heading3,
                color: WelcomeColors.text,
                weight: FontWeight.w600,
              ),
              gap: type.caption * 0.35,
              nowProvider: nowProvider,
            ),
            if (fillHeight) const Spacer(),
          ],
        ),
      ),
    );
  }
}

/// The two official logos, rendered as supplied, with a divider between them.
class _BrandLockup extends StatelessWidget {
  const _BrandLockup({required this.layout, required this.fallbackStyle});

  final WelcomeLayout layout;
  final TextStyle fallbackStyle;

  @override
  Widget build(BuildContext context) {
    final logoBox = layout.logoBox;
    final gap = logoBox * 0.35;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        BrandLogo(
          assetPath: WelcomeCopy.alwusthoLogoAsset,
          semanticLabel: WelcomeCopy.alwusthoLogoLabel,
          fallbackText: WelcomeCopy.alwusthoWordmark,
          size: logoBox,
          fallbackStyle: fallbackStyle,
        ),
        SizedBox(width: gap),
        SizedBox(
          width: 1,
          height: logoBox * 0.62,
          child: const ColoredBox(color: WelcomeColors.border),
        ),
        SizedBox(width: gap),
        BrandLogo(
          assetPath: WelcomeCopy.elfanLogoAsset,
          semanticLabel: WelcomeCopy.elfanLogoLabel,
          fallbackText: WelcomeCopy.elfanWordmark,
          size: logoBox,
          fallbackStyle: fallbackStyle,
        ),
      ],
    );
  }
}

/// Footer: TV location placeholder on the left, slide position on the right.
class _SlideFooter extends StatelessWidget {
  const _SlideFooter({
    required this.layout,
    required this.slideIndex,
    required this.slideCount,
  });

  final WelcomeLayout layout;
  final int slideIndex;
  final int slideCount;

  @override
  Widget build(BuildContext context) {
    final type = layout.type;
    return Row(
      children: [
        Container(
          width: (type.caption * 0.35).clamp(6.0, 12.0),
          height: (type.caption * 0.35).clamp(6.0, 12.0),
          decoration: const BoxDecoration(
            color: WelcomeColors.primary,
            shape: BoxShape.circle,
          ),
        ),
        SizedBox(width: type.body * 0.4),
        Expanded(
          child: Text(
            WelcomeCopy.locationPlaceholder,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: type.style(TextRole.body, color: WelcomeColors.textMuted),
          ),
        ),
        SizedBox(width: type.body * 0.5),
        SlideIndicator(
          current: slideIndex,
          total: slideCount,
          labelStyle: type.style(
            TextRole.caption,
            color: WelcomeColors.accent,
            weight: FontWeight.w600,
          ),
          barWidth: layout.indicatorBarWidth,
          barHeight: layout.indicatorBarHeight,
          barGap: layout.indicatorBarGap,
        ),
      ],
    );
  }
}
