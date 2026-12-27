import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:future_os/core/database/app_database.dart';
import 'package:future_os/core/time/clock.dart';
import 'package:future_os/features/flashcards/domain/card_extras.dart';
import 'package:future_os/features/languages/data/learning_repository.dart';
import 'package:future_os/features/languages/domain/content_manifest.dart';
import 'package:future_os/features/languages/domain/content_records.dart';

/// Identity, which is the whole reason schema v13 exists.
void main() {
  late AppDatabase db;
  late LearningRepository repo;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repo = LearningRepository(db, FixedClock(DateTime.utc(2026, 12, 18)));
  });
  tearDown(() => db.close());

  Future<String> deck({String back = 'ar', String backTag = 'ar'}) => repo.deckFor(
    contentCode: 'de',
    section: ContentSection.words,
    backCode: back,
    name: 'Deutsch · Words',
    frontTag: 'de',
    backTag: backTag,
    color: 1,
  );

  test('adding the same word twice makes one card', () async {
    final id = await deck();
    final key = contentKey(
      contentCode: 'de',
      sectionId: 'words',
      itemId: 'W00001',
      backCode: 'ar',
    );
    final first = await repo.addToStudy(
      deckId: id,
      key: key,
      front: 'tschüss',
      back: 'إلى اللقاء',
      contentVersion: 3,
    );
    final again = await repo.addToStudy(
      deckId: id,
      key: key,
      front: 'tschüss',
      back: 'إلى اللقاء',
      contentVersion: 4,
    );
    expect(first.created, isTrue);
    expect(again.created, isFalse);
    expect(again.cardId, first.cardId);
    expect(await db.select(db.flashcards).get(), hasLength(1));
  });

  test('the same word in two meaning languages is two cards by right', () async {
    for (final (back, tag, meaning) in [('ar', 'ar', 'إلى اللقاء'), ('en', 'en', 'bye')]) {
      await repo.addToStudy(
        deckId: await deck(back: back, backTag: tag),
        key: contentKey(
          contentCode: 'de',
          sectionId: 'words',
          itemId: 'W00001',
          backCode: back,
        ),
        front: 'tschüss',
        back: meaning,
        contentVersion: 3,
      );
    }
    expect(await db.select(db.flashcards).get(), hasLength(2));
    expect(await db.select(db.decks).get(), hasLength(2));
  });

  test('two meanings of one front no longer merge into one card', () async {
    // The old import deduplicated on the front text, so a deck could hold
    // only one "die Bank" however many concepts it came from.
    final id = await deck();
    for (final (item, meaning) in [('W1', 'مقعد'), ('W2', 'مصرف')]) {
      await repo.addToStudy(
        deckId: id,
        key: contentKey(contentCode: 'de', sectionId: 'words', itemId: item, backCode: 'ar'),
        front: 'die Bank',
        back: meaning,
        contentVersion: 3,
      );
    }
    expect(await db.select(db.flashcards).get(), hasLength(2));
  });

  test('renaming the deck does not break topping it up', () async {
    final id = await deck();
    await (db.update(db.decks)..where((d) => d.id.equals(id))).write(
      const DecksCompanion(name: Value('كلماتي')),
    );
    expect(await deck(), id);
    expect((await db.select(db.decks).getSingle()).name, 'كلماتي');
  });

  test('a deleted card stays deleted', () async {
    final id = await deck();
    final key = contentKey(
      contentCode: 'de',
      sectionId: 'words',
      itemId: 'W9',
      backCode: 'ar',
    );
    final card = await repo.addToStudy(
      deckId: id,
      key: key,
      front: 'x',
      back: 'y',
      contentVersion: 1,
    );
    await (db.update(db.flashcards)..where((c) => c.id.equals(card.cardId))).write(
      FlashcardsCompanion(deletedAt: Value(DateTime.utc(2026, 12, 18))),
    );
    final again = await repo.addToStudy(
      deckId: id,
      key: key,
      front: 'x',
      back: 'y',
      contentVersion: 1,
    );
    expect(again.created, isFalse);
    expect((await db.select(db.flashcards).getSingle()).deletedAt, isNotNull);
  });

  test('progress keeps the better score and never un-finishes', () async {
    Future<void> record(String state, int correct, int total) => repo.record(
      contentCode: 'pa-Arab-PK',
      section: ContentSection.gradedTexts,
      itemId: 'T1',
      state: state,
      correct: correct,
      total: total,
    );
    await record('done', 5, 6);
    await record('opened', 0, 0);
    await record('done', 2, 6);
    final row = await db.select(db.learningProgress).getSingle();
    expect(row.state, 'done');
    expect(row.correct, 5);
    expect(await repo.watchDoneCounts('pa-Arab-PK').first, {'graded_texts': 1});
  });

  test('a word added to study carries its concept key for its picture', () async {
    final id = await deck();
    final key = contentKey(
      contentCode: 'de',
      sectionId: 'words',
      itemId: 'W00375',
      backCode: 'ar',
    );
    await repo.addToStudy(
      deckId: id,
      key: key,
      front: 'Wasserkocher',
      back: 'غلاية',
      contentVersion: 3,
      conceptKey: 'home.appliances.kettle',
    );
    var card = await db.select(db.flashcards).getSingle();
    expect(CardExtras.decode(card.extra).conceptKey, 'home.appliances.kettle');

    // A card added before the key was carried gets it on the next add,
    // and a malformed key is never stored.
    final key2 = contentKey(
      contentCode: 'de',
      sectionId: 'words',
      itemId: 'W00409',
      backCode: 'ar',
    );
    await repo.addToStudy(
      deckId: id,
      key: key2,
      front: 'Spiegel',
      back: 'مرآة',
      contentVersion: 3,
    );
    await repo.addToStudy(
      deckId: id,
      key: key2,
      front: 'Spiegel',
      back: 'مرآة',
      contentVersion: 3,
      conceptKey: 'home.bathroom.mirror',
    );
    card = await (db.select(db.flashcards)..where((c) => c.contentKey.equals(key2))).getSingle();
    expect(CardExtras.decode(card.extra).conceptKey, 'home.bathroom.mirror');

    await repo.addToStudy(
      deckId: id,
      key: contentKey(contentCode: 'de', sectionId: 'words', itemId: 'W9', backCode: 'ar'),
      front: 'x',
      back: 'y',
      contentVersion: 3,
      conceptKey: 'not a key!',
    );
    final bad = await (db.select(db.flashcards)
          ..where((c) => c.front.equals('x')))
        .getSingle();
    expect(CardExtras.decode(bad.extra).conceptKey, isNull);
  });

  test('a content key says where a card came from', () {
    final key = contentKey(
      contentCode: 'pa-Arab-PK',
      sectionId: 'sentences',
      itemId: 'S0001',
      backCode: 'ar',
    );
    expect(parseContentKey(key)?.language, 'pa-Arab-PK');
    expect(parseContentKey(''), isNull);
    expect(
      parseContentKey(contentDeckKey(contentCode: 'de', sectionId: 'words', backCode: 'ar')),
      isNull,
    );
  });
}
