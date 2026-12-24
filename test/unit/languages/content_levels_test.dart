import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:future_os/core/database/app_database.dart';
import 'package:future_os/core/time/clock.dart';
import 'package:future_os/features/languages/application/level_providers.dart';
import 'package:future_os/features/languages/data/content_srs_repository.dart';
import 'package:future_os/features/languages/domain/content_levels.dart';
import 'package:future_os/features/languages/domain/content_manifest.dart';
import 'package:future_os/features/languages/domain/content_srs.dart';
import 'package:future_os/features/languages/domain/record_access.dart';

/// The six browsing levels on the phone: what the manifest carries, how a
/// record finds its level, and the promise that organising content never
/// costs the learner a record or a day of progress.
///
/// The packs themselves are proved where they are built
/// (df_addons/levels/test_pack_acceptance.py, on real German, Arabic and
/// Japanese packs), because a Dart test cannot see a pack. What is here is
/// the app's half, in the same shapes: an alphabet whole in level 1, kanji
/// spread across five, a track spanning levels, an exercise inheriting
/// its sentence, and SRS rows that do not move when a level is chosen.

Rec row(String section, String id, int level, {int unit = 1, int order = 1, String? shelf, String? group}) => {
  'section': section,
  'id': id,
  'level': level,
  'shelf': shelf ?? (level == 6 ? 'library' : 'core'),
  'unit': unit,
  'order': order,
  'basis': 'cefr_authored',
  'group': ?group,
};

const definitions = [
  {'level': 1, 'key': 'foundation', 'ar': 'الأساس', 'en': 'Foundation', 'ar_hint': 'من هنا تبدأ'},
  {'level': 2, 'key': 'building', 'ar': 'البناء', 'en': 'Building'},
  {'level': 3, 'key': 'expanding', 'ar': 'التوسّع', 'en': 'Expanding'},
  {'level': 4, 'key': 'mastery', 'ar': 'الإتقان', 'en': 'Mastery'},
  {'level': 5, 'key': 'advanced', 'ar': 'المتقدّم', 'en': 'Advanced'},
  {'level': 6, 'key': 'library', 'ar': 'المكتبة الموسّعة', 'en': 'Extended library'},
];

