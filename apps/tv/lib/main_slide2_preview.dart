import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'design/elfan_theme.dart';
import 'screens/slide2_preview_screen.dart';
import 'ui/components/digital_clock.dart' show NowProvider;
import 'ui/slides/dashboard/dashboard_models.dart';

/// Preview entry point for **Slide 2 only**.
///
/// The default entry point (`lib/main.dart` → `ElfanTvApp` → `Slide1Screen`) is
/// deliberately untouched: Slide 1 stays the app's home and keeps its approved
/// look and behaviour. Slide 2 is reachable exclusively from here, which also
/// means no six-slide rotation is enabled.
///
/// Run:
/// ```bash
/// flutter run -d windows -t lib/main_slide2_preview.dart
/// flutter run -d windows -t lib/main_slide2_preview.dart \
///   --dart-define=SLIDE2_STATE=empty
/// ```
///
/// Inside the preview, keys `1`–`4` (or `←` / `→`) switch the card state:
/// ready · loading · empty · error. Data is sample data
/// (`DashboardPreviewData`), marked in the footer with `PRATINJAU · DATA CONTOH`.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Same kiosk behaviour as the TV entry point; a no-op on desktop and web.
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);

  runApp(const Slide2PreviewApp());
}

class Slide2PreviewApp extends StatelessWidget {
  const Slide2PreviewApp({super.key});

  /// `--dart-define=SLIDE2_STATE=ready|loading|empty|error`.
  static const String stateDefineKey = 'SLIDE2_STATE';

  /// `--dart-define=SLIDE2_TIME=13:05` (or `13:05:30`) freezes the preview clock
  /// so screenshots and motion reviews are reproducible. Unset means real time.
  static const String timeDefineKey = 'SLIDE2_TIME';

  /// Fixed clock for reproducible captures, or `null` for the real clock.
  static NowProvider? clockProvider() {
    const value = String.fromEnvironment(timeDefineKey);
    if (value.isEmpty) return null;
    final parts = value.split(':');
    if (parts.length < 2) return null;
    final hour = int.tryParse(parts[0]);
    final minute = int.tryParse(parts[1]);
    final second = parts.length > 2 ? int.tryParse(parts[2]) : 0;
    if (hour == null || minute == null || second == null) return null;
    if (hour < 0 || hour > 23 || minute < 0 || minute > 59) return null;
    final fixed = DateTime(2026, 12, 5, hour, minute, second.clamp(0, 59));
    return () => fixed;
  }

  /// Initial card state of the preview (defaults to `ready`).
  static CardDataState initialState() {
    const value = String.fromEnvironment(stateDefineKey, defaultValue: 'ready');
    return switch (value.trim().toLowerCase()) {
      'loading' => CardDataState.loading,
      'empty' => CardDataState.empty,
      'error' => CardDataState.error,
      _ => CardDataState.ready,
    };
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ELFAN TV — Preview Slide 2',
      debugShowCheckedModeBanner: false,
      theme: ElfanTheme.dark(),
      home: Slide2PreviewScreen(
        initialState: initialState(),
        nowProvider: clockProvider(),
      ),
    );
  }
}
