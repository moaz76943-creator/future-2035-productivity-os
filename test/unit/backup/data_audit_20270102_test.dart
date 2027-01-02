import 'dart:convert';
import 'dart:io' show gzip;
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:future_os/core/backup/backup_service.dart';
import 'package:future_os/features/languages/domain/record_access.dart';
import 'package:future_os/features/languages/domain/story_links.dart';

import '../../helpers.dart';

/// Data / migration / FSRS / story-links audit, 2027-01-02.
///
/// The negative cases are the point. A backup whose rows carry a string
/// where a count belongs, an FSRS difficulty outside 1..10, a state the
/// scheduler would read as a new card, a missing required column, a null
/// primary key, a duplicated key or an orphaned foreign key used to be
/// stored raw, or to fail halfway through the restore with a raw database
/// error. Every one of them must now be refused as corrupted with the
/// data already on the phone untouched. Story links get the mirror
/// treatment: a padded target word, a gloss in the other language and a
/// duplicated pack record are evidence, not ambiguity.
void main() {
  final now = DateTime.utc(2026, 11).toIso8601String();

  Uint8List plainBackup(Map<String, Object?> tables) {
    final header = utf8.encode(
      jsonEncode({
        'format': 'future-os-backup',
        'version': BackupService.formatVersion,
        'createdAt': now,
        'schemaVersion': 14,
        'cipher': {'alg': 'none'},
      }),
    );
    final body = gzip.encode(
      utf8.encode(jsonEncode({'app': 'future-os', 'schemaVersion': 14, 'tables': tables})),
    );
    return Uint8List.fromList([
      ...BackupService.magic,
      (header.length >> 24) & 0xff,
      (header.length >> 16) & 0xff,
      (header.length >> 8) & 0xff,
      header.length & 0xff,
      ...header,
      ...body,
    ]);
  }

  Map<String, Object?> deckAndCard(Map<String, Object?> card) => {
    'decks': [
      {'id': 'd1', 'name': 'Deck', 'color': 1, 'created_at': now, 'updated_at': now},
    ],
    'flashcards': [card],
  };

  Map<String, Object?> cardRow([Map<String, Object?> over = const {}]) => {
    'id': 'c1',
    'deck_id': 'd1',
    'front': 'hola',
    'back': 'hello',
    'created_at': now,
    'updated_at': now,
    ...over,
  };

  Future<void> expectCorrupted(
    TestEnv env,
    Map<String, Object?> present,
  ) async {
    final tables = <String, Object?>{
      for (final t in env.db.allTables) t.actualTableName: <Object?>[],
      ...present,
    };
    await expectLater(
      BackupService(env.db).restore(plainBackup(tables), ''),
      throwsA(
        isA<BackupException>().having((e) => e.error, 'error', BackupError.corrupted),
      ),
    );
    // Nothing was replaced: the refusal happens before the wipe, or the
    // transaction rolls the wipe back.
    expect(await env.db.select(env.db.flashcards).get(), isEmpty);
    expect(await env.db.select(env.db.decks).get(), isEmpty);
    expect(await env.db.select(env.db.tasks).get(), isEmpty);
  }

  group('backup row validation', () {
    test('a well-formed card row still restores', () async {
      final env = TestEnv();
      addTearDown(env.dispose);
      final tables = <String, Object?>{
        for (final t in env.db.allTables) t.actualTableName: <Object?>[],
        ...deckAndCard(cardRow({'state': 'review', 'stability': 4.5, 'difficulty': 5.0})),
      };
      expect(await BackupService(env.db).restore(plainBackup(tables), ''), 2);
      final card = await env.db.select(env.db.flashcards).getSingle();
      expect(card.front, 'hola');
      expect(card.difficulty, 5.0);
    });

    test('wrong-typed, out-of-range and unknown-state FSRS rows are refused', () async {
      final env = TestEnv();
      addTearDown(env.dispose);
      await expectCorrupted(env, deckAndCard(cardRow({'repetitions': '7'})));
      await expectCorrupted(env, deckAndCard(cardRow({'difficulty': 999})));
      await expectCorrupted(env, deckAndCard(cardRow({'difficulty': 0.5})));
      await expectCorrupted(env, deckAndCard(cardRow({'stability': -1})));
      await expectCorrupted(env, deckAndCard(cardRow({'lapses': -2})));
      await expectCorrupted(env, deckAndCard(cardRow({'state': 'bogus'})));
      await expectCorrupted(env, deckAndCard(cardRow({'front': 42})));
      await expectCorrupted(env, deckAndCard(cardRow({'due_at': 'not a date'})));
    });

    test('missing required columns and null keys are refused', () async {
      final env = TestEnv();
      addTearDown(env.dispose);
      final noFront = cardRow()..remove('front');
      await expectCorrupted(env, deckAndCard(noFront));
      await expectCorrupted(env, deckAndCard(cardRow({'id': null})));
      await expectCorrupted(env, deckAndCard(cardRow({'deck_id': null})));
    });

    test('duplicate keys and orphaned foreign keys are corrupted, not raw errors', () async {
      final env = TestEnv();
      addTearDown(env.dispose);
      Map<String, Object?> task(String id) => {
        'id': id,
        'title': 't',
        'created_at': now,
        'updated_at': now,
      };
      await expectCorrupted(env, {
        'tasks': [task('t1'), task('t1')],
      });
      await expectCorrupted(env, deckAndCard(cardRow({'deck_id': 'missing'})));
      // A CHECK constraint the row validation cannot see (priority 0..4).
      await expectCorrupted(env, {
        'tasks': [
          {...task('t1'), 'priority': 99},
        ],
      });
    });
  });

  group('story links', () {
    final words = <Rec>[
      {'id': 'W2', 'value': 'bank'},
      {'id': 'W3', 'value': 'bank'},
      {'id': 'W1', 'value': 'retreat'},
      // The same record repeated by the pack: one candidate, not two.
      {'id': 'W1', 'value': 'retreat'},
    ];
    final glossAr = <Rec>[
      {'id': 'W2', 'value': 'ضفة'},
      {'id': 'W3', 'value': 'مصرف'},
    ];
    final glossEn = <Rec>[
      {'id': 'W2', 'value': 'river bank'},
      {'id': 'W3', 'value': 'bank building'},
    ];
    final verbs = <Rec>[
      {'verb_id': 'V1', 'base_form': 'retreat', 'concept_ids': ['W1', 'W1']},
      {'verb_id': 'V1', 'base_form': 'retreat', 'concept_ids': ['W1']},
    ];

    StoryLinks resolve(List<Rec> targets, {bool ar = true}) => resolveStoryLinks(
      {'target_words': targets},
      backCode: 'ar',
      words: words,
      glossWords: {if (ar) 'ar': glossAr, 'en': glossEn},
      verbIndex: verbs,
    );

    test('a padded target word keeps its gloss evidence', () {
      final links = resolve([
        {'word': '  bank  ', 'meaning_ar': 'مصرف'},
      ]);
      expect(links.words.single.conceptId, 'W3');
    });

    test('the other gloss language resolves when the first cannot', () {
      // Arabic gloss matches nothing; the English one singles out W3.
      final links = resolve([
        {'word': 'bank', 'meaning_ar': 'شاطئ', 'meaning_en': 'bank building'},
      ]);
      expect(links.words.single.conceptId, 'W3');
      // No Arabic section on the phone at all: English still counts.
      final noAr = resolve([
        {'word': 'bank', 'meaning_ar': 'مصرف', 'meaning_en': 'river bank'},
      ], ar: false);
      expect(noAr.words.single.conceptId, 'W2');
    });

    test('duplicated records are one candidate, not an ambiguity', () {
      final links = resolve([
        {'word': 'retreat', 'meaning_ar': 'يتراجع'},
      ]);
      expect(links.words.single.conceptId, 'W1');
      expect(links.words.single.verbId, 'V1');
      expect(links.verbs, hasLength(1));
    });

    test('an empty gloss proves nothing', () {
      final links = resolve([
        {'word': 'bank', 'meaning_ar': '  ', 'meaning_en': ''},
      ]);
      expect(links.words.single.conceptId, isNull);
    });
  });
}
