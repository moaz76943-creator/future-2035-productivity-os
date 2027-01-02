import '../../../core/text/apostrophe_fold.dart';
import 'study.dart';

/// What an import may do with one incoming card.
enum ImportMatch {
  /// Nothing in the deck resembles it.
  fresh,

  /// The deck already holds this card, so importing it again adds nothing.
  duplicate,

  /// Its search key matches a card the deck holds, but the card itself is
  /// not the same. It is kept and counted, never dropped.
  similar,
}

/// The identity one side of a card keeps through an import: spacing is
/// tidied and the apostrophe's encoding folds in the deck's language, and
/// everything a reader can see stays — case, accents, punctuation, harakat,
/// and the mark itself in its place.
String cardSideKey(String text, {String? lang}) =>
    foldApostrophes(text.trim().replaceAll(RegExp(r'\s+'), ' '), lang: lang);

/// Which incoming cards a deck already holds, and which only look like it.
///
/// An import used to decide this with `StudyRules.searchKey` alone. That key
/// exists for searching, so it strips punctuation and accents on purpose,
/// and using it as identity quietly deleted real words: an Uzbek pack
/// holding `qoʻl` (hand) beside `qol` (stay) lost one of them, `п'ять` and
/// `пять` were one card, `thé` swallowed `the`, and a front made only of
/// punctuation matched every other one because all of them key to nothing.
/// The person importing was told a count of duplicates at most, and in the
/// pack and incoming-file paths not even that.
///
/// So a duplicate now has to be the same card. Both sides must match after
/// [cardSideKey], each in its own deck language where the deck names one,
/// which still lets a re-import of the same file add nothing even when a
/// smart-quote pass changed every apostrophe's encoding on the way. Case is
/// part of the identity because German `Essen` is not `essen` and English
/// `Polish` is not `polish`; accents and the mark are part of it for the
/// same reason. A second sense of one front (`bank` the river's edge beside
/// `bank` the building) is a different back, so it survives too.
///
/// Everything the search key alone would have merged is [ImportMatch.similar]
/// instead: the card is imported, and the caller can say how many such cards
/// arrived. Deleting the ambiguous one was the defect; asking about each of
/// them mid-import would make a thousand-card file unusable, and the manual
/// card form still asks first, because there one card is the whole task.
///
/// A downloaded word pack is the one caller whose identity really is the
/// word. Topping its deck up after the pack grew must not add a second card
/// for a front the deck has, whatever the back says now, so that path passes
/// [frontOnly] and gets one card per front — still the front as written, not
/// its search key, which is what keeps both Uzbek words in the pack.
class ImportDuplicateIndex {
  ImportDuplicateIndex(
    Iterable<({String front, String back})> existing, {
    this.frontLang,
    this.backLang,
    this.frontOnly = false,
  }) {
    for (final c in existing) {
      _record(c.front, c.back);
    }
  }

  final String? frontLang;
  final String? backLang;
  final bool frontOnly;
  final _cards = <String>{};
  final _searchKeys = <String>{};

  String _identity(String front, String back) {
    final f = cardSideKey(front, lang: frontLang);
    // The separator cannot occur in a trimmed card side read from a file
    // without also being in the key, so the length goes in front of it:
    // ('a b', 'c') and ('a', 'b c') must not be one card.
    return frontOnly ? f : '${f.length} $f ${cardSideKey(back, lang: backLang)}';
  }

  void _record(String front, String back) {
    _cards.add(_identity(front, back));
    final key = StudyRules.searchKey(front);
    // A punctuation-only front keys to nothing, and nothing resembles
    // nothing else in particular.
    if (key.isNotEmpty) _searchKeys.add(key);
  }

  /// Classifies one incoming card and, unless it is a duplicate, records it,
  /// so a file that repeats itself is judged against its own earlier rows
  /// exactly as it is judged against the deck.
  ImportMatch take(String front, String back) {
    if (_cards.contains(_identity(front, back))) return ImportMatch.duplicate;
    final key = StudyRules.searchKey(front);
    final similar = key.isNotEmpty && _searchKeys.contains(key);
    _record(front, back);
    return similar ? ImportMatch.similar : ImportMatch.fresh;
  }
}
