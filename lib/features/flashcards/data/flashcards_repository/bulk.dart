part of '../flashcards_repository.dart';

extension FlashcardsBulk on FlashcardsRepository {
  Future<void> setSuspended(String cardId, bool suspended) =>
      (_db.update(_db.flashcards)..where((c) => c.id.equals(cardId))).write(
        FlashcardsCompanion(suspended: Value(suspended), updatedAt: Value(_clock.nowUtc())),
      );

  Future<void> setDeckLanguages(String deckId, {required String front, required String back}) =>
      (_db.update(_db.decks)..where((d) => d.id.equals(deckId))).write(
        DecksCompanion(
          frontLang: Value(front),
          backLang: Value(back),
          updatedAt: Value(_clock.nowUtc()),
        ),
      );

  /// Saves a new hand-made order. [ordered] is the whole deck in its new order;
  /// the old position values are reused in sorted order so cards added later
  /// (which sort by creation time) still land at the end.
  Future<void> setCardOrder(List<CardRow> ordered, List<int> keys) => _db.batch((b) {
    for (var i = 0; i < ordered.length; i++) {
      b.update(
        _db.flashcards,
        FlashcardsCompanion(position: Value(keys[i])),
        where: (c) => c.id.equals(ordered[i].id),
      );
    }
  });

  // ---- organisation --------------------------------------------------------

  Future<void> setFavorite(Iterable<String> ids, bool favorite) =>
      (_db.update(_db.flashcards)..where((c) => c.id.isIn(ids))).write(
        FlashcardsCompanion(favorite: Value(favorite), updatedAt: Value(_clock.nowUtc())),
      );

  Future<void> setSuspendedMany(Iterable<String> ids, bool suspended) =>
      (_db.update(_db.flashcards)..where((c) => c.id.isIn(ids))).write(
        FlashcardsCompanion(suspended: Value(suspended), updatedAt: Value(_clock.nowUtc())),
      );

  Future<void> deleteCards(Iterable<String> ids) =>
      (_db.update(_db.flashcards)..where((c) => c.id.isIn(ids))).write(
        FlashcardsCompanion(deletedAt: Value(_clock.nowUtc()), updatedAt: Value(_clock.nowUtc())),
      );

  Future<void> restoreCards(Iterable<String> ids) =>
      (_db.update(_db.flashcards)..where((c) => c.id.isIn(ids))).write(
        FlashcardsCompanion(deletedAt: const Value(null), updatedAt: Value(_clock.nowUtc())),
      );

  /// Moves cards (with their schedule and history) to another deck.
  Future<void> moveCards(Iterable<String> ids, String toDeckId) =>
      (_db.update(_db.flashcards)..where((c) => c.id.isIn(ids))).write(
        FlashcardsCompanion(deckId: Value(toDeckId), updatedAt: Value(_clock.nowUtc())),
      );

  /// Puts the cards in a section by hand (tag `sec_<id>`, id = a fixed section, one the user
  /// made, or 'other' for "my words"); the card's other tags stay as they are. A null
  /// [sectionId] removes the hand-made section, which is how a bulk move is undone for a
  /// card that had no section before.
  Future<void> setSection(Iterable<String> ids, String? sectionId) async {
    await _db.transaction(() async {
      final rows = await (_db.select(_db.flashcards)..where((c) => c.id.isIn(ids))).get();
      for (final r in rows) {
        await (_db.update(_db.flashcards)..where((c) => c.id.equals(r.id))).write(
          FlashcardsCompanion(
            tags: Value(withSectionTag(r.tags, sectionId)),
            updatedAt: Value(_clock.nowUtc()),
          ),
        );
      }
    });
  }

  /// The stored form of a hand-typed [tag]: trimmed, with every run of commas
  /// or spaces turned into one hyphen (no lower-casing, no prefix). Shared by
  /// [addTag], [removeTag] and the deck screen's undo snapshot so they can
  /// never disagree about which tag was written.
  String normalizeTag(String tag) => tag.trim().replaceAll(RegExp(r'[,\s]+'), '-');

  List<String> _splitTags(String tags) =>
      tags.split(RegExp(r'[,\s]+')).where((x) => x.isNotEmpty).toList();

  /// Adds [tag] to each card (no duplicates).
  Future<void> addTag(Iterable<String> ids, String tag) async {
    final t = normalizeTag(tag);
    if (t.isEmpty) return;
    await _db.transaction(() async {
      final rows = await (_db.select(_db.flashcards)..where((c) => c.id.isIn(ids))).get();
      for (final r in rows) {
        final tags = _splitTags(r.tags);
        if (tags.contains(t)) continue;
        await (_db.update(_db.flashcards)..where((c) => c.id.equals(r.id))).write(
          FlashcardsCompanion(
            tags: Value([...tags, t].join(' ')),
            updatedAt: Value(_clock.nowUtc()),
          ),
        );
      }
    });
  }

  /// Removes [tag] (same normalisation as [addTag]) from each card, keeping
  /// every other tag in its order. A card without the tag, and an unknown id,
  /// are left untouched. This is how a bulk tag is undone.
  Future<void> removeTag(Iterable<String> ids, String tag) async {
    final t = normalizeTag(tag);
    if (t.isEmpty) return;
    await _db.transaction(() async {
      final rows = await (_db.select(_db.flashcards)..where((c) => c.id.isIn(ids))).get();
      for (final r in rows) {
        final tags = _splitTags(r.tags);
        if (!tags.contains(t)) continue;
        await (_db.update(_db.flashcards)..where((c) => c.id.equals(r.id))).write(
          FlashcardsCompanion(
            tags: Value(tags.where((x) => x != t).join(' ')),
            updatedAt: Value(_clock.nowUtc()),
          ),
        );
      }
    });
  }

  /// A new card with the same content (and tags), starting as new.
  Future<String> duplicateCard(String id) async {
    final c = (await getCard(id))!;
    final copy = await addCard(
      c.deckId,
      c.front,
      c.back,
      tags: c.tags,
      extras: CardExtras.decode(c.extra),
      custom: CardCustom.decode(c.custom),
    );
    for (final m in await mediaFor(id)) {
      await addMedia(copy, side: m.side, kind: m.kind, mime: m.mime, name: m.name, bytes: m.bytes);
    }
    return copy;
  }
}
