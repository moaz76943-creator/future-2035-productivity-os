import 'dart:convert';
import 'dart:ui' show Locale;

import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// File code of the titles for an app locale: Traditional Chinese (zh-Hant, TW, HK, MO) has its own
/// file, every other locale uses its language ('pt-BR' -> 'pt', 'en-GB' -> 'en').
String sectionNamesCode(Locale l) {
  final traditional =
      l.languageCode == 'zh' && (l.scriptCode == 'Hant' || const {'TW', 'HK', 'MO'}.contains(l.countryCode));
  return traditional ? 'zh_Hant' : l.languageCode;
}

/// Section titles in one language: English title -> translation (assets/taxonomy/names/<code>.json).
/// A missing file or title means "show the English one": a title is never empty.
Future<Map<String, String>> loadSectionNames(String code) async {
  try {
    final raw = jsonDecode(await rootBundle.loadString('assets/taxonomy/names/$code.json'));
    if (raw is! Map<String, dynamic>) return const {};
    return {
      for (final e in raw.entries)
        if (e.value is String && (e.value as String).trim().isNotEmpty) e.key: (e.value as String).trim(),
    };
  } on Object {
    return const {};
  }
}

final sectionNamesProvider = FutureProvider.family<Map<String, String>, String>(
  (ref, code) => loadSectionNames(code),
);
