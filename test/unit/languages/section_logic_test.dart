import 'package:flutter_test/flutter_test.dart';
import 'package:future_os/features/languages/domain/content_manifest.dart';
import 'package:future_os/features/languages/domain/record_access.dart';
import 'package:future_os/features/languages/presentation/daily_path_screen.dart';
import 'package:future_os/features/languages/presentation/dialect_compare_screen.dart';
import 'package:future_os/features/languages/presentation/exercises_screen.dart';

void main() {
  group('voiceFor', () {
    test('a Gurmukhi voice does not speak Shahmukhi', () {
      expect(voiceFor('pa-Arab-PK', ['pa-IN', 'en-US']), isFalse);
      expect(voiceFor('pa-Arab-PK', ['pa-Arab-PK']), isTrue);
    });

    test('another region is another accent', () {
      expect(voiceFor('en-GB', ['en-US']), isFalse);
      expect(voiceFor('en-GB', ['en']), isTrue);
      expect(voiceFor('de', ['de-DE']), isTrue);
    });

    test('languages with no voice stay hidden', () {
      expect(voiceFor('ceb', ['fil-PH', 'en-US']), isFalse);
      expect(voiceFor('tg-TJ', ['ru-RU']), isFalse);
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

  test('comparison shows agreement and drops gaps', () {
    final rows = compareWords(
      [
        {'id': 'W1', 'value': 'color'},
        {'id': 'W2', 'value': 'house'},
        {'id': 'W3', 'value': 'only here'},
      ],
      [
        {'id': 'W1', 'value': 'colour'},
        {'id': 'W2', 'value': 'house'},
      ],
    );
    expect(rows.length, 2);
    expect(rows.where((r) => r.same).length, 1);
  });

  test('a dated challenge is the same all day', () {
    final all = [for (var i = 0; i < 500; i++) {'exercise_id': 'E$i', 'type': 't${i % 5}'}];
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
      final all = [for (var i = 0; i < n; i++) {'exercise_id': 'E$i'}];
      final slice = exerciseSlice(all, 3);
      expect(slice.length, n < 12 ? n : 12);
      expect(slice.map((r) => r.s('exercise_id')).toSet().length, slice.length);
    }
  });
}
