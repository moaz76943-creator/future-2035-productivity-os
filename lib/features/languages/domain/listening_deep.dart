/// Deeper listening, derived on the phone from sentences already here.
///
/// The listening pack shipped 2,000 dictation items per language — 500 a
/// level — while the sentences pack beside it holds all 5,000 sentences
/// every language shares by `sentence_id` (405,000 across the 81). The
/// other 3,000 sentences a learner already downloaded could not be
/// dictated at all. This file derives the full pool from those sentence
/// records and overlays what only the listening pack knows: the gap
/// variant the generator built (it never hides a function word, which is
/// a judgement the phone must not remake), the replay count, and the
/// documented voice status. Nothing is invented: a sentence with no gap
/// variant simply has no gap stage, which is every sentence in the
/// no-space scripts (ja, zh, zh_Hant, th), where the generator built
/// none.
///
/// Levels are the sentence's own CEFR level, never derived from length.
/// What deepens with the level is the exercise, not the label: A1 starts
/// from the gap scaffold where one exists and may replay five times, B2
/// starts from the whole sentence and may replay twice. Replays past
/// the budget are practice, not failure — the answer is still checked
/// and shown, but nothing is recorded against the learner for needing
/// to hear a sentence again. Voice fairness is not re-decided here:
/// `voiceFor` and `speakFairly` already refuse a wrong accent or script
/// and a cut-short utterance never unlocks grading. The documented
/// status below only names why a language may be absent: four of the 81
/// (ceb, mn, pa-Arab-PK, tg-TJ) have no documented free voice and five
/// (en-CA, en-IE, en-NZ, en-ZA, nn) only a voice in another accent, so
/// on a phone without the language's own voice listening hides honestly
/// instead of grading a substitute.
library;

import 'answer_scoring.dart';
import 'record_access.dart';

/// The levels dictation is graded at, in ladder order.
const dictationLevels = ['A1', 'A2', 'B1', 'B2'];

/// Plays a graded answer may use, by level, the first hearing included.
/// The listening pack carried a flat `replays: 3` nothing ever read; the
/// ladder replaces it uniformly, pack items and derived alike, and it
/// only ever tightens as the sentences get harder.
const dictationReplayBudget = {'A1': 5, 'A2': 4, 'B1': 3, 'B2': 2};

/// Whether the gap scaffold is where the exercise starts. A1 and A2
/// begin with one content word to catch; B1 and B2 begin with the whole
/// sentence, because at that level the scaffold would do the listening.
bool dictationStartsWithGap(String? level) => level == 'A1' || level == 'A2';

/// What the content documented about this language's voice, from the
/// listening records' `tts_status`. This names an absence; it never
/// grants a presence — only the phone's own engine list, checked by
/// `voiceFor`, can do that.
enum DocumentedVoice { device, noFreeVoice, accentMismatchOnly, unknown }

DocumentedVoice documentedVoice(String? ttsStatus) => switch (ttsStatus) {
  'NO_FREE_VOICE_FOUND' => DocumentedVoice.noFreeVoice,
  'ACCENT_MISMATCH_ONLY' => DocumentedVoice.accentMismatchOnly,
  null => DocumentedVoice.unknown,
  _ => DocumentedVoice.device,
};

