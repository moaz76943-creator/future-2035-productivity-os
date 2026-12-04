part of '../flashcards_repository.dart';

/// What the games remember. They never touch the FSRS columns or the review
/// log; they only keep, in the key-value store (no schema change):
/// the days a game round was finished (counts for the study streak), the
/// cards missed in games per deck (feeds "practice mistakes") and the best
/// score per deck and game.
extension FlashcardsGames on FlashcardsRepository {
  static const _daysKey = 'games.days';
  static const _missedKey = 'games.missed';
  static String _bestKey(String deckId, String kind) => 'games.best.$deckId.$kind';
  static String _roundsKey(String deckId, String kind) => 'games.rounds.$deckId.$kind';

  static String _dayKey(DateTime local) =>
      '${local.year}-${local.month.toString().padLeft(2, '0')}-'
      '${local.day.toString().padLeft(2, '0')}';

  /// Days (local midnight) on which a game round was finished, last ~400.
  Future<Set<DateTime>> gameDays() async {
    final raw = await _db.readValue(_daysKey) ?? '';
    return {
      for (final s in raw.split(','))
        if (DateTime.tryParse(s) case final d?) DateTime(d.year, d.month, d.day),
    };
  }

  /// Cards (of any deck) missed in games and not yet answered right since.
  Future<Set<String>> gameMissedIds() async {
    final raw = await _db.readValue(_missedKey) ?? '';
    return {
      for (final s in raw.split(','))
        if (s.isNotEmpty) s,
    };
  }

  Future<int> gameBest(String deckId, String kind) async =>
      int.tryParse(await _db.readValue(_bestKey(deckId, kind)) ?? '') ?? 0;

  /// How many rounds of [kind] were finished in [deckId] (or 'daily').
  Future<int> gameRounds(String deckId, String kind) async =>
      int.tryParse(await _db.readValue(_roundsKey(deckId, kind)) ?? '') ?? 0;

  /// Active cards of every deck (not deleted, not suspended): the daily round's pool.
  Future<List<CardRow>> activeCardsAllDecks() async {
    final c = _db.flashcards;
    final q = _db.select(c).join([innerJoin(_db.decks, _db.decks.id.equalsExp(c.deckId))])
      ..where(c.deletedAt.isNull() & c.suspended.equals(false) & _db.decks.deletedAt.isNull());
    return (await q.get()).map((r) => r.readTable(c)).toList();
  }

  /// Stores a finished round: [played] cards, of which [missed] were wrong.
  /// [scope] is a deck id, or 'daily' for the cross-deck round: it only scopes the
  /// best score. Returns the best score (percent) for that scope and game.
  Future<int> recordGame(
    String scope,
    String kind, {
    required Iterable<String> played,
    required Iterable<String> missed,
  }) async {
    final wrong = missed.toSet();
    final all = played.toSet();
    final today = _dayKey(_clock.now().toLocal());
    final days = (await _db.readValue(_daysKey) ?? '').split(',').where((s) => s.isNotEmpty);
    final kept = {...days, today}.toList()..sort();
    await _db.writeValue(_daysKey, kept.skip(kept.length > 400 ? kept.length - 400 : 0).join(','));

    final open = await gameMissedIds();
    open
      ..removeAll(all.difference(wrong))
      ..addAll(wrong);
    await _db.writeValue(_missedKey, open.join(','));

    await _db.writeValue(
      _roundsKey(scope, kind),
      '${await gameRounds(scope, kind) + 1}',
    );

    final percent = all.isEmpty ? 0 : ((all.length - wrong.length) * 100 / all.length).round();
    final best = await gameBest(scope, kind);
    if (percent <= best) return best;
    await _db.writeValue(_bestKey(scope, kind), '$percent');
    return percent;
  }
}
