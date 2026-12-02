import '../../../core/database/app_database.dart';
import 'card_extras.dart';
import 'card_game.dart';

/// One playable sentence: the card, its word and the example with the word
/// replaced by [SentenceRules.blank]. Only the card's own example is used,
/// never an invented one.
class SentenceItem {
  const SentenceItem({
    required this.card,
    required this.word,
    required this.full,
    required this.masked,
  });
  final CardRow card;

  /// The hidden word, exactly as it appears on the front of the card.
  final String word;

  /// The example as written, and the same example with the word hidden.
  final String full;
  final String masked;
}

/// Rules of the sentence game (complete the missing word). Pure Dart.
abstract final class SentenceRules {
  static const blank = '___';

  /// Scripts written without spaces between words (Chinese, Japanese, Thai):
  /// a word cannot be found there by its boundaries, so only the exact text
  /// is accepted.
  static bool _unspaced(String s) => s.runes.any(
    (r) => r >= 0x3040 && r <= 0x30FF || r >= 0x3400 && r <= 0x9FFF || r >= 0x0E00 && r <= 0x0E7F,
  );

  /// Hides the first whole-word occurrence of [word] in [example], or null
  /// when the example does not contain the word (then the card is not used).
  static String? mask(String word, String example) {
    final w = word.trim();
    final ex = example.trim();
    if (w.isEmpty || ex.isEmpty || w.length > GameRules.maxTileChars) return null;
    final escaped = RegExp.escape(w);
    final pattern = _unspaced(w)
        ? escaped
        : '(?<![\\p{L}\\p{M}\\p{N}])$escaped(?![\\p{L}\\p{M}\\p{N}])';
    final re = RegExp(pattern, unicode: true, caseSensitive: false);
    if (!re.hasMatch(ex)) return null;
    return ex.replaceFirst(re, blank);
  }

  /// The sentence of [c], or null when the card has no usable example.
  static SentenceItem? of(CardRow c) {
    final example = CardExtras.decode(c.extra)[CardField.example];
    if (example == null) return null;
    final masked = mask(c.front, example);
    if (masked == null) return null;
    return SentenceItem(card: c, word: c.front.trim(), full: example.trim(), masked: masked);
  }

  /// The playable sentences among [cards].
  static List<SentenceItem> items(Iterable<CardRow> cards) => [
    for (final c in cards)
      if (of(c) case final s?) s,
  ];
}
