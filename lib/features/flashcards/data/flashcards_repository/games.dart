part of '../flashcards_repository.dart';

/// What the games remember. They never touch the FSRS columns or the review
/// log; they only keep, in the key-value store (no schema change):
/// the days a game round was finished (counts for the study streak), the
/// cards missed in games per deck (feeds "practice mistakes") and the best
/// score per deck and game.
extension FlashcardsGames on FlashcardsRepository {
  static const _daysKey = 'games.days';
  static String _missedKey(String deckId) => 'games.missed.$deckId';
  static String _bestKey(String deckId, String kind) => 'games.best.$deckId.$kind';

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

  /// Cards missed in games and not yet answered right since.
  Future<Set<String>> gameMissedIds(String deckId) async {
    final raw = await _db.readValue(_missedKey(deckId)) ?? '';
    return {
      for (final s in raw.split(','))
        if (s.isNotEmpty) s,
    };
  }

  Future<int> gameBest(String deckId, String kind) async =>
      int.tryParse(await _db.readValue(_bestKey(deckId, kind)) ?? '') ?? 0;

  /// Stores a finished round: [played] cards, of which [missed] were wrong.
  /// Returns the best score (percent) for this deck and game after the round.
  Future<int> recordGame(
    String deckId,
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

    final open = await gameMissedIds(deckId);
    open
      ..removeAll(all.difference(wrong))
      ..addAll(wrong);
    await _db.writeValue(_missedKey(deckId), open.join(','));

    final percent = all.isEmpty ? 0 : ((all.length - wrong.length) * 100 / all.length).round();
    final best = await gameBest(deckId, kind);
    if (percent <= best) return best;
    await _db.writeValue(_bestKey(deckId, kind), '$percent');
    return percent;
  }
}