void main() {
  group('the manifest', () {
    Map<String, dynamic> manifest({Object? levels = const {'levels': definitions, 'placement_test': null}}) => {
      'schema': 'content-v2',
      'version': 3,
      'levels': levels,
      'languages': {
        'de': {
          'words': {'records': 2, 'bytes': 10, 'raw_bytes': 20, 'sha256': 'a' * 64},
          'levels': {
            'records': 25053,
            'bytes': 223781,
            'raw_bytes': 2400000,
            'sha256': 'b' * 64,
            'explanation_langs': <String>[],
            'placement_test': null,
          },
        },
      },
    };

    test('levels are a file beside the sections, never a section', () {
      final m = ContentManifest.parse(manifest());
      expect(m.hasLevels('de'), isTrue);
      expect(m.levelFiles['de']!.records, 25053);
      expect(m.levelDefinitions, hasLength(6));
      // No row on the language screen, no name to translate 81 ways.
      expect(m.of('de').keys, [ContentSection.words]);
      expect(ContentSection.byId('levels'), isNull);
    });

    test('names come from the manifest, and a hint stays in its language', () {
      final defs = ContentManifest.parse(manifest()).levelDefinitions;
      expect(defs.first.nameFor('ar'), 'الأساس');
      expect(defs.first.nameFor('en'), 'Foundation');
      // The manifest's own fallback is English, with no Arabic hint for
      // another language. The screen reads ARB instead (level_filter_test
      // proves a Japanese chip carries no English name).
      expect(defs.first.nameFor('ja'), 'Foundation');
      expect(defs.first.hintFor('ar'), 'من هنا تبدأ');
      expect(defs.first.hintFor('ja'), isNull);
      expect(defs.last.isLibrary, isTrue);
    });

    test('an older manifest, or half a set of names, means no chips', () {
      expect(ContentManifest.parse(manifest(levels: null)).hasLevels('de'), isFalse);
      expect(
        ContentManifest.parse(manifest(levels: {'levels': definitions.take(5).toList()})).levelDefinitions,
        isEmpty,
      );
      // The content itself is untouched either way.
      expect(ContentManifest.parse(manifest(levels: null)).of('de'), isNotEmpty);
    });

    test('a levels file without a sound checksum is dropped whole', () {
      final j = manifest();
      ((j['languages'] as Map)['de'] as Map)['levels'] = {'records': 1, 'sha256': 'short'};
      expect(ContentManifest.parse(j).levelFiles, isEmpty);
    });
  });

  group('finding a record its level', () {
    final index = LevelIndex.parse([
      row('words', 'W1', 1),
      row('words', 'W2', 6),
      row('words', 'W3', 2, shelf: 'library'), // identical duplicate
      row('sentences', 'S1', 3),
      row('goal_tracks', 'work/m1', 1),
      row('goal_tracks', 'work/m2', 4),
    ]);

    test('the id is the content\'s own, so nothing needs converting', () {
      expect(index.rowsFor('words', {'id': 'W1', 'value': 'Wasser'}).single.level, 1);
      expect(index.rowsFor('words', {'id': 'W9'}), isEmpty);
    });

    test('an identical duplicate keeps its level and sits in the library', () {
      final r = index.rowsFor('words', {'id': 'W3'}).single;
      expect(r.level, 2);
      expect(r.inLibrary, isTrue);
    });

    test('an exercise inherits its sentence, and an orphan claims nothing', () {
      final exercise = {
        'exercise_id': 'E1',
        'srs_ref': {'section': 'sentences', 'item_id': 'S1'},
      };
      expect(index.rowsFor('exercises', exercise).single.level, 3);
      expect(
        index.rowsFor('listening', {
          'item_id': 'L1',
          'srs_ref': {'section': 'sentences', 'item_id': 'gone'},
        }),
        isEmpty,
      );
      expect(index.rowsFor('exercises', {'exercise_id': 'E2'}), isEmpty);
    });

    test('a track browses under every level its modules reach', () {
      final track = {
        'track_id': 'work',
        'modules': [
          {'module_id': 'm1'},
          {'module_id': 'm2'},
        ],
      };
      expect(index.rowsFor('goal_tracks', track).map((r) => r.level), [1, 4]);
    });
  });

  group('browsing a section', () {
    // German words in miniature: every level, the library heaviest, and
    // one record nothing assigned, which the builder's gate says should
    // not ship and the screen must not hide if it ever does.
    final words = [
      for (var level = 1; level <= 6; level++)
        for (var i = 0; i < level; i++) {'id': 'W$level-$i', 'value': 'w$level$i'},
      {'id': 'W-unassigned', 'value': 'neu'},
    ];
    final index = LevelIndex.parse([
      for (var level = 1; level <= 6; level++)
        for (var i = 0; i < level; i++)
          row('words', 'W$level-$i', level, unit: i ~/ 2 + 1, order: i + 1),
    ]);
    LevelBrowse<Rec> browse() => LevelBrowse(words, (r) => index.rowsFor('words', r));

    test('all is everything, and the levels add up to it', () {
      final b = browse();
      expect(b.at(null), hasLength(words.length));
      expect(b.counts.values.fold(0, (a, c) => a + c), words.length - 1);
      expect(
        [for (var l = 1; l <= 6; l++) ...b.at(l)].map((r) => r['id']).toSet(),
        words.map((r) => r['id']).toSet()..remove('W-unassigned'),
      );
      // Nothing is in two levels, so no word is counted twice.
      expect([for (var l = 1; l <= 6; l++) b.at(l).length].fold(0, (a, c) => a + c), 21);
    });

    test('the library is a named level with its own count, not a bin', () {
      expect(browse().counts[6], 6);
      expect(browse().levels, [1, 2, 3, 4, 5, 6]);
    });

    test('a section with nothing at the saved level shows everything', () {
      // Grammar has no level 6. Opening it onto an empty page because
      // words were left in the library would look like lost content, and
      // it must not overwrite the choice on its way past.
      final grammar = LevelBrowse(
        [
          {'card_id': 'G1'},
          {'card_id': 'G2'},
        ],
        (r) => LevelIndex.parse([row('grammar', 'G1', 1), row('grammar', 'G2', 4)]).rowsFor('grammar', r),
      );
      expect(grammar.effective(6), isNull);
      expect(grammar.effective(4), 4);
      expect(grammar.effective(null), isNull);
      expect(grammar.levels, [1, 4], reason: 'no chip for a level with nothing in it');
    });

    test('units keep the level\'s own order and say what they cover', () {
      final units = browse().units(6);
      expect(units.map((u) => u.unit), [1, 2, 3]);
      expect(units.map((u) => (u.from, u.to)), [(1, 2), (3, 4), (5, 6)]);
      expect(units.expand((u) => u.items).length, 6);
    });

    test('derived records get no fabricated units', () {
      // A sentence's unit 3 and a verb's unit 3 are not the same place.
      final mixed = LevelIndex.parse([
        row('sentences', 'S1', 3, unit: 3, order: 700),
        row('verbs', 'V1', 3, unit: 3, order: 150),
      ]);
      final exercises = [
        {
          'exercise_id': 'E1',
          'srs_ref': {'section': 'sentences', 'item_id': 'S1'},
        },
        {
          'exercise_id': 'E2',
          'srs_ref': {'section': 'verbs', 'item_id': 'V1'},
        },
      ];
      final b = LevelBrowse(exercises, (r) => mixed.rowsFor('exercises', r));
      expect(b.units(3), hasLength(1));
      expect(b.units(3).single.unit, 0);
      expect(b.units(3).single.items, hasLength(2));
    });

    test('an alphabet stays whole in level 1, kanji spread over five', () {
      // The shapes the real Arabic and Japanese packs have, measured
      // there: ar letters 50 at level 1 and nothing past it, ja kanji
      // 200/200/100/200/100 across 1-5 with the kana in level 1.
      final ar = LevelIndex.parse([
        for (var i = 0; i < 50; i++) row('letters', 'ar$i', 1, order: i + 1),
      ]);
      final arBrowse = LevelBrowse(
        [for (var i = 0; i < 50; i++) {'id': 'ar$i'}],
        (r) => ar.rowsFor('letters', r),
      );
      expect(arBrowse.levels, [1]);
      expect(arBrowse.at(1), hasLength(50));

      final kanji = {1: 200, 2: 200, 3: 100, 4: 200, 5: 100};
      final ja = LevelIndex.parse([
        for (final e in kanji.entries)
          for (var i = 0; i < e.value; i++)
            row('letters', 'k${e.key}-$i', e.key, order: i + 1, group: 'kanji'),
        for (var i = 0; i < 353; i++) row('letters', 'kana$i', 1, order: i + 1),
      ]);
      final jaBrowse = LevelBrowse(
        [
          for (final e in kanji.entries)
            for (var i = 0; i < e.value; i++) {'id': 'k${e.key}-$i'},
          for (var i = 0; i < 353; i++) {'id': 'kana$i'},
        ],
        (r) => ja.rowsFor('letters', r),
      );
      expect(jaBrowse.counts, {1: 553, 2: 200, 3: 100, 4: 200, 5: 100});
      expect(jaBrowse.at(null), hasLength(1153));
    });
  });

  group('the learner\'s choice and their progress', () {
    late AppDatabase db;
    setUp(() => db = AppDatabase(NativeDatabase.memory()));
    tearDown(() => db.close());

    test('a level is saved per language, and all is the absence of one', () async {
      await db.writeValue(browseLevelKey('de'), '4');
      await db.writeValue(browseLevelKey('ja'), '1');
      expect(await db.readValue(browseLevelKey('de')), '4');
      expect(await db.readValue(browseLevelKey('ar')), isNull);
      await db.deleteValue(browseLevelKey('de'));
      expect(await db.readValue(browseLevelKey('de')), isNull);
      // The daily path's chosen CEFR is a different fact in a different
      // row: studying at A2 and browsing the library are both true.
      expect(browseLevelKey('de'), isNot('learn.path.de'));
    });

    test('SRS progress is the same before and after levels arrive', () async {
      final clock = FixedClock(DateTime(2026, 12, 18, 10));
      final repo = ContentSrsRepository(db, clock);
      const sentence = ContentRef('de', 'sentences', 'S0014');
      const cell = ContentRef('de', 'verbs', 'V0005', 'present|1sg');
      await repo.recordAnswer(sentence, correct: true);
      clock.advance(const Duration(minutes: 10));
      await repo.recordAnswer(sentence, correct: true);
      await repo.recordAnswer(cell, correct: false);
      final before = await db.select(db.contentReviewStates).get();
      final logsBefore = await db.select(db.contentReviewLogs).get();

      // Everything levels do to a phone: an index in memory, a saved
      // choice, and browsing at every level including the library.
      final index = LevelIndex.parse([
        row('sentences', 'S0014', 2),
        row('verbs', 'V0005', 5),
        row('words', 'W1', 6),
      ]);
      await db.writeValue(browseLevelKey('de'), '6');
      final browse = LevelBrowse(
        [
          {'sentence_id': 'S0014', 'text': 'Ich komme.'},
        ],
        (r) => index.rowsFor('sentences', r),
      );
      for (var level = 1; level <= 6; level++) {
        browse.at(level);
        browse.units(level);
      }
      await db.deleteValue(browseLevelKey('de'));

      final after = await db.select(db.contentReviewStates).get();
      expect(after, hasLength(before.length));
      expect(
        after.map((s) => (s.language, s.section, s.itemId, s.facet, s.dueAt, s.intervalDays, s.state)).toList(),
        before.map((s) => (s.language, s.section, s.itemId, s.facet, s.dueAt, s.intervalDays, s.state)).toList(),
      );
      expect(await db.select(db.contentReviewLogs).get(), hasLength(logsBefore.length));
      // And the schedule still answers to the same ids.
      expect((await repo.watchStates('de').first).map((s) => s.ref), containsAll([sentence, cell]));
    });
  });
}
