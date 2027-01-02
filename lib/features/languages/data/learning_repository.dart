import 'dart:convert';

import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../../../core/ids.dart';
import '../../../core/time/clock.dart';
import '../../flashcards/domain/card_extras.dart';
import '../domain/content_manifest.dart';
import '../domain/content_records.dart';

/// The bridge between read-only content files and the learner's own rows.
///
/// "Add to study" makes one ordinary flashcard, so FSRS, the games, the
/// statistics and the backup all work on it without knowing content exists.
/// The card is a snapshot: a later content version never rewrites what a
/// person is studying, and the content key only remembers where it came
/// from. Progress that is not a card — a text read, a dialogue finished —
/// goes to `learning_progress` under the item's own id.
class LearningRepository {
  LearningRepository(this._db, this._clock);

  final AppDatabase _db;
  final Clock _clock;

  /// Content keys already in study for one language and section, live, so a
  /// list can tick what the learner has taken without a query per row.
  Stream<Set<String>> watchInStudy(String contentCode, ContentSection section) {
    final prefix = 'v2:$contentCode:${section.id}:';
    final q = _db.selectOnly(_db.flashcards)
      ..addColumns([_db.flashcards.contentKey])
      // A range, not LIKE: content codes carry underscores (en_GB), and an
      // underscore in a LIKE pattern matches any character at all.
      ..where(
        _db.flashcards.deletedAt.isNull() &
            _db.flashcards.contentKey.isBiggerOrEqualValue(prefix) &
            _db.flashcards.contentKey.isSmallerThanValue('$prefix\u{10FFFF}'),
      );
    return q.watch().map(
      (rows) => {for (final r in rows) r.read(_db.flashcards.contentKey)!},
    );
  }

  /// The deck the app keeps for this language, section and meaning language,
  /// made on first use. Found by its content key and never by name, so a
  /// learner who renames it does not get a second copy next time.
  ///
  /// A deck in the trash is restored rather than duplicated: its cards and
  /// their review history are still there, and that history is the point.
  Future<String> deckFor({
    required String contentCode,
    required ContentSection section,
    required String backCode,
    required String name,
    required String frontTag,
    required String backTag,
    required int color,
  }) =>
      // Read-then-write in one transaction: a double tap, or two sections
      // opening at once, used to create two decks with one content key.
      // A unique index would be stricter and worse — restore would fail
      // hard on a backup that already holds a duplicate.
      _db.transaction(() async {
    final key = contentDeckKey(
      contentCode: contentCode,
      sectionId: section.id,
      backCode: backCode,
    );
    final existing =
        await (_db.select(_db.decks)
              ..where((d) => d.contentKey.equals(key))
              ..limit(1))
            .getSingleOrNull();
    if (existing != null) {
      if (existing.deletedAt != null) {
        await (_db.update(_db.decks)..where((d) => d.id.equals(existing.id))).write(
          DecksCompanion(deletedAt: const Value(null), updatedAt: Value(_clock.nowUtc())),
        );
      }
      return existing.id;
    }
    final id = newId();
    final now = _clock.nowUtc();
    await _db
        .into(_db.decks)
        .insert(
          DecksCompanion.insert(
            id: id,
            // The name is only the first one. It belongs to the learner
            // from here on, which is why nothing looks the deck up by it.
            name: name.runes.length > 200
                ? String.fromCharCodes(name.runes.take(200))
                : name,
            color: color,
            // Explicit speech languages, always. Left empty, the script
            // guesser reads Shahmukhi as Arabic and Tajik as Russian.
            frontLang: Value(frontTag),
            backLang: Value(backTag),
            contentKey: Value(key),
            createdAt: now,
            updatedAt: now,
          ),
        );
    return id;
      });