/// The full dictation pool for one language, as records in the shape the
/// listening screen already renders, plus the dialogue items unchanged.
///
/// [sentences] may be empty when the sentences pack is not on the phone;
/// then the pool is exactly the listening pack's dictation items, as
/// before. When both are here, every sentence becomes one dictation
/// item: the pack's item where it exists (same `item_id`, so progress
/// already recorded still points at it), a derived item otherwise,
/// named by the same scheme the pack uses. A sentence whose level is
/// not one of the four, or whose text is empty, is left out rather than
/// guessed at — measured on the shipped packs that excludes nothing in
/// any of the 81 languages.
List<Rec> deriveListeningPool({
  required String contentCode,
  required List<Rec> sentences,
  required List<Rec> listening,
}) {
  final overlay = <String, Rec>{};
  final dialogue = <Rec>[];
  String? status;
  for (final r in listening) {
    status ??= r.s('tts_status');
    if (r.s('mode') == 'dialogue_listening') {
      dialogue.add(r);
    } else if (r.nested('srs_ref')?.s('item_id') case final id?) {
      overlay[id] = r;
    }
  }
  if (sentences.isEmpty) {
    return [
      for (final r in listening)
        if (r.s('mode') != 'dialogue_listening') r,
      ...dialogue,
    ];
  }
  final pool = <Rec>[];
  for (final s in sentences) {
    final id = s.s('sentence_id');
    final text = s.s('text');
    final level = s.cefr;
    if (id == null || text == null || !dictationLevels.contains(level)) {
      continue;
    }
    final known = overlay[id];
    pool.add({
      'item_id': known?.s('item_id') ?? 'dict_${contentCode}_$id',
      'mode': 'dictation_full',
      'level': level,
      'topic': s.s('topic') ?? known?.s('topic'),
      'speak_text': text,
      'gap_variant': known?['gap_variant'],
      'rates': known?['rates'] ?? const [0.75, 1.0],
      'replays': dictationReplayBudget[level],
      'tts_status': known?.s('tts_status') ?? status,
      'srs_ref': {'section': 'sentences', 'item_id': id},
    });
  }
  pool.sort((a, b) {
    final byLevel = dictationLevels
        .indexOf(a.s('level')!)
        .compareTo(dictationLevels.indexOf(b.s('level')!));
    return byLevel != 0
        ? byLevel
        : (a.s('item_id') ?? '').compareTo(b.s('item_id') ?? '');
  });
  return [...pool, ...dialogue];
}

/// How many dictation items the pool holds at each level. Dialogue items
/// are not dictation and are not counted here.
Map<String, int> dictationLevelCounts(List<Rec> pool) {
  final counts = {for (final l in dictationLevels) l: 0};
  for (final r in pool) {
    final level = r.s('level');
    if (r.s('mode') == 'dictation_full' && counts.containsKey(level)) {
      counts[level!] = counts[level]! + 1;
    }
  }
  return counts;
}

/// One expected word and whether the learner's answer caught it.
typedef DictationWord = ({String word, bool caught});

/// The expected sentence word by word, each marked caught or missed,
/// judged by the same scoring key that grades the answer — so a word
/// the key forgives (a final full stop, an Arabic vowel mark) is never
/// shown missed while the answer passes. Words are the sentence's own,
/// in its own order and script; no score is computed, because the
/// interface has no string that honestly says "words" yet.
///
/// Matching is by multiset, not position: a learner who heard every
/// word but wrote two of them swapped has a word-order slip to see in
/// the revealed sentence, not two words they failed to hear. The
/// no-space scripts have no words to split, so their units are the
/// scoring key's characters.
List<DictationWord> dictationWords(
  String expected,
  String given, {
  required String lang,
}) {
  final key = scoringKey(expected, lang: lang);
  final givenKey = scoringKey(given, lang: lang);
  final spaced = key.contains(' ');
  List<String> units(String k) =>
      spaced ? k.split(' ').where((w) => w.isNotEmpty).toList() : k.runes.map(String.fromCharCode).toList();
  final heard = <String, int>{};
  for (final u in units(givenKey)) {
    heard[u] = (heard[u] ?? 0) + 1;
  }
  // Display words come from the sentence as written; their keys decide.
  final display = spaced
      ? expected.trim().split(RegExp(r'\s+'))
      : expected.trim().runes.map(String.fromCharCode).toList();
  final result = <DictationWord>[];
  for (final word in display) {
    final wordKey = scoringKey(word, lang: lang);
    if (wordKey.isEmpty) continue;
    final left = heard[wordKey] ?? 0;
    if (left > 0) heard[wordKey] = left - 1;
    result.add((word: word, caught: left > 0));
  }
  return result;
}
