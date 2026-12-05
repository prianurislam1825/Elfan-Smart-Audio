import 'package:flutter/material.dart';

import 'core/adaptive/adaptive.dart';
import 'design/elfan_theme.dart';
import 'screens/slide1_screen.dart';

/// ELFAN TV application shell.
class ElfanTvApp extends StatelessWidget {
  const ElfanTvApp({super.key, this.presentationMode});

  /// Optional presentation override; resolved from the environment/platform
  /// when null (see [PresentationMode.resolve]).
  final PresentationMode? presentationMode;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ELFAN TV',
      debugShowCheckedModeBanner: false,
      theme: ElfanTheme.dark(),
      home: Slide1Screen(mode: presentationMode),
    );
  }
}
