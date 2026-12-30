import 'package:flutter_test/flutter_test.dart';
import 'package:future_os/features/languages/domain/record_access.dart';
import 'package:future_os/features/languages/domain/story_season_two.dart';

/// Season two is a longer sitting over season one's own words, so the
/// witnesses are shaped like the built packs: five episodes at A1 with
/// four questions each, six at B2 with five, a recap on every episode
/// but the first and a hook on every episode but the last. The counts
/// below are the pilot's, measured on the live manifest before this
/// was written: 1,043 series and 5,616 episodes in 81 languages grow
/// 1,043 season-two series of 2,487 chapters, inheriting all 24,870
/// questions; a full language reads 13 series as 31 chapters.
Rec episode(int n, {int questions = 4, String? body, bool last = false}) => {
  'episode': n,
  'title': 'Part $n',
  if (n > 1) 'recap': 'Before part $n.',
  'body': body ?? 'Body of part $n.\n\nSecond paragraph of part $n.',
  if (!last) 'cliffhanger': 'Hook of part $n.',
  'word_count': 200,
  'target_words': [
    {'word': 'word$n', 'meaning_ar': 'معنى $n'},
    {'word': 'shared', 'meaning_ar': 'مشترك'},
  ],
  'questions': [
    for (var q = 0; q < questions; q++)
      {
        'question': 'Question $q of part $n?',
        'options': ['a', 'b', 'c'],
        'answer_index': 0,
        'explanation_ar': 'لأن النص يقول ذلك.',
      },
  ],
};

Rec series(int episodes, {String cefr = 'A1', int questions = 4}) => {
  'series_id': 'ST-XX-$cefr-01',
  'lang': 'xx',
  'cefr_level': cefr,
  'title': 'The Clock Tower',
  'setting': 'A small town.',
  'cast': [
    {'name': 'Mara', 'role': 'clock keeper'},
  ],
  'episodes': [
    for (var n = 1; n <= episodes; n++)
        episode(n, questions: questions, last: n == episodes),
  ],
};

void main() {
  group('storySeasonTwo', () {
    test('five A1 episodes read as two chapters, then three, at A2', () {
      final s2 = storySeasonTwo(series(5))!;
      expect(s2['series_id'], 'ST-XX-A1-01-S2');
      expect(s2['source_series_id'], 'ST-XX-A1-01');
      expect(s2['season'], 2);
      expect(s2.cefr, 'A2');
      final chapters = s2.maps('episodes');
      expect(chapters, hasLength(2));
      expect(chapters[0]['source_episodes'], [1, 2]);
      expect(chapters[1]['source_episodes'], [3, 4, 5]);
      // Longer sittings, measured in the data's own word counts.
      expect(chapters[0]['word_count'], 400);
      expect(chapters[1]['word_count'], 600);
      // Every question inherited, in order, none invented.
      expect(chapters[0].maps('questions'), hasLength(8));
      expect(chapters[1].maps('questions'), hasLength(12));
      expect(
        chapters[1].maps('questions').first['question'],
        'Question 0 of part 3?',
      );
    });

    test('six B2 episodes read as three even chapters, capped at C1', () {
      final s2 = storySeasonTwo(series(6, cefr: 'B2', questions: 5))!;
      expect(s2.cefr, 'C1');
      final chapters = s2.maps('episodes');
      expect(chapters, hasLength(3));
      for (final c in chapters) {
        expect(c.maps('questions'), hasLength(10));
        expect(c['word_count'], 400);
      }
      expect(seasonTwoCefr('C1'), 'C1');
      expect(seasonTwoCefr('C2'), 'C2');
      expect(seasonTwoCefr(null), isNull);
      expect(seasonTwoCefr('beginner'), isNull);
    });

    test('a chapter keeps the recap before it and the hook after it', () {
      final chapters = storySeasonTwo(series(5))!.maps('episodes');
      // Chapter one opens the series: no recap exists, none is invented.
      expect(chapters[0].containsKey('recap'), isFalse);
      // Chapter two recaps episode two, not episodes three or four.
      expect(chapters[1]['recap'], 'Before part 3.');
      // The hook that closes a chapter is its last episode's.
      expect(chapters[0]['cliffhanger'], 'Hook of part 2.');
      // The series ending has no hook, and none is invented.
      expect(chapters[1].containsKey('cliffhanger'), isFalse);
      // Bodies join in order, paragraph breaks intact for the reader.
      expect(
        chapters[0]['body'],
        'Body of part 1.\n\nSecond paragraph of part 1.\n\n'
        'Body of part 2.\n\nSecond paragraph of part 2.',
      );
      expect(chapters[0]['title'], 'Part 1 · Part 2');
    });

    test('target words union without repeating a shared word', () {
      final chapters = storySeasonTwo(series(5))!.maps('episodes');
      final words = <Object?>[
        for (final w in chapters[0].maps('target_words')) w['word'],
      ];
      expect(words, ['word1', 'shared', 'word2']);
    });

    test('cast and setting ride along, season one is not mutated', () {
      final s1 = series(5);
      final s2 = storySeasonTwo(s1)!;
      expect(s2['cast'], s1['cast']);
      expect(s2['setting'], 'A small town.');
      expect(s1['series_id'], 'ST-XX-A1-01');
      expect(s1.maps('episodes'), hasLength(5));
      expect(s1.containsKey('season'), isFalse);
    });

    test('absence stays absence: short, holed or unnamed series', () {
      expect(storySeasonTwo(series(3)), isNull);
      final holed = series(5);
      (holed['episodes'] as List<dynamic>)[2] = episode(3, body: '  ');
      expect(storySeasonTwo(holed), isNull);
      final unnamed = series(5)..remove('series_id');
      expect(storySeasonTwo(unnamed), isNull);
    });

    test('a refused scenario is refused by its shared metadata', () {
      final dating = series(5)..['title_en'] = 'A dating story';
      expect(storySeasonTwo(dating), isNull);
      final worship = series(5);
      ((worship['episodes'] as List<dynamic>).first as Rec)['values'] = ['prayer'];
      expect(storySeasonTwo(worship), isNull);
      // Whole tokens only: a barcode is not a bar.
      final barcode = series(5)..['title_en'] = 'The barcode on the crate';
      expect(storySeasonTwo(barcode), isNotNull);
    });
  });

  group('seasonTwoDoneChapters', () {
    test('progress is inherited from season one, chapter by chapter', () {
      final s2 = storySeasonTwo(series(5))!;
      expect(seasonTwoDoneChapters(s2, const {}), isEmpty);
      // Episodes 1-2 done finishes chapter one; 3-4 alone do not
      // finish chapter two, which also holds episode 5.
      expect(
        seasonTwoDoneChapters(s2, {
          'ST-XX-A1-01#1',
          'ST-XX-A1-01#2',
          'ST-XX-A1-01#3',
          'ST-XX-A1-01#4',
        }),
        {1},
      );
      expect(
        seasonTwoDoneChapters(s2, {
          for (var n = 1; n <= 5; n++) 'ST-XX-A1-01#$n',
        }),
        {1, 2},
      );
    });

    test("a chapter's own row counts without season one", () {
      final s2 = storySeasonTwo(series(5))!;
      expect(seasonTwoDoneChapters(s2, {'ST-XX-A1-01-S2#2'}), {2});
      // Another series' rows never leak in.
      expect(seasonTwoDoneChapters(s2, {'ST-XX-A1-02#1', 'ST-XX-A1-02#2'}),
          isEmpty);
    });
  });
}
