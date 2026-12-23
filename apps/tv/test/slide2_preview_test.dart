import 'package:elfan_tv/app.dart';
import 'package:elfan_tv/core/layout/slide_stage.dart';
import 'package:elfan_tv/design/elfan_theme.dart';
import 'package:elfan_tv/screens/slide1_screen.dart';
import 'package:elfan_tv/screens/slide2_preview_screen.dart';
import 'package:elfan_tv/ui/slides/dashboard/dashboard_copy.dart';
import 'package:elfan_tv/ui/slides/dashboard/dashboard_layout.dart';
import 'package:elfan_tv/ui/slides/dashboard/dashboard_models.dart';
import 'package:elfan_tv/ui/slides/dashboard/dashboard_preview_data.dart';
import 'package:elfan_tv/ui/slides/dashboard/dashboard_slide.dart';
import 'package:elfan_tv/ui/slides/dashboard/widgets/activity_card.dart';
import 'package:elfan_tv/ui/slides/dashboard/widgets/agenda_card.dart';
import 'package:elfan_tv/ui/slides/dashboard/widgets/audio_card.dart';
import 'package:elfan_tv/ui/slides/dashboard/widgets/prayer_card.dart';
import 'package:elfan_tv/ui/slides/dashboard/widgets/quote_card.dart';
import 'package:elfan_tv/ui/slides/dashboard/widgets/slide2_clock.dart';
import 'package:elfan_tv/ui/slides/dashboard/widgets/spotlight_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

final DateTime _fixedNow = DateTime(2026, 12, 5, 13, 5, 9);

/// Disposes the tree so the clock and date timers are cancelled.
Future<void> _dispose(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump();
}