  /// Adds one item to study, or returns the card that is already there.
  ///
  /// A card the learner deleted stays deleted and this reports it as
  /// present: pressing a button in a list should not quietly undo a
  /// decision they made in their deck. Restoring is one tap in the trash.
  Future<({String cardId, bool created})> addToStudy({
    required String deckId,
    required String key,
    required String front,
    required String back,
    required int contentVersion,
    String tags = '',
    String? conceptKey,
  }) {
    if (front.trim().isEmpty || back.trim().isEmpty) {
      throw ArgumentError('front/back');
    }
    // The concept key rides on the card so review can show the concept's
    // own picture; checked here so a malformed key never reaches storage.
    final checkedKey = CardExtras.checkedConceptKey(conceptKey);
    return _db.transaction(() async {
    final existing =
        await (_db.select(_db.flashcards)
              ..where((c) => c.contentKey.equals(key))
              ..limit(1))
            .getSingleOrNull();
    if (existing != null) {
      // A card added before its concept key was carried gets it now,
      // without touching anything the learner wrote on the card.
      final extras = CardExtras.decode(existing.extra);
      if (checkedKey != null && extras.conceptKey == null) {
        await (_db.update(_db.flashcards)..where((c) => c.id.equals(existing.id))).write(
          FlashcardsCompanion(
            extra: Value(CardExtras(extras.values, checkedKey).encode()),
            updatedAt: Value(_clock.nowUtc()),
          ),
        );
      }
      return (cardId: existing.id, created: false);
    }
    final id = newId();
    final now = _clock.nowUtc();
    await _db
        .into(_db.flashcards)
        .insert(
          FlashcardsCompanion.insert(
            id: id,
            deckId: deckId,
            front: front.trim(),
            back: back.trim(),
            tags: Value(tags.trim()),
            extra: Value(CardExtras(const {}, checkedKey).encode()),
            contentKey: Value(key),
            contentVersion: Value(contentVersion > 0 ? contentVersion : 0),
            createdAt: now,
            updatedAt: now,
          ),
        );
    return (cardId: id, created: true);
    });
  }

  /// Progress rows of one section, live, by item id.
  Stream<Map<String, LearningProgressRow>> watchProgress(
    String contentCode,
    ContentSection section,
  ) =>
      (_db.select(_db.learningProgress)
            ..where((p) => p.language.equals(contentCode) & p.section.equals(section.id)))
          .watch()
          .map((rows) => {for (final r in rows) r.itemId: r});

  /// How many items of each section are done, for the language screen.
  Stream<Map<String, int>> watchDoneCounts(String contentCode) {
    final count = _db.learningProgress.itemId.count();
    final q = _db.selectOnly(_db.learningProgress)
      ..addColumns([_db.learningProgress.section, count])
      ..where(
        _db.learningProgress.language.equals(contentCode) &
            _db.learningProgress.state.equals('done'),
      )
      ..groupBy([_db.learningProgress.section]);
    return q.watch().map(
      (rows) => {for (final r in rows) r.read(_db.learningProgress.section)!: r.read(count)!},
    );
  }

  /// Records what the learner did with one item. A later visit updates the
  /// same row, and finishing something twice keeps the better score: the
  /// row says what they can do, not what their last tired evening looked
  /// like.
  Future<void> record({
    required String contentCode,
    required ContentSection section,
    required String itemId,
    required String state,
    int correct = 0,
    int total = 0,
    Map<String, Object?> data = const {},
    int contentVersion = 0,
  }) =>
      // Transactional for the same reason as the card: two concurrent
      // records used to race, and the loser could overwrite the better
      // score the winner had just kept.
      _db.transaction(
        () => recordWithinTransaction(
          contentCode: contentCode,
          section: section,
          itemId: itemId,
          state: state,
          correct: correct,
          total: total,
          data: data,
          contentVersion: contentVersion,
        ),
      );

  /// [record] without its own transaction, for a caller that already
  /// holds one. A graded attempt writes progress and schedule together
  /// (learning_attempt_repository.dart), and whether Drift tolerates a
  /// transaction inside a transaction is not something a learner's
  /// answer should be the experiment for, so the inner write stands
  /// apart and each door wraps it exactly once.
  Future<void> recordWithinTransaction({
    required String contentCode,
    required ContentSection section,
    required String itemId,
    required String state,
    int correct = 0,
    int total = 0,
    Map<String, Object?> data = const {},
    int contentVersion = 0,
  }) async {
    final old =
        await (_db.select(_db.learningProgress)
              ..where(
                (p) =>
                    p.language.equals(contentCode) &
                    p.section.equals(section.id) &
                    p.itemId.equals(itemId),
              ))
            .getSingleOrNull();
    final keepOldScore = old != null && total > 0 && old.total == total && old.correct > correct;
    await _db
        .into(_db.learningProgress)
        .insertOnConflictUpdate(
          LearningProgressCompanion.insert(
            language: contentCode,
            section: section.id,
            itemId: itemId,
            state: Value(old?.state == 'done' && state == 'opened' ? 'done' : state),
            correct: Value(keepOldScore ? old.correct : (total > 0 ? correct : old?.correct ?? 0)),
            total: Value(total > 0 ? total : old?.total ?? 0),
            data: Value(data.isEmpty ? old?.data ?? '{}' : jsonEncode(data)),
            contentVersion: Value(contentVersion),
            updatedAt: _clock.nowUtc(),
          ),
        );
  }
}
