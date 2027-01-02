import 'package:flutter_test/flutter_test.dart';
import 'package:future_os/features/languages/domain/content_manifest.dart';
import 'package:future_os/features/languages/domain/record_access.dart';
import 'package:future_os/features/languages/presentation/daily_path_screen.dart';
import 'package:future_os/features/languages/presentation/exercises_screen.dart';

void main() {
  group('voiceFor', () {
    test('a Gurmukhi voice does not speak Shahmukhi', () {
      expect(voiceFor('pa-Arab-PK', ['pa-IN', 'en-US']), isFalse);
      expect(voiceFor('pa-Arab-PK', ['pa-Arab-PK']), isTrue);
    });

    test('another region is another accent', () {
      expect(voiceFor('en-GB', ['en-US']), isFalse);
      expect(voiceFor('en-GB', ['en']), isFalse); // a bare listing proves no accent
      expect(voiceFor('de', ['de-DE']), isTrue);
    });

    test('languages with no voice stay hidden', () {
      // All four with no documented free voice, each against the
      // substitute a base-language check would have borrowed.
      expect(voiceFor('ceb', ['fil-PH', 'en-US']), isFalse);
      expect(voiceFor('mn', ['ru-RU']), isFalse);
      expect(voiceFor('tg-TJ', ['ru-RU']), isFalse);
      expect(voiceFor('pa-Arab-PK', ['pa-IN', 'ur-PK', 'ar-SA']), isFalse);
      // And each appears the moment a real voice for it exists:
      // hiding is about the phone, not a ban on the language.
      expect(voiceFor('ceb', ['ceb-PH']), isTrue);
      expect(voiceFor('mn', ['mn-MN']), isTrue);
      expect(voiceFor('tg-TJ', ['tg-TJ']), isTrue);
      expect(voiceFor('pa-Arab-PK', ['pa-Arab-PK']), isTrue);
    });
  });

  test('an Arabic-only explanation keeps its own direction', () {
    final r = <String, dynamic>{'explanation_ar': 'شرح'};
    expect(r.explained('explanation', 'de')?.tag, 'ar');
    final both = <String, dynamic>{'explanation_ar': 'شرح', 'explanation_en': 'Why'};
    expect(both.explained('explanation', 'de')?.text, 'Why');
    expect(both.explained('explanation', 'ar')?.text, 'شرح');
  });

  test('absent optional fields stay absent', () {
    final family = <String, dynamic>{'family_id': 'WF-1', 'members': <dynamic>[]};
    expect(family.s('base_form'), isNull);
    expect(<String, dynamic>{'input': 0}.scalar('input'), '0');
  });

  // The on-phone word comparison this file used to test is gone: the screen
  // reads the family the builder measured, and word_order_dialects_test.dart
  // covers what it may and may not claim.

  test('a dated challenge is the same all day', () {
    final all = [
      for (var i = 0; i < 500; i++) {'exercise_id': 'E$i', 'type': 't${i % 5}'},
    ];
    final a = exerciseSlice(all, 20261218).map((r) => r.s('exercise_id')).toList();
    final b = exerciseSlice(all, 20261218).map((r) => r.s('exercise_id')).toList();
    final c = exerciseSlice(all, 20261219).map((r) => r.s('exercise_id')).toList();
    expect(a, b);
    expect(a, isNot(c));
    expect(a.toSet().length, a.length);
  });

  test('stage comes from sequencing, never from production tier', () {
    expect(stageOf(ContentSection.sentences, {'cefr_level': 'B2'}), 3);
    // Tier put conceptualize in stage 0 and fenced talk into stage 3.
    expect(stageOf(ContentSection.verbs, {'tier': 2}), isNull);
    expect(stageOf(ContentSection.verbs, {'tier': 4, 'stage': 0}), 0);
    expect(stageOf(ContentSection.words, {}, branch: 'basics.greetings'), 0);
    expect(stageOf(ContentSection.words, {}, branch: 'world.science'), 3);
    // The unclassified shelf is not common words.
    expect(stageOf(ContentSection.words, {}, branch: 'world.common_02'), 2);
    expect(stageOf(ContentSection.words, {}, branch: 'world.science', shippedStage: 1), 1);
  });

  test('a slice terminates when step and length share a factor', () {
    // 194 with step 97 reached two indexes and cycled forever.
    for (final n in [7, 14, 97, 194, 291, 1000]) {
      final all = [
        for (var i = 0; i < n; i++) {'exercise_id': 'E$i'},
      ];
      final slice = exerciseSlice(all, 3);
      expect(slice.length, n < 12 ? n : 12);
      expect(slice.map((r) => r.s('exercise_id')).toSet().length, slice.length);
    }
  });
}
