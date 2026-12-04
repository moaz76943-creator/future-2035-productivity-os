import '../../../../core/widgets/glass_kit/glass_art.dart';

/// Cover pictures a deck can wear. [key] is the stable id a deck would store;
/// nothing is guessed from a deck's name or language.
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
}
