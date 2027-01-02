import 'dart:convert';
import 'dart:ui' show Locale;

import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/localization/app_locales.dart';
import '../../languages/domain/language_codes.dart';

/// File code of the topic titles for an app locale, from the one codes table.
///
/// Varieties share the list they genuinely share ('en-AU' -> 'en'), while nn,
/// ceb, tg and Shahmukhi Punjabi have codes of their own: a Bokmål or
/// Gurmukhi title list is not theirs, and a missing file shows English
/// titles rather than the wrong script. A device locale the app does not
/// ship still resolves Traditional Chinese by script or region.
String sectionNamesCode(Locale l) {
  final known = AppLocales.all.where((a) => a.locale == l).firstOrNull;
  if (known != null) return codesForTag(known.tag).taxonomyNames;
  final traditional =
      l.languageCode == 'zh' && (l.scriptCode == 'Hant' || const {'TW', 'HK', 'MO'}.contains(l.countryCode));
  if (traditional) return 'zh_Hant';
  if (l.languageCode == 'pa' && l.scriptCode == 'Arab') return 'pa_Arab';
  return l.languageCode;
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
