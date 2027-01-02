import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:future_os/core/database/app_database.dart';
import 'package:future_os/core/files/zip_reader.dart';
import 'package:future_os/core/transfer/transfer_model.dart';
import 'package:future_os/features/flashcards/data/anki_package.dart';
import 'package:future_os/features/flashcards/data/card_file_import.dart';
import 'package:future_os/features/flashcards/data/flashcards_repository.dart';
import 'package:future_os/features/flashcards/data/learned_cards_export.dart';
import 'package:future_os/features/flashcards/domain/card_extras.dart';
import 'package:future_os/features/flashcards/domain/card_import.dart';
import 'package:future_os/features/flashcards/domain/learned_export.dart';
import 'package:sqlite3/sqlite3.dart';

import '../../helpers.dart';

const _labels = WorkbookLabels(
  summary: '2 of 3 cards learned',
  practice: 'Practice',
  answers: 'Answers',
  example: 'Example',
  explanation: 'Explanation',
  notes: 'Notes',
);

const _cards = [
  LearnedCard(
    id: 'card-1',
    front: 'كتاب',
    back: 'book',
    example: 'هذا كتاب جديد',
    tags: ['noun', 'home'],
    repetitions: 5,
    lapses: 1,
    intervalDays: 12,
    ease: 2400,
    stability: 11.5,
    difficulty: 5.2,
  ),
  LearnedCard(
    id: 'card-2',
    front: 'a < b & c',
    back: 'line one\nline two',
    state: 'learning',
    repetitions: 1,
    suspended: true,
  ),
];

