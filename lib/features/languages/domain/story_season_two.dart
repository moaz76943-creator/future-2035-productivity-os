/// Season two of a story series: longer chapters, one CEFR band up,
/// built only from the series already downloaded for the language being
/// learned, in every one of the 81 languages and varieties the packs
/// carry.
///
/// Nothing here is written. A season-two chapter joins two or three
/// consecutive season-one episodes in their own order, so every word,
/// recap, question, target word and closing hook is the author's, in
/// that language's own script and register; no sentence is invented and
/// none is borrowed from another language. That is also the clean-plot
/// guard: the packs' plots were checked before they shipped, and a
/// chapter that only re-reads them at a longer sitting cannot add a
/// romance, a religious turn or a rewarded bad trait that season one
/// did not already contain. The one refusal below reads the
/// language-independent metadata a pack may carry, so a scenario named
/// for dating, alcohol, gambling or worship is refused in every
/// language at once rather than filtered language by language.
///
/// The graduation is reading load, measured, not a new vocabulary
/// claim. A season-one episode runs 150-280 words at A1 and 350-650 at
/// B2; a chapter of two or three runs roughly two to three times that,
/// with all of its episodes' questions (8-15) answered in one sitting.
/// The chapter is therefore labelled one band above its series, capped
/// at C1, and its length grows across the season where the episode
/// count allows it (five episodes read as two, then three).
///
/// Absence stays absence. A series with fewer than four episodes, or
/// with an episode whose body is missing, builds no season two, and
/// the series page simply does not offer one. Progress is inherited,
/// never rewritten: a chapter whose source episodes are all done shows
/// done, answering a chapter writes its own `series-S2#chapter` row,
/// and season one's rows are never touched.
library;

import 'record_access.dart';

/// Scenario words that keep a series out of season two in every
/// language. Matched as whole tokens of the shared metadata, never as
/// substrings, so `barcode` cannot trip `bar`.
const _refusedTokens = {
  'romance',
  'romantic',
  'dating',
  'kiss',
  'alcohol',
  'wine',
  'beer',
  'bar',
  'pub',
  'prayer',
  'religion',
  'religious',
  'church',
  'mosque',
  'temple',
  'synagogue',
  'priest',
  'imam',
  'rabbi',
  'monk',
  'nun',
  'yoga',
  'meditation',
  'horoscope',
  'astrology',
  'gambling',
  'casino',
  'lottery',
};

bool _refused(Rec series) {
  final meta = <String?>[
    series.s('title_en'),
    series.s('scenario_title_en'),
    series.s('section_main'),
    series.s('section_sub'),
    ...series.strings('values'),
    for (final e in series.maps('episodes')) ...e.strings('values'),
  ].whereType<String>().join(' ');
  final tokens = meta.toLowerCase().split(RegExp('[^a-z]+'));
  return tokens.any(_refusedTokens.contains);
}

/// One band above [cefr], capped at C1. An unknown band stays unknown:
/// a level the data does not state is not one this file may invent.
String? seasonTwoCefr(String? cefr) => switch (cefr) {
  'A1' => 'A2',
  'A2' => 'B1',
  'B1' => 'B2',
  'B2' => 'C1',
  'C1' => 'C1',
  'C2' => 'C2',
  _ => null,
};

/// How many season-one episodes each chapter joins, in order. Later
/// chapters are never shorter than earlier ones, so the sitting grows
/// as the season goes on; six episodes cannot grow without a chapter
/// of four, so they read as three even sittings instead.
List<int> _chapterSizes(int episodes) {
  if (episodes < 4) return const [];
  if (episodes == 5) return const [2, 3];
  final sizes = <int>[];
  var left = episodes;
  while (left > 3) {
    sizes.add(2);
    left -= 2;
  }
  sizes.add(left);
  return sizes;
}

/// The season-two series record for [series], or null when this series
/// cannot honestly grow one. The result has the same shape as a
/// season-one series (`series_id`, `title`, `setting`, `cast`,
/// `episodes[]` of `episode`/`title`/`recap`/`body`/`questions[]`), so
/// the series page and the episode reader open it unchanged; `season`,
/// `source_series_id` and each chapter's `source_episodes` are the only
/// additions, and they are what progress inheritance reads.
Rec? storySeasonTwo(Rec series) {
  final id = series.s('series_id');
  final episodes = series.maps('episodes');
  final sizes = _chapterSizes(episodes.length);
  if (id == null || sizes.isEmpty || _refused(series)) return null;
  // A chapter built around a missing body would be a hole with a title.
  if (episodes.any((e) => e.s('body') == null)) return null;

  final cefr = seasonTwoCefr(series.cefr);
  final chapters = <Rec>[];
  var at = 0;
  for (final (index, size) in sizes.indexed) {
    final source = episodes.sublist(at, at + size);
    at += size;
    chapters.add(_chapter(index + 1, source, cefr, at - size));
  }
  return {
    ...series,
    'series_id': '$id-S2',
    'source_series_id': id,
    'season': 2,
    if (cefr != null) 'cefr': cefr,
    if (cefr != null && series.containsKey('cefr_level'))
      'cefr_level': cefr,
    'episodes': chapters,
  };
}

Rec _chapter(int number, List<Rec> source, String? cefr, int offset) {
  final words = <Rec>[];
  final seenWords = <String>{};
  for (final e in source) {
    for (final w in e.maps('target_words')) {
      final word = w.s('word');
      if (word != null && seenWords.add(word)) words.add(w);
    }
  }
  final wordCount = source.fold<int?>(
    0,
    (sum, e) => sum == null || e.i('word_count') == null
        ? null
        : sum + e.i('word_count')!,
  );
  final titles = <String>[
    for (final e in source)
      if (e.s('title') case final t?) t,
  ];
  return {
    'episode': number,
    'season': 2,
    'source_episodes': [
      for (final (i, e) in source.indexed) e.i('episode') ?? offset + i + 1,
    ],
    if (titles.isNotEmpty) 'title': titles.join(' · '),
    // The first source episode's recap recaps what came before the
    // chapter; the later ones recap inside it and would spoil it.
    if (source.first.s('recap') case final recap?) 'recap': recap,
    'body': [for (final e in source) e.s('body')!.trim()].join('\n\n'),
    // Only the last source episode's hook closes the chapter; the
    // earlier hooks are answered inside it.
    if (source.last.s('cliffhanger') case final hook?) 'cliffhanger': hook,
    'questions': [for (final e in source) ...e.maps('questions')],
    'target_words': words,
    if (wordCount != null) 'word_count': wordCount,
    if (cefr != null) 'cefr': cefr,
  };
}

/// Chapter numbers of [seasonTwo] that already count as done: the
/// chapter's own row, or every source episode's season-one row.
/// [doneItemIds] holds the item ids whose progress state is `done`
/// (`series#episode`), exactly as the progress provider keys them.
Set<int> seasonTwoDoneChapters(Rec seasonTwo, Set<String> doneItemIds) {
  final id = seasonTwo.s('series_id');
  final sourceId = seasonTwo.s('source_series_id');
  if (id == null) return const {};
  final done = <int>{};
  for (final (i, chapter) in seasonTwo.maps('episodes').indexed) {
    final number = chapter.i('episode') ?? i + 1;
    final own = doneItemIds.contains('$id#$number');
    final Object? source = chapter['source_episodes'];
    final inherited =
        sourceId != null &&
        source is List<Object?> &&
        source.isNotEmpty &&
        source.every(
          (n) => n is int && doneItemIds.contains('$sourceId#$n'),
        );
    if (own || inherited) done.add(number);
  }
  return done;
}
