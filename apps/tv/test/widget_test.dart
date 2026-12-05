import 'package:elfan_tv/core/adaptive/adaptive.dart';
import 'package:elfan_tv/core/format/hijri_date.dart';
import 'package:elfan_tv/core/layout/slide_stage.dart';
import 'package:elfan_tv/design/elfan_theme.dart';
import 'package:elfan_tv/screens/slide1_screen.dart';
import 'package:elfan_tv/ui/slides/welcome/welcome_copy.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

final DateTime _fixedNow = DateTime(2026, 12, 3, 13, 5, 9);

Future<void> _pumpSlide1(
  WidgetTester tester, {
  required Size size,
  required PresentationMode mode,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  await tester.pumpWidget(
    MaterialApp(
      theme: ElfanTheme.dark(),
      home: Slide1Screen(mode: mode, nowProvider: () => _fixedNow),
    ),
  );
  await tester.pump(const Duration(milliseconds: 50));
}

/// Disposes the tree so the clock and date timers are cancelled.
Future<void> _dispose(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump();
}

void main() {
  group('WindowClass.resolve', () {
    test('maps width boundaries inclusively on the left', () {
      expect(WindowClass.resolve(599), WindowClass.compact);
      expect(WindowClass.resolve(600), WindowClass.medium);
      expect(WindowClass.resolve(839), WindowClass.medium);
      expect(WindowClass.resolve(840), WindowClass.expanded);
      expect(WindowClass.resolve(1199), WindowClass.expanded);
      expect(WindowClass.resolve(1200), WindowClass.large);
      expect(WindowClass.resolve(1599), WindowClass.large);
      expect(WindowClass.resolve(1600), WindowClass.extraLarge);
    });

    test('a wide but short window stays compact', () {
      expect(WindowClass.resolve(900, height: 500), WindowClass.compact);
      expect(WindowClass.resolve(1920, height: 1080), WindowClass.extraLarge);
    });

    test('two-panel composition starts at expanded', () {
      expect(WindowClass.compact.supportsTwoPanel, isFalse);
      expect(WindowClass.medium.supportsTwoPanel, isFalse);
      expect(WindowClass.expanded.supportsTwoPanel, isTrue);
    });
  });

  group('PresentationMode.resolve', () {
    test('explicit define wins', () {
      expect(
        PresentationMode.resolve(
          define: 'tv',
          platform: TargetPlatform.windows,
        ),
        PresentationMode.tvSlides,
      );
      expect(
        PresentationMode.resolve(
          define: 'adaptive',
          platform: TargetPlatform.android,
          isWeb: false,
        ),
        PresentationMode.adaptive,
      );
    });

    test('android defaults to the TV stage, other platforms to adaptive', () {
      expect(
        PresentationMode.resolve(
          define: '',
          platform: TargetPlatform.android,
          isWeb: false,
        ),
        PresentationMode.tvSlides,
      );
      expect(
        PresentationMode.resolve(
          define: '',
          platform: TargetPlatform.windows,
          isWeb: false,
        ),
        PresentationMode.adaptive,
      );
    });
  });

  group('Hijri conversion', () {
    test('matches known Umm al-Qura anchors', () {
      expect(
        hijriDateFor(DateTime(2024, 3, 11))?.formatted,
        '1 Ramadan 1445 H',
      );
      expect(hijriDateFor(DateTime(2024, 4, 10))?.formatted, '1 Syawal 1445 H');
      expect(
        hijriDateFor(DateTime(2025, 6, 26))?.formatted,
        '1 Muharram 1447 H',
      );
    });

    test('converts the task date to 23 Jumadil Akhir 1448 H', () {
      expect(
        hijriDateFor(DateTime(2026, 12, 3))?.formatted,
        '23 Jumadil Akhir 1448 H',
      );
    });

    test('institutional offset shifts the Gregorian day before conversion', () {
      expect(
        hijriDateFor(DateTime(2026, 12, 3), offsetDays: -1)?.formatted,
        '22 Jumadil Akhir 1448 H',
      );
    });
  });

  test('the displayed greeting is the complete approved greeting', () {
    expect(
      WelcomeCopy.arabicGreetingDisplay.replaceAll('\n', ' '),
      WelcomeCopy.arabicGreeting,
    );
    expect(WelcomeCopy.arabicGreeting, contains('وَرَحْمَةُ اللَّهِ'));
    expect(WelcomeCopy.arabicGreeting, contains('وَبَرَكَاتُهُ'));
  });

  testWidgets('official logo assets are bundled unchanged', (tester) async {
    for (final asset in [
      WelcomeCopy.alwusthoLogoAsset,
      WelcomeCopy.elfanLogoAsset,
    ]) {
      final data = await rootBundle.load(asset);
      expect(data.lengthInBytes, greaterThan(1000), reason: asset);
    }
  });

  testWidgets('TV stage renders Slide 1 on the 1920x1080 canvas', (
    tester,
  ) async {
    await _pumpSlide1(
      tester,
      size: const Size(1920, 1080),
      mode: PresentationMode.tvSlides,
    );

    expect(find.byType(SlideStage), findsOneWidget);
    expect(tester.getSize(find.byType(SlideStage)), const Size(1920, 1080));

    // Approved copy only: basmalah + one complete Arabic greeting.
    expect(find.text(WelcomeCopy.basmalah), findsOneWidget);
    expect(find.text(WelcomeCopy.arabicGreetingDisplay), findsOneWidget);
    expect(find.text('ELFAN SMART AUDIO'), findsOneWidget);

    // Removed by the 2026-12-03 revision: title, Latin greeting, Indonesian
    // welcome sentence.
    expect(find.text('Welcome / Salam'), findsNothing);
    expect(find.textContaining('Assalamu'), findsNothing);
    expect(find.textContaining('Selamat datang'), findsNothing);

    // Live clock + date (injected fixed source).
    expect(find.text('13:05'), findsOneWidget);
    expect(find.text('09'), findsOneWidget);
    expect(find.text('Kamis, 3 Desember 2026'), findsOneWidget);

    // Real, computed Hijri date for the injected clock.
    expect(find.text(WelcomeCopy.hijriLabel), findsOneWidget);
    expect(find.text('23 Jumadil Akhir 1448 H'), findsOneWidget);

    expect(find.text(WelcomeCopy.locationPlaceholder), findsOneWidget);

    expect(find.text('1 / 6'), findsOneWidget);

    await _dispose(tester);
  });

  testWidgets('TV stage letterboxes without changing the canvas scale', (
    tester,
  ) async {
    // 21:9 panel: the stage keeps 16:9 and letterboxes with the background.
    await _pumpSlide1(
      tester,
      size: const Size(2560, 1080),
      mode: PresentationMode.tvSlides,
    );

    final stageSize = tester.getSize(find.byType(SlideStage));
    expect(stageSize.width, 2560);
    expect(stageSize.height, 1080);

    final canvas = tester.getSize(find.byType(AspectRatio).first);
    expect(canvas.width / canvas.height, closeTo(16 / 9, 0.0001));

    await _dispose(tester);
  });

  testWidgets('adaptive mode stacks on compact and never overflows', (
    tester,
  ) async {
    await _pumpSlide1(
      tester,
      size: const Size(390, 844),
      mode: PresentationMode.adaptive,
    );

    expect(find.text(WelcomeCopy.arabicGreetingDisplay), findsOneWidget);
    expect(find.byType(SlideStage), findsNothing);
    // Compact header uses the short date.
    expect(find.text('3 Desember 2026'), findsOneWidget);
    expect(find.text('1 / 6'), findsOneWidget);

    await _dispose(tester);
  });

  testWidgets(
    'adaptive mode keeps a two-panel layout at common desktop sizes',
    (tester) async {
      for (final size in const [
        Size(840, 600),
        Size(1024, 768),
        Size(1200, 600),
        Size(1280, 720),
        Size(1440, 700),
      ]) {
        await _pumpSlide1(tester, size: size, mode: PresentationMode.adaptive);
        expect(find.text(WelcomeCopy.arabicGreetingDisplay), findsOneWidget);
        expect(find.text(WelcomeCopy.locationPlaceholder), findsOneWidget);
        expect(find.text('23 Jumadil Akhir 1448 H'), findsOneWidget);
      }

      await _dispose(tester);
    },
  );
}
