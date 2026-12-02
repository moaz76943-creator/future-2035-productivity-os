/// Proficiency levels a card can carry as a tag: CEFR, JLPT, HSK and TOPIK.
/// They come only from word packs (the pack's own level for each word is stored
/// as the card's tag when the pack is added); nothing is guessed.
abstract final class CardLevels {
  static const order = [
    'A1', 'A2', 'B1', 'B2', 'C1', 'C2', //
    'N5', 'N4', 'N3', 'N2', 'N1',
    'HSK1', 'HSK2', 'HSK3', 'HSK4', 'HSK5', 'HSK6',
    'TOPIK1', 'TOPIK2', 'TOPIK3', 'TOPIK4', 'TOPIK5', 'TOPIK6',
  ];

  /// The level among the comma/space separated [tags], or null.
  static String? of(String tags) {
    for (final t in tags.split(RegExp(r'[,;\s]+'))) {
      final u = t.trim().toUpperCase();
      if (order.contains(u)) return u;
    }
    return null;
  }

  /// The levels present in [tagLists], in teaching order. Empty when no card has one.
  static List<String> present(Iterable<String> tagLists) {
    final found = {
      for (final t in tagLists)
        if (of(t) case final l?) l,
    };
    return [
      for (final l in order)
        if (found.contains(l)) l,
    ];
  }
}
