import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:future_os/core/speech/voice_fairness.dart';

/// The fairest voice, measured over all 81 languages and dialects.
///
/// Documented status is the 2026-12-18 coverage table
/// (tts_coverage_81.md): 62 of the 81 have a documented Google device
/// voice that passes this rule on that list, 4 have no documented free
/// voice (ceb, mn, pa-Arab-PK, tg-TJ), 5 have only another accent's
/// voice (en-CA, en-IE, en-NZ, en-ZA, nn), es-419 has only a substitute
/// region documented (es-US), and 9 have no Google voice but an open
/// or robotic one a phone could list (fa, az, kk, uz, ka, hy, ky, mk,
/// be). Nothing here claims a voice was heard: pronunciation on a real
/// device stays UNKNOWN without a human listener.
void main() {
  final languages = (jsonDecode(File('lib/l10n/languages.json').readAsStringSync()) as List)
      .cast<Map<String, dynamic>>();
  final tags = [for (final l in languages) l['tag'] as String];
  final codes = [for (final l in languages) l['code'] as String];

  test('the table is all 81 languages and dialects', () {
    expect(tags, hasLength(81));
    expect(tags.toSet(), hasLength(81));
  });

  test('every language speaks when the phone lists its own voice', () {
    for (final tag in tags) {
      expect(voiceFairFor(tag, [tag]), isTrue, reason: tag);
    }
  });

  test('the four with no documented voice hide behind substitutes', () {
    expect(voiceFairFor('ceb', ['fil-PH', 'en-US']), isFalse);
    expect(voiceFairFor('mn', ['ru-RU']), isFalse);
    expect(voiceFairFor('tg-TJ', ['ru-RU', 'fa-IR']), isFalse);
    expect(voiceFairFor('pa-Arab-PK', ['pa-IN', 'ur-PK', 'ar-SA']), isFalse);
    // And appear the moment a real voice exists: hiding is about the
    // phone, not a ban on the language.
    expect(voiceFairFor('ceb', ['ceb-PH']), isTrue);
    expect(voiceFairFor('mn', ['mn-MN']), isTrue);
    expect(voiceFairFor('tg-TJ', ['tg']), isTrue);
    expect(voiceFairFor('pa-Arab-PK', ['pa-Arab']), isTrue);
  });

  test('the five accent-only varieties are never graded on a substitute', () {
    const substitutePhone = ['en-US', 'en-GB', 'en-AU', 'nb-NO'];
    for (final tag in ['en-CA', 'en-IE', 'en-NZ', 'en-ZA', 'nn']) {
      expect(voiceFairFor(tag, substitutePhone), isFalse, reason: tag);
      expect(voiceFairFor(tag, [tag]), isTrue, reason: tag);
    }
  });

  test('a bare listing proves no accent for a multi-variety language', () {
    for (final tag in [
      'en-US',
      'en-GB',
      'en-CA',
      'en-AU',
      'en-NZ',
      'en-IE',
      'en-ZA',
      'es-419',
      'pt-BR',
      'pt-PT',
      'zh-CN',
      'zh-TW',
      'fr-CA',
    ]) {
      final bare = tag.split('-').first;
      expect(voiceFairFor(tag, [bare]), isFalse, reason: tag);
    }
    // Sole varieties keep their bare listing: it cannot be another
    // variety of the same language in this app.
    expect(voiceFairFor('hi-IN', ['hi']), isTrue);
    expect(voiceFairFor('tg-TJ', ['tg']), isTrue);
  });

  test('script proves the variety, region proves the script', () {
    expect(voiceFairFor('zh-TW', ['zh-Hant']), isTrue);
    expect(voiceFairFor('zh-CN', ['zh-Hans']), isTrue);
    expect(voiceFairFor('zh-TW', ['zh-CN', 'zh-Hans']), isFalse);
    expect(voiceFairFor('zh-Hant', ['zh-TW']), isTrue);
    expect(voiceFairFor('pa', ['pa-Arab-PK']), isFalse);
    expect(voiceFairFor('pa', ['pa-IN']), isTrue);
    expect(voiceFairFor('sr', ['sr-Latn']), isFalse);
    expect(voiceFairFor('sr', ['sr-RS']), isTrue);
  });

  test('on a substitute-only phone exactly the claimed varieties pass', () {
    const phone = [
      'en-US', 'nb-NO', 'fil-PH', 'ru-RU', 'pa-IN', 'pt-PT', 'es-ES', 'fr-FR', 'zh-CN',
    ];
    final fair = [
      for (var i = 0; i < tags.length; i++)
        if (voiceFairFor(tags[i], phone)) codes[i],
    ];
    expect(fair, ['en', 'en_US', 'es', 'pt_PT', 'zh', 'fr', 'ru', 'fil', 'nb', 'pa']);
  });

  test('on the documented Google list 62 of 81 pass, 19 hide honestly', () {
    const google = [
      'af-ZA', 'ar-SA', 'bg', 'bn-BD', 'bs', 'ca', 'cs', 'da', 'de', 'el',
      'en-US', 'en-AU', 'en-GB', 'es-ES', 'es-US', 'et', 'eu', 'fi', 'fil',
      'fr', 'fr-CA', 'gl', 'gu', 'hi', 'hr', 'hu', 'id', 'is', 'it', 'ja',
      'kn', 'ko', 'lt', 'lv', 'ml', 'mr', 'ms', 'nb-NO', 'ne', 'nl-NL',
      'pa-IN', 'pl', 'pt-BR', 'pt-PT', 'ro', 'ru', 'si', 'sk', 'sl', 'sq',
      'sr', 'sv', 'sw-KE', 'ta', 'te', 'th', 'tr', 'uk', 'ur-PK', 'vi',
      'zh-CN', 'zh-TW',
    ];
    final hidden = [
      for (var i = 0; i < tags.length; i++)
        if (!voiceFairFor(tags[i], google)) codes[i],
    ];
    expect(hidden, [
      'en_CA', 'en_NZ', 'en_IE', 'en_ZA', 'es_419', 'ceb', 'fa', 'nn',
      'pa_Arab', 'az', 'kk', 'uz', 'ka', 'hy', 'mn', 'ky', 'tg', 'mk', 'be',
    ]);
  });
}