Future<void> _pumpPreview(
  WidgetTester tester, {
  Size size = const Size(1920, 1080),
  CardDataState initialState = CardDataState.ready,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  await tester.pumpWidget(
    MaterialApp(
      theme: ElfanTheme.dark(),
      home: Slide2PreviewScreen(
        initialState: initialState,
        nowProvider: () => _fixedNow,
      ),
    ),
  );
  await tester.pump(const Duration(milliseconds: 50));
}

void main() {
  group('K-4 dashboard geometry', () {
    test('both rows fill the 1728-unit safe width exactly', () {
      expect(DashboardLayout.rowOneWidth, 1728);
      expect(DashboardLayout.rowTwoWidth, 1728);
      expect(DashboardLayout.fillsSafeWidth, isTrue);
      expect(DashboardLayout.activityWidth, 706);
      expect(DashboardLayout.prayerWidth, 414);
      expect(DashboardLayout.audioWidth, 560);
      expect(DashboardLayout.cardWidth, 560);
    });

    test('two 342 rows plus the 24 gap equal the 708 content area', () {
      expect(DashboardLayout.rowHeight, 342);
      expect(DashboardLayout.rowGap, 24);
      expect(DashboardLayout.columnGap, 24);
      expect(DashboardLayout.fillsContentHeight, isTrue);
    });

    test('panel body leaves room for one identity line and a gap', () {
      expect(DashboardLayout.panelPadding, 24);
      expect(DashboardLayout.sectionHeaderHeight, 44);
      expect(DashboardLayout.sectionHeaderGap, 12);
      expect(DashboardLayout.bodyHeight, 238);
    });
  });

  testWidgets('renders the six areas on the 1920x1080 canvas', (tester) async {
    await _pumpPreview(tester);

    expect(find.byType(SlideStage), findsOneWidget);
    expect(tester.getSize(find.byType(SlideStage)), const Size(1920, 1080));

    // K-4 two-row dashboard frames on the shared canvas.
    expect(tester.getSize(find.byType(ActivityCard)), const Size(706, 342));
    expect(tester.getSize(find.byType(PrayerCard)), const Size(414, 342));
    expect(tester.getSize(find.byType(AudioCard)), const Size(560, 342));
    expect(tester.getSize(find.byType(SpotlightCard)), const Size(560, 342));
    expect(tester.getSize(find.byType(QuoteCard)), const Size(560, 342));
    expect(tester.getSize(find.byType(AgendaCard)), const Size(560, 342));

    // The card clock is the hero; the header repeats the time compactly.
    expect(find.byType(Slide2Clock), findsOneWidget);
    expect(find.text('13:05'), findsNWidgets(2));

    // New v3 information is present and tied to the preview data.
    expect(find.text('Ust. Ahmad Fauzi'), findsOneWidget);
    expect(find.text('Kelas 8A'), findsOneWidget);
    expect(find.text('Berikutnya · dalam 2 j 05 m'), findsOneWidget);
    expect(find.text('96%'), findsOneWidget);
    expect(find.text('Berlangsung'), findsOneWidget);
    expect(find.text('Selesai'), findsOneWidget);
    expect(find.text('Berikutnya'), findsOneWidget);

    // Six section kickers, nothing more.
    for (final title in const [
      DashboardCopy.cardActivity,
      DashboardCopy.cardPrayer,
      DashboardCopy.cardAudio,
      DashboardCopy.cardSpotlight,
      DashboardCopy.cardQuote,
      DashboardCopy.cardAgenda,
    ]) {
      expect(find.text(title.toUpperCase()), findsOneWidget, reason: title);
    }

    // Preview data is visible and marked as sample data.
    expect(
      find.text(DashboardPreviewData.dashboard.audio.headline),
      findsOneWidget,
    );
    expect(
      find.text(DashboardPreviewData.dashboard.spotlight.name),
      findsOneWidget,
    );
    expect(find.text(DashboardCopy.previewBadge), findsOneWidget);

    // Slide 2 is position 2 of 6.
    expect(find.text('2 / 6'), findsOneWidget);

    // No overflow, no exception anywhere in the frame.
    expect(tester.takeException(), isNull);

    await _dispose(tester);
  });

  testWidgets('scales uniformly at HD and 4K without overflow', (tester) async {
    for (final size in const [
      Size(1280, 720),
      Size(1920, 1080),
      Size(3840, 2160),
    ]) {
      await _pumpPreview(tester, size: size);
      final scale = size.width / 1920;

      expect(tester.getSize(find.byType(SlideStage)), size);
      // The panel widgets keep their canvas units; the stage transform is what
      // scales them. Measure global rects to verify the uniform 16:9 scale.
      final activity = tester.getRect(find.byType(ActivityCard));
      final agenda = tester.getRect(find.byType(AgendaCard));
      expect(activity.width, closeTo(706 * scale, 0.5));
      expect(activity.height, closeTo(342 * scale, 0.5));
      expect(agenda.width, closeTo(560 * scale, 0.5));
      expect(agenda.height, closeTo(342 * scale, 0.5));
      expect(find.text(DashboardCopy.previewBadge), findsOneWidget);
      expect(tester.takeException(), isNull);

      await _dispose(tester);
    }
  });

  testWidgets('shows the loading state for every card', (tester) async {
    await _pumpPreview(tester, initialState: CardDataState.loading);

    expect(find.text(DashboardCopy.loadingLabel), findsNWidgets(6));
    expect(tester.takeException(), isNull);

    await _dispose(tester);
  });

  testWidgets('shows the approved empty state per card', (tester) async {
    await _pumpPreview(tester, initialState: CardDataState.empty);

    for (final message in const [
      DashboardCopy.emptyActivity,
      DashboardCopy.emptyPrayer,
      DashboardCopy.emptyAudio,
      DashboardCopy.emptySpotlight,
      DashboardCopy.emptyQuote,
      DashboardCopy.emptyAgenda,
    ]) {
      expect(find.text(message), findsOneWidget, reason: message);
    }
    // A panel without data must not claim that it is running or playing.
    expect(find.text(DashboardCopy.activityLive.toUpperCase()), findsNothing);
    expect(
      find.text(DashboardCopy.audioNowPlaying.toUpperCase()),
      findsNothing,
    );
    expect(tester.takeException(), isNull);

    await _dispose(tester);
  });

  testWidgets('shows the error state without moving the frame', (tester) async {
    await _pumpPreview(tester, initialState: CardDataState.error);

    expect(find.text(DashboardCopy.errorLabel), findsNWidgets(6));
    // The chrome and the panel frames are unchanged by the state.
    expect(tester.getSize(find.byType(ActivityCard)), const Size(706, 342));
    expect(find.text('2 / 6'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await _dispose(tester);
  });

  testWidgets('one empty card leaves the other five ready', (tester) async {
    tester.view.physicalSize = const Size(1920, 1080);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        theme: ElfanTheme.dark(),
        home: SlideStage(
          child: DashboardSlide(
            data: DashboardPreviewData.dashboard,
            states: const DashboardCardStates(quote: CardDataState.empty),
            nowProvider: () => _fixedNow,
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.text(DashboardCopy.emptyQuote), findsOneWidget);
    expect(find.text(DashboardCopy.emptyPrayer), findsNothing);
    expect(
      find.text(DashboardPreviewData.dashboard.spotlight.name),
      findsOneWidget,
    );
    expect(find.byType(Slide2Clock), findsOneWidget);
    expect(tester.takeException(), isNull);

    await _dispose(tester);
  });

  testWidgets('entrance settles without resizing any section', (tester) async {
    await _pumpPreview(tester);
    final size = tester.getSize(find.byType(AudioCard));

    await tester.pump(const Duration(milliseconds: 1100));
    final settled = tester.getRect(find.byType(AudioCard));
    await tester.pump(const Duration(milliseconds: 600));

    // The reveal may rise into place; once settled it must not move again.
    expect(tester.getRect(find.byType(AudioCard)), settled);
    expect(tester.getSize(find.byType(AudioCard)), size);
    expect(find.text(DashboardCopy.previewBadge), findsOneWidget);
    expect(tester.takeException(), isNull);

    await _dispose(tester);
  });

  testWidgets('reduced motion renders the dashboard immediately', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1920, 1080);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        theme: ElfanTheme.dark(),
        home: MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: SlideStage(
            child: DashboardSlide(
              data: DashboardPreviewData.dashboard,
              nowProvider: () => _fixedNow,
            ),
          ),
        ),
      ),
    );
    // No pump duration: the entrance must already be at its final state.
    expect(
      find.text(DashboardPreviewData.dashboard.spotlight.name),
      findsOneWidget,
    );
    expect(find.byType(Slide2Clock), findsOneWidget);
    expect(tester.takeException(), isNull);

    await _dispose(tester);
  });

  testWidgets('default app still opens Slide 1', (tester) async {
    await tester.pumpWidget(const ElfanTvApp());
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.byType(Slide1Screen), findsOneWidget);
    expect(find.byType(DashboardSlide), findsNothing);

    await _dispose(tester);
  });
}
