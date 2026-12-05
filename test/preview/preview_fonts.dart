import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// Loads the app's real fonts (Manrope, ReadexPro, NotoSansDevanagari from
/// `assets/fonts`) and the SDK icon font, so Arabic and English text renders
/// legibly instead of Ahem blocks. Call inside `tester.runAsync`.
Future<void> loadPreviewFonts() async {
  const families = {
    'Manrope': 'assets/fonts/Manrope.ttf',
    'ReadexPro': 'assets/fonts/ReadexPro.ttf',
    'NotoSansDevanagari': 'assets/fonts/NotoSansDevanagari.ttf',
  };
  for (final e in families.entries) {
    await (FontLoader(e.key)..addFont(rootBundle.load(e.value))).load();
  }
  final exe = Platform.resolvedExecutable;
  final cut = exe.indexOf('bin/cache');
  if (cut < 0) fail('Cannot find the Flutter SDK cache to load MaterialIcons.');
  final icons = File(
    '${exe.substring(0, cut)}bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
  );
  if (!icons.existsSync()) fail('MaterialIcons-Regular.otf not found at ${icons.path}');
  await (FontLoader(
    'MaterialIcons',
  )..addFont(Future.value(ByteData.sublistView(icons.readAsBytesSync())))).load();
}
