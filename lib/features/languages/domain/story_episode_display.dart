/// What the end of a story episode shows: its words, and the line that
/// pulls the learner into the next episode.
///
/// Both fields have shipped in every story pack since the first build and
/// neither reached a screen. Measured on the 63 built packs on
/// 2026-12-19: 634 episodes carry 3,782 target words, five or six each,
/// and 508 episodes carry a cliffhanger — every episode except the 126
/// series endings, which is exactly the design in the stories plan. The
/// reader showed the recap, the body and the questions, so a series built
/// to be continued simply stopped, and the words an episode was written
/// around were never offered for study.
///
/// This file decides only what exists to show. It does not filter a word
/// for failing to appear verbatim in the body, because 782 of the 3,782
/// do not: they are lemmas whose inflected form is what the story uses,
/// and dropping them would drop the grammar the episode teaches. It does
/// not hide a cliffhanger that also stands inside the body either.
/// Nineteen of the 508 do, and they are thematic lines a character says
/// partway through, not the closing line printed twice; the author chose
/// that line as the hook, and a deduplication rule cannot tell a refrain
/// from a repeat.
///
/// `values[]` is deliberately absent here. It is an internal design tag
/// the pack builder strips before anything reaches the phone, and whether
/// an episode should display its value is Omran's product decision, not a
/// field this file may quietly promote.
library;

import 'record_access.dart';

/// One word an episode was written around, with its gloss where the data
/// has one.
///
/// [meaning] carries its own tag, because direction belongs to the text:
/// stories gloss their words in Arabic, except the Arabic stories
/// themselves, which gloss in English. A learner whose meaning language
/// is neither still sees the gloss that exists, in its own script, which
/// is the same visible fallback [RecordAccess.explained] gives every
/// other section rather than a silent blank.
typedef EpisodeWord = ({String word, ({String text, String tag})? meaning});

/// The episode's target words in the data's own order.
///
/// Order is the author's, usually the order the story meets the words in,
/// so nothing here sorts. A word repeated exactly keeps its first card,
/// because two identical study cards from one episode would teach the
/// learner that adding a word is unreliable; no built pack repeats one
/// today, so the rule guards future content rather than fixing present
/// content. A word without a gloss stays: it can still be read and heard,
/// and the study button hides itself where a card would have one face.
List<EpisodeWord> storyWords(Rec episode, String backCode) {
  final seen = <String>{};
  return [
    for (final w in episode.maps('target_words'))
      if (w.s('word')?.trim() case final word?)
        if (word.isNotEmpty && seen.add(word))
          (word: word, meaning: w.explained('meaning', backCode)),
  ];
}

/// The closing line of an unfinished series, or null at the end of one.
///
/// Absence is meaningful and stays absence. The final episode of every
/// series ships without a cliffhanger on purpose, so the screen shows no
/// card and no invented "the end" in its place; the story's own last
/// paragraph is the ending.
String? storyCliffhanger(Rec episode) {
  final line = episode.s('cliffhanger')?.trim();
  return line == null || line.isEmpty ? null : line;
}
