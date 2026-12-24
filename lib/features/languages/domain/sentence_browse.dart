/// Browsing 5,000 sentences without re-reading all of them per keystroke,
/// and finding the minority that proves a verb cell in one tap.
///
/// Two facts shape this file. The first is measured: sentences carrying a
/// documented verb link are a minority in every language (the generator
/// measured 14.2% overall, seven languages under 5%), so a learner who
/// wants the sentence-to-verb journey cannot scroll for it; the filter
/// below makes that minority a list of its own, and its count is shown
/// before the tap so an empty promise is never made. The second is plain
/// arithmetic: the old search folded apostrophes and lower-cased every
/// sentence and its meaning on every keystroke, 10,000 string rewrites to
/// answer one character. The index folds each sentence once, when the
/// list arrives, and a keystroke after that is a substring scan over
/// strings that already exist.
///
/// The browse state is a value, not three loose fields in a State object,
/// because the return half of the journey is exactly "the same level, the
/// same search, the same place". A value can be compared, carried and
/// tested; loose fields can only be hoped about. The screen still keeps
/// the route mounted underneath the verb page, so in practice nothing
/// restores anything — this state is what makes that claim checkable, and
/// what a future deep link would have to carry.
library;

import '../../../core/text/apostrophe_fold.dart';
import 'content_records.dart';

/// Where the learner is in the sentences list: level chip, search text,
/// the verb-linked filter, and how far the list had scrolled when a verb
/// chip was opened. Immutable; every change is a new value.
class SentenceBrowseState {
  const SentenceBrowseState({
    this.level,
    this.query = '',
    this.verbsOnly = false,
    this.scrollOffset = 0,
  });

  /// CEFR chip, where the level index is not the one in charge.
  final String? level;

  /// Already folded and lower-cased, exactly as the index stores text.
  final String query;
  final bool verbsOnly;
  final double scrollOffset;

  SentenceBrowseState copyWith({
    String? level,
    bool clearLevel = false,
    String? query,
    bool? verbsOnly,
    double? scrollOffset,
  }) => SentenceBrowseState(
    level: clearLevel ? null : level ?? this.level,
    query: query ?? this.query,
    verbsOnly: verbsOnly ?? this.verbsOnly,
    scrollOffset: scrollOffset ?? this.scrollOffset,
  );

  @override
  bool operator ==(Object other) =>
      other is SentenceBrowseState &&
      other.level == level &&
      other.query == query &&
      other.verbsOnly == verbsOnly &&
      other.scrollOffset == scrollOffset;

  @override
  int get hashCode => Object.hash(level, query, verbsOnly, scrollOffset);
}

/// The folded search text of every sentence, built once per list.
///
/// Identity is the cache key the screen uses: a new list from the provider
/// is a new index, the same list object reuses the one already built, so
/// rebuilding the screen for a chip tap never refolds 5,000 sentences.
class SentenceSearchIndex {
  SentenceSearchIndex(this.sentences, {required String lang})
    : _folded = [
        for (final s in sentences)
          '${foldApostrophes(s.text.toLowerCase(), lang: lang)}\n'
              '${foldApostrophes((s.meaning ?? '').toLowerCase(), lang: lang)}',
      ];

  final List<SentenceItem> sentences;
  final List<String> _folded;

  /// How many sentences prove a verb cell. Shown on the filter chip, so
  /// the learner sees the size of the minority before choosing it, and a
  /// language whose pack carries no links yet shows a true zero.
  late final int verbLinkedCount = sentences
      .where((s) => s.verbLinks.isNotEmpty)
      .length;

  /// The sentences a browse state shows, in list order.
  ///
  /// Search looks through all 5,000 whatever chip is lit, as it always
  /// has; the verb filter then narrows whichever list the level or the
  /// search produced, because "sentences at my level that open a verb"
  /// and "the verb sentences matching this word" are the same question
  /// asked two ways. [levelItems] is the level index's answer where that
  /// index is in charge, and null where the CEFR chip is.
  List<SentenceItem> shown(
    SentenceBrowseState state, {
    List<SentenceItem>? levelItems,
  }) {
    final List<SentenceItem> base;
    if (state.query.isNotEmpty) {
      base = [
        for (var i = 0; i < sentences.length; i++)
          if (_folded[i].contains(state.query)) sentences[i],
      ];
    } else if (levelItems != null) {
      base = levelItems;
    } else {
      base = [
        for (final s in sentences)
          if (state.level == null || s.cefr == state.level) s,
      ];
    }
    if (!state.verbsOnly) return base;
    return [
      for (final s in base)
        if (s.verbLinks.isNotEmpty) s,
    ];
  }
}

/// The folded form of a raw search box value, matching the index.
String foldSentenceQuery(String raw, {required String lang}) =>
    foldApostrophes(raw.trim().toLowerCase(), lang: lang);
