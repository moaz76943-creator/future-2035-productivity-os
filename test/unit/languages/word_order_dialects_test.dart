import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:future_os/core/database/app_database.dart';
import 'package:future_os/core/time/clock.dart';
import 'package:future_os/features/flashcards/domain/srs_scheduler.dart';
import 'package:future_os/features/languages/data/content_srs_repository.dart';
import 'package:future_os/features/languages/domain/content_manifest.dart';
import 'package:future_os/features/languages/domain/content_srs.dart';
import 'package:future_os/features/languages/domain/dialect_compare.dart';
import 'package:future_os/features/languages/domain/exercise_grading.dart';
import 'package:future_os/features/languages/domain/record_access.dart';
import 'package:future_os/features/languages/presentation/exercises_screen.dart';

/// The two specifications that waited for a merge owner: a word order nobody
/// can prove wrong, and a dialect comparison the builder measured.
///
/// Records below are shaped like the packed ones, and several are taken from
/// them, because the interesting cases are the data's and not invented: a
/// fixed tile that occurs again later in the sentence, a Portuguese template
/// on both sides, a Chinese fragment that is not a word pair.
void main() {
  group('word order tiles', () {
    test('exactly one fixed tile leaves the tray', () {
      // Real German item: "Sie" is given and occurs again in the clause.
      const tiles = [
        'anrufen',
        'Sie',
        'uns',
        'sagten,',
        'würden',
        'dass',
        'Sie',
        'Ihrer',
        'Besprechung',
        'nach',
      ];
      final tray = tileTray(tiles: tiles, fixedFirst: 'Sie', placed: const []);
      expect(tray.where((t) => t == 'Sie'), hasLength(1));
      expect(tray, hasLength(9));
      // Placing the second copy empties it, and only it.
      expect(
        tileTray(tiles: tiles, fixedFirst: 'Sie', placed: const ['Sie']).where((t) => t == 'Sie'),
        isEmpty,
      );
    });

    test('a repeated tile is removed once per placement', () {
      const tiles = ['من', 'أسهل', 'اليوم', 'درس', 'أمس', 'درس'];
      expect(tileTray(tiles: tiles, fixedFirst: 'درس', placed: const []), hasLength(5));
      expect(
        tileTray(tiles: tiles, fixedFirst: 'درس', placed: const ['اليوم', 'أسهل', 'من', 'درس']),
        ['أمس'],
      );
    });

    test('tiles need no apostrophe fold, because they are one list', () {
      // Measured 2026-12-19 over all 60,517 items, 2,050 of them carrying
      // a mark: the generator shuffles a copy of the answer's own tiles
      // and gives tiles[0], so the tray matched the answer as a multiset
      // every time, the fixed tile was always in it byte for byte, and no
      // sentence held two tiles a reader could not tell apart. Uzbek's 14
      // mixed items mix its two letters, not two encodings. This is
      // EX-uk-WO-S0609 as packed, U+2019 and all; a mismatch here is
      // notProvenWrong anyway, never a graded error.
      const tray = ['перевіряє', 'Керівник', 'щоп’ятниці', 'звіт'];
      const answer = ['Керівник', 'перевіряє', 'звіт', 'щоп’ятниці'];
      expect(tileTray(tiles: tray, fixedFirst: 'Керівник', placed: answer.sublist(1)), isEmpty);
      expect(sameOrder(builtOrder(fixedFirst: 'Керівник', placed: answer.sublist(1)), answer), isTrue);
    });

    test('identical tiles are interchangeable', () {
      expect(sameOrder(['der', 'Hund', 'der'], ['der', 'Hund', 'der']), isTrue);
      expect(sameOrder(['der', 'der', 'Hund'], ['der', 'Hund', 'der']), isFalse);
      expect(sameOrder(['der'], ['der', 'Hund']), isFalse);
    });

    test('the built sentence keeps its tiles and its final mark', () {
      expect(
        orderText(builtOrder(fixedFirst: 'Ich', placed: ['wohne', 'hier']), '.'),
        'Ich wohne hier.',
      );
      expect(orderText(['Հայրս', 'է'], '։'), 'Հայրս է։');
      expect(orderText(['no', 'mark'], null), 'no mark');
    });

    test('a session skips a word order with no meaning, and nothing else', () {
      final all = <Rec>[
        for (var i = 0; i < 40; i++)
          {
            'exercise_id': 'E$i',
            'type': i.isEven ? 'word_order' : 'word_meaning',
            'prompt': <String, dynamic>{if (i % 4 == 0) 'meaning': 'معنى'},
          },
      ];
      final slice = exerciseSlice(all, 7, size: 40);
      expect(slice.where((r) => r.s('type') == 'word_order').length, 10);
      expect(slice.where((r) => r.s('type') == 'word_meaning').length, 20);
      expect(
        sessionReady({
          'type': 'word_order',
          'prompt': {'meaning': '  '},
        }),
        isFalse,
      );
    });
  });

  group('what a mismatch proves', () {
    test('the record decides whether the app may judge it', () {
      expect(selfChecked('show_source_order_not_proven_wrong'), isTrue);
      expect(selfChecked('reveal_and_self_check_not_wrong'), isTrue);
      expect(selfChecked(null), isFalse);
      expect(selfChecked('mark_wrong'), isFalse);
    });

    test('not proved wrong is no rating at all, and no score either', () {
      expect(ContentSrs.ratingFromExercise(ExerciseOutcome.notProvenWrong), isNull);
      expect(ContentSrs.ratingFromExercise(ExerciseOutcome.wrong), ReviewRating.again);
      expect(ContentSrs.ratingFromExercise(ExerciseOutcome.correct), ReviewRating.good);
      expect(ExerciseOutcome.notProvenWrong.score, (0, 0));
      expect(ExerciseOutcome.wrong.score, (0, 1));
    });

    test('a mismatch leaves stability, lapses and the log untouched', () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final repo = ContentSrsRepository(db, FixedClock(DateTime(2026, 12, 18, 10)));
      const sentence = ContentRef('de', 'sentences', 'S0001');
      await repo.recordAnswer(sentence, correct: false);
      final before = (await db.select(db.contentReviewStates).get()).single;
      final logsBefore = await db.select(db.contentReviewLogs).get();

      for (var i = 0; i < 9; i++) {
        await repo.recordReview(
          sentence,
          ContentSrs.ratingFromExercise(ExerciseOutcome.notProvenWrong),
        );
      }
      final after = (await db.select(db.contentReviewStates).get()).single;
      // Nine mismatches must not walk an item to the eight-lapse leech line.
      expect(after.lapses, before.lapses);
      expect(after.stability, before.stability);
      expect(after.difficulty, before.difficulty);
      expect(after.dueAt, before.dueAt);
      expect(after.repetitions, before.repetitions);
      expect(await db.select(db.contentReviewLogs).get(), hasLength(logsBefore.length));

      // The learner's own button is the one thing that does schedule it.
      await repo.recordReview(sentence, ContentSrs.ratingFromExercise(ExerciseOutcome.wrong));
      expect(await db.select(db.contentReviewLogs).get(), hasLength(logsBefore.length + 1));
    });

    test('a new item mismatched stays new rather than becoming a lapse', () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final repo = ContentSrsRepository(db, FixedClock(DateTime(2026, 12, 18, 10)));
      await repo.recordReview(
        const ContentRef('ar', 'sentences', 'S0004'),
        ContentSrs.ratingFromExercise(ExerciseOutcome.notProvenWrong),
      );
      expect(await db.select(db.contentReviewStates).get(), isEmpty);
      expect(await db.select(db.contentReviewLogs).get(), isEmpty);
    });
  });

  group('measured dialect families', () {
    Map<String, dynamic> familyEntry(List<String> languages, {int teachable = 3}) => {
      'records': 5,
      'bytes': 1234,
      'raw_bytes': 5678,
      'sha256': 'a' * 64,
      'languages': languages,
      'teachable': teachable,
      'file': 'shared/dialect_x.jsonl.gz',
    };

    ContentManifest manifest() => ContentManifest.parse({
      'schema': 'content-v2',
      'version': 1,
      'min_app_version': 1,
      'shared': {
        'concepts': familyEntry(const []),
        'dialect_compare': {
          // The status the builder wrote while nothing read these files.
          'status': 'packed_not_read_by_current_loader',
          'families': {
            'norwegian': familyEntry(['nb', 'nn']),
            'punjabi': familyEntry(['pa', 'pa-Arab-PK']),
            'broken': {
              'records': 1,
              'languages': ['x', 'y'],
            },
            'lonely': familyEntry(['de']),
          },
        },
      },
      'languages': <String, dynamic>{},
    });

    test('the manifest knows the families the tag never could', () {
      final m = manifest();
      expect(m.dialectFamilies.map((f) => f.name), ['norwegian', 'punjabi']);
      expect(m.familyOf('nn')?.languages, ['nb', 'nn']);
      expect(m.familyOf('pa-Arab-PK')?.fileName, 'dialect_punjabi');
      expect(m.familyOf('de'), isNull);
    });

    test('a manifest built before the families still parses', () {
      final m = ContentManifest.parse({
        'schema': 'content-v2',
        'shared': <String, dynamic>{},
        'languages': <String, dynamic>{},
      });
      expect(m.dialectFamilies, isEmpty);
      expect(m.familyOf('nb'), isNull);
    });

    final portuguese = <Rec>[
      {
        'id': 'S0001',
        'level': 'A1',
        'teachable': true,
        'has_artifact': false,
        'texts': {'pt': 'Eu moro em uma casa pequena.', 'pt_PT': 'Moro numa casa pequena.'},
        'diffs': {
          'pt->pt_PT': [
            {'from': 'Eu moro em uma', 'to': 'Moro numa', 'category': 'lexical'},
            {'from': '.', 'to': '?', 'category': 'punctuation'},
            {'to': 'a', 'category': 'rephrasing'},
          ],
        },
      },
      {
        // The template the checker caught: identical on both sides, so it
        // never appeared in a diff fragment and stayed teachable for a while.
        'id': 'S0002',
        'level': 'A1',
        'teachable': false,
        'has_artifact': true,
        'texts': {
          'pt': 'O senhor/a senhora quer café?',
          'pt_PT': 'O senhor/a senhora quer um café?',
        },
        'diffs': <String, dynamic>{},
      },
      {
        'id': 'S0003',
        'level': 'A2',
        'teachable': true,
        'texts': {'pt': 'Igual.', 'pt_PT': 'Igual.'},
        'diffs': <String, dynamic>{},
      },
    ];

    test('teachable governs, and so does the category of each diff', () {
      final rows = dialectRows(portuguese, 'pt', 'pt_PT');
      expect(rows.map((r) => r.id), ['S0001']);
      expect(rows.single.diffs, hasLength(1));
      expect(rows.single.diffs.single.from, 'Eu moro em uma');
      expect(rows.single.diffsReversed, isFalse);
    });

    test('opening the family from the other side knows which fragment is whose', () {
      final rows = dialectRows(portuguese, 'pt_PT', 'pt');
      expect(rows.single.a, 'Moro numa casa pequena.');
      expect(rows.single.diffsReversed, isTrue);
      expect(rows.single.diffs.single.to, 'Moro numa');
    });

    test('a pair with no measured diffs gets sentences and no chips', () {
      final english = <Rec>[
        {
          'id': 'S0003',
          'level': 'A1',
          'teachable': true,
          'texts': {
            'en': 'We have three rooms in the apartment.',
            'en_GB': 'We have three rooms in the flat.',
            'en_AU': 'We have three rooms in the unit.',
            'en_NZ': 'We have three rooms in the flat.',
          },
          'diffs': {
            'en->en_GB': [
              {'from': 'apartment', 'to': 'flat', 'category': 'lexical'},
            ],
            'en->en_AU': [
              {'from': 'apartment', 'to': 'unit', 'category': 'lexical'},
            ],
          },
        },
      ];
      expect(dialectRows(english, 'en_GB', 'en_AU').single.diffs, isEmpty);
      // Two varieties that agree here are not a difference, whatever a third
      // one does.
      expect(dialectRows(english, 'en_GB', 'en_NZ'), isEmpty);
    });

    test('a Chinese fragment is not presented as a word pair', () {
      final rows = dialectRows(
        [
          {
            'id': 'S0001',
            'level': 'A1',
            'teachable': true,
            'texts': {'zh': '我住在一所小房子里。', 'zh_Hant': '我住在一棟小房子裡。'},
            'diffs': {
              'zh->zh_Hant': [
                {'category': 'script', 'from': '里', 'to': '裡'},
                {'category': 'lexical', 'from': '所', 'to': '棟', 'fragment_not_word_pair': true},
              ],
            },
          },
        ],
        'zh',
        'zh_Hant',
      );
      expect(rows.single.diffs, hasLength(1));
      expect(rows.single.diffs.single.from, '里');
      expect(rows.single.b, '我住在一棟小房子裡。');
    });

    test('Punjabi keeps both scripts whole and claims no alignment', () {
      final rows = dialectRows(
        [
          {
            'id': 'S0001',
            'level': 'B1',
            'teachable': true,
            'texts': {
              'pa': 'ਮੈਂ ਇੱਕ ਛੋਟੇ ਘਰ ਵਿੱਚ ਰਹਿੰਦਾ ਹਾਂ.',
              'pa-Arab-PK': 'میں اک چھوٹے جئے گھر وچ رہندا ہاں۔',
            },
            'diffs': {
              'pa->pa-Arab-PK': [
                {'category': 'script', 'explanation_ar': 'الغورموخية من اليسار'},
              ],
            },
          },
        ],
        'pa',
        'pa-Arab-PK',
      );
      expect(rows.single.diffs.single.hasFragments, isFalse);
      expect(rows.single.diffs.single.explanationAr, isNotNull);
      expect(dialectLevels(rows), ['B1']);
    });
  });
}