void main() {
  late TestEnv env;
  late Directory temp;
  setUp(() {
    env = TestEnv();
    temp = Directory.systemTemp.createTempSync('learned_export');
  });
  tearDown(() async {
    await env.dispose();
    temp.deleteSync(recursive: true);
  });

  test('only studied cards are learned; added and deleted cards are not', () async {
    final repo = FlashcardsRepository(env.db, env.clock);
    final deck = await repo.createDeck('D', color: 1);
    await repo.addCard(deck, 'new', '1');
    final studied = await repo.addCard(deck, 'studied', '2');
    final gone = await repo.addCard(deck, 'gone', '3');
    await (env.db.update(env.db.flashcards)..where((c) => c.id.equals(studied))).write(
      FlashcardsCompanion(
        state: const Value('review'),
        repetitions: const Value(3),
        intervalDays: const Value(9),
        extra: Value(const CardExtras({CardField.example: 'an example'}).encode()),
        tags: const Value('noun, home'),
      ),
    );
    await (env.db.update(env.db.flashcards)..where((c) => c.id.equals(gone))).write(
      FlashcardsCompanion(
        state: const Value('review'),
        repetitions: const Value(2),
        deletedAt: Value(DateTime(2026, 11, 16)),
      ),
    );
    final learned = await LearnedCardsExport(env.db).load(deck);
    expect(learned.total, 2);
    expect(learned.cards.map((c) => c.front), ['studied']);
    expect(learned.cards.single.example, 'an example');
    expect(learned.cards.single.tags, ['noun', 'home']);
    expect(learned.cards.single.intervalDays, 9);
  });

  test('workbook practice hides answers; the key shows them with extras', () {
    final doc = learnedWorkbookDoc(
      deckName: 'Deck',
      cards: _cards,
      labels: _labels,
      rtl: true,
    );
    expect(doc.rtl, isTrue);
    final texts = [for (final b in doc.blocks) b.text];
    final answersAt = texts.indexOf('Answers');
    expect(answersAt, greaterThan(0));
    final practice = texts.sublist(0, answersAt).join('\n');
    expect(practice, contains('كتاب'));
    expect(practice, isNot(contains('book')));
    expect(practice, contains('______________________________'));
    final key = texts.sublist(answersAt).join('\n');
    expect(key, contains('كتاب — book'));
    expect(key, contains('Example: هذا كتاب جديد'));
    expect(doc.blocks.first.kind, DocBlockKind.title);
  });

  test('anki package: schema, notes, schedule and stable identity', () async {
    final now = DateTime(2026, 12, 28, 22);
    Future<Uint8List> build() => buildAnkiPackage(
      deckName: 'My deck',
      cards: [
        _cards.first.copyDue(now.add(const Duration(days: 12))),
        _cards.last.copyDue(now.add(const Duration(hours: 3))),
      ],
      fieldNames: const ['Front', 'Back', 'Example', 'Explanation', 'Notes'],
      temp: temp,
      now: now,
    );
    final bytes = await build();
    final zip = ZipReader.open(bytes)!;
    expect(zip.has('collection.anki2'), isTrue);
    expect(utf8.decode(zip.read('media')!), '{}');

    final dbFile = File('${temp.path}/collection.anki2')
      ..writeAsBytesSync(zip.read('collection.anki2')!);
    final db = sqlite3.open(dbFile.path, mode: OpenMode.readOnly);
    try {
      final col = db.select('SELECT ver, models, decks FROM col').single;
      expect(col['ver'], 11);
      final models = jsonDecode(col['models'] as String) as Map<String, dynamic>;
      final model = models.values.single as Map<String, dynamic>;
      expect((model['flds'] as List).length, 5);
      final tmpl = (model['tmpls'] as List).single as Map<String, dynamic>;
      expect(tmpl['qfmt'], '{{Front}}');
      final decks = jsonDecode(col['decks'] as String) as Map<String, dynamic>;
      expect(decks.values.map((d) => (d as Map)['name']), contains('My deck'));

      final notes = db.select('SELECT guid, tags, flds, csum FROM notes ORDER BY id');
      expect(notes, hasLength(2));
      expect(notes.first['tags'], ' noun home ');
      expect((notes.first['flds'] as String).split('\u001f').take(3), [
        'كتاب',
        'book',
        'هذا كتاب جديد',
      ]);
      expect(notes.last['flds'], contains('a &lt; b &amp; c'));
      expect(notes.last['flds'], contains('line one<br>line two'));
      expect(notes.first['csum'], isNot(0));

      final cards = db.select(
        'SELECT type, queue, due, ivl, factor, reps, lapses, data FROM cards ORDER BY id',
      );
      expect(cards.first['type'], 2); // review
      expect(cards.first['queue'], 2);
      expect(cards.first['due'], 12); // days from collection creation
      expect(cards.first['ivl'], 12);
      expect(cards.first['factor'], 2400);
      expect(cards.first['reps'], 5);
      expect(jsonDecode(cards.first['data'] as String), {'s': 11.5, 'd': 5.2});
      expect(cards.last['type'], 1); // learning
      expect(cards.last['queue'], -1); // suspended stays suspended
      expect(
        cards.last['due'],
        now.add(const Duration(hours: 3)).millisecondsSinceEpoch ~/ 1000,
      );
      final guid = notes.first['guid'];
      db.close();

      // Same cards exported again keep the same note identity.
      final again = ZipReader.open(await build())!;
      final againFile = File('${temp.path}/again.anki2')
        ..writeAsBytesSync(again.read('collection.anki2')!);
      final againDb = sqlite3.open(againFile.path, mode: OpenMode.readOnly);
      try {
        expect(againDb.select('SELECT guid FROM notes ORDER BY id').first['guid'], guid);
      } finally {
        againDb.close();
      }
    } finally {
      try {
        db.close();
      } on Object {
        // Already closed above before the re-export check.
      }
    }

    // The app's own Anki import reads the package back.
    final text = await CardFileImport.toText(bytes, temp: temp);
    final rows = CardImportParser.rows(text, ',');
    expect(rows[1].take(2), ['كتاب', 'book']);
    expect(rows[2].take(2), ['a < b & c', 'line one\nline two']);
  });
}

extension on LearnedCard {
  LearnedCard copyDue(DateTime due) => LearnedCard(
    id: id,
    front: front,
    back: back,
    example: example,
    explanation: explanation,
    notes: notes,
    tags: tags,
    state: state,
    repetitions: repetitions,
    lapses: lapses,
    intervalDays: intervalDays,
    ease: ease,
    dueAt: due,
    suspended: suspended,
    stability: stability,
    difficulty: difficulty,
  );
}
