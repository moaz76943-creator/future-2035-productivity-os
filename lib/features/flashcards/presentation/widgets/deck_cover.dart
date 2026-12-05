import '../../../../core/widgets/glass_kit/glass_art.dart';

/// Cover pictures a deck can wear. [key] is the stable id a deck would store;
/// nothing is guessed from a deck's name or language. A deck without a stored
/// cover gets one of them from its id ([defaultFor]), so no tile is bare.
enum DeckCover {
  englishB1('english_b1', GlassArt.deckEnglishB1),
  dailyWords('daily_words', GlassArt.deckDailyWords),
  chemistry('chemistry', GlassArt.deckChemistry),
  worldCapitals('world_capitals', GlassArt.deckWorldCapitals);

  const DeckCover(this.key, this.art);

  final String key;
  final GlassArt art;

  /// Null for an unknown/empty key (the deck keeps its default look).
  static DeckCover? fromKey(String? key) {
    for (final c in values) {
      if (c.key == key) return c;
    }
    return null;
  }

  /// Covers for decks that are not a level: the English B1 book carries "B1"
  /// in its picture, so it is left to an explicit choice (a level deck wears a
  /// level icon, see `DeckLevelIcon`).
  static const _generic = [dailyWords, chemistry, worldCapitals];

  /// Stable pick for a deck id: the same deck always wears the same cover, and
  /// ids spread over the generic covers (no name or language is looked at).
  static DeckCover defaultFor(String deckId) => _generic[deckSlot(deckId) % _generic.length];
}

/// A small stable number made from a deck id (used to pick its cover and the
/// colour of its progress ring, so they stay the same between runs).
int deckSlot(String deckId) {
  var h = 17;
  for (final unit in deckId.codeUnits) {
    h = (h * 31 + unit) & 0x7fffffff;
  }
  return h;
}
