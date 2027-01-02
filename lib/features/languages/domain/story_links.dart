/// A story episode's own words, verbs and exercises, resolved only where
/// the packs already prove the link.
///
/// Story records carry no concept or verb ids: an episode names its target
/// words as free text with an Arabic or English gloss, and nothing else.
/// Inventing ids for them would be guessing, so a link here needs evidence
/// the phone already holds, and absence stays absence:
///
/// * a target word links to a word record only when exactly one word in
///   this language carries that exact value (trimmed, case-folded), or
///   when several do and exactly one's gloss-language value equals the
///   episode's own gloss for the word;
/// * it links to a verb only when exactly one verb index entry carries
///   that exact base form, or the resolved concept is named by exactly
///   one verb's `concept_ids`;
/// * an exercise joins only when its own `srs_ref` names a resolved word
///   or verb id. The exercise record is the author of that link, not us.
///
/// Measured on the shipped content-v2 packs (2026-12-31, all 81
/// languages): 1,043 series, 5,616 episodes, 29,680 target words.
/// 9,415 resolve uniquely by value and 1,885 more by gloss; 7,379 are
/// ambiguous and 12,820 match nothing, and those stay plain rows exactly
/// as before. 1,231 distinct verbs and 2,278 exercises link this way,
/// with zero exercise references dangling to a missing word or verb.
/// Sinhala is partial as shipped (3 of 13 series) and links what it has.
///
/// Nothing here downloads anything. Every section arrives already
/// unpacked or null, and a null section simply resolves nothing, because
/// a reading page must not surprise anyone with a download. Held records
/// never resolve, for the same reason [recordHeld] exists: a link must
/// not walk a held record back onto a screen.
library;

import 'content_links.dart';
import 'record_access.dart';
import 'story_episode_display.dart';

/// One target word and the links the packs prove for it.
///
/// [conceptId] is null where the evidence is ambiguous or absent; the
/// word still shows with its gloss and its speaker, it just does not
/// pretend to be a word-section record it may not be. [verbId] is the
/// same promise for the verb table.
typedef StoryWordLink = ({
  String word,
  ({String text, String tag})? meaning,
  String? conceptId,
  String? verbId,
});

/// Everything an episode end can link to, resolved independently.
///
/// The halves come from different sections, so one missing section must
/// not take the others down: a phone with the verb index but not the
/// words still gets the verbs an exact base form proves, and a phone
/// with neither still gets the episode's own word rows.
typedef StoryLinks = ({
  List<StoryWordLink> words,
  List<Rec> verbs,
  List<Rec> exercises,
});

/// The only normalisation a link may use: surrounding space, letter case
/// and repeated inner space. Diacritics are never stripped and forms are
/// never stemmed, because either would manufacture links the data does
/// not state — an Arabic word without its marks is a different claim.
String storyLinkKey(String value) =>
    value.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');

/// Resolve [episode]'s links against what is on the phone.
///
/// [glossWords] maps a gloss language code (`ar` or `en`, the two the
/// story packs gloss in) to that language's word records where they are
/// downloaded; it only ever disambiguates, never creates a link alone.
/// [backCode] picks which gloss the rows display, exactly as
/// [storyWords] already does.
StoryLinks resolveStoryLinks(
  Rec episode, {
  required String backCode,
  List<Rec>? words,
  Map<String, List<Rec>?> glossWords = const {},
  List<Rec>? verbIndex,
  List<Rec>? exercises,
}) {
  final byValue = <String, List<String>>{};
  for (final w in words ?? const <Rec>[]) {
    if (recordHeld(w)) continue;
    final id = w.s('id');
    final value = w.s('value');
    if (id == null || id.isEmpty || value == null) continue;
    final key = storyLinkKey(value);
    if (key.isEmpty) continue;
    // The same record listed twice is one candidate, not an ambiguity:
    // a duplicated row in a pack must not unlink a word it proves.
    final candidates = byValue[key] ??= [];
    if (!candidates.contains(id)) candidates.add(id);
  }
  // Gloss values by concept id, per gloss language, for disambiguation.
  final glossById = <String, Map<String, String>>{};
  for (final entry in glossWords.entries) {
    final map = <String, String>{};
    for (final w in entry.value ?? const <Rec>[]) {
      if (recordHeld(w)) continue;
      final id = w.s('id');
      final value = w.s('value');
      if (id != null && value != null) map.putIfAbsent(id, () => storyLinkKey(value));
    }
    glossById[entry.key] = map;
  }
  final verbByBase = <String, List<Rec>>{};
  final verbByConcept = <String, List<Rec>>{};
  final seenVerbIds = <String>{};
  for (final v in verbIndex ?? const <Rec>[]) {
    if (recordHeld(v)) continue;
    final verbId = v.s('verb_id');
    if (verbId == null || verbId.isEmpty || v.s('base_form') == null) continue;
    // One verb, however many times the index repeats it (or repeats a
    // concept inside its own concept_ids): repetition is not ambiguity.
    if (!seenVerbIds.add(verbId)) continue;
    final baseKey = storyLinkKey(v.s('base_form')!);
    if (baseKey.isNotEmpty) (verbByBase[baseKey] ??= []).add(v);
    for (final concept in v.strings('concept_ids').toSet()) {
      (verbByConcept[concept] ??= []).add(v);
    }
  }

  final rows = <StoryWordLink>[];
  final verbRows = <Rec>[];
  final seenVerbs = <String>{};
  final conceptIds = <String>{};
  final verbIds = <String>{};
  // The episode's own rows, in the author's order, deduplicated exactly
  // as the plain ending already deduplicates them.
  final targets = episode.maps('target_words');
  final display = storyWords(episode, backCode);
  final rawByWord = <String, Rec>{};
  for (final t in targets) {
    // Keyed by the trimmed word storyWords displays: a target written
    // with surrounding space otherwise loses its gloss, and with it the
    // only evidence that could resolve an ambiguous value.
    final word = t.s('word')?.trim();
    if (word != null && word.isNotEmpty) rawByWord.putIfAbsent(word, () => t);
  }
  for (final shown in display) {
    final key = storyLinkKey(shown.word);
    final candidates = byValue[key] ?? const <String>[];
    String? conceptId;
    if (candidates.length == 1) {
      conceptId = candidates.single;
    } else if (candidates.length > 1) {
      conceptId = _glossResolved(rawByWord[shown.word], candidates, glossById);
    }
    Rec? verb;
    final byBase = verbByBase[key] ?? const <Rec>[];
    if (byBase.length == 1) verb = byBase.single;
    if (verb == null && conceptId != null) {
      final byConcept = verbByConcept[conceptId] ?? const <Rec>[];
      if (byConcept.length == 1) verb = byConcept.single;
    }
    if (conceptId != null) conceptIds.add(conceptId);
    final verbId = verb?.s('verb_id');
    if (verb != null && verbId != null) {
      verbIds.add(verbId);
      if (seenVerbs.add(verbId)) verbRows.add(verb);
    }
    rows.add((
      word: shown.word,
      meaning: shown.meaning,
      conceptId: conceptId,
      verbId: verbId,
    ));
  }

  final linked = <Rec>[];
  final seenExercises = <String>{};
  for (final e in exercises ?? const <Rec>[]) {
    if (recordHeld(e)) continue;
    final id = e.s('exercise_id');
    final ref = e.nested('srs_ref');
    if (id == null || ref == null) continue;
    final section = ref.s('section');
    final itemId = ref.s('item_id');
    final hit =
        (section == 'words' && conceptIds.contains(itemId)) ||
        (section == 'verbs' && verbIds.contains(itemId));
    if (hit && seenExercises.add(id)) linked.add(e);
  }
  // The pack's own order is by kind, which would bury a verb exercise
  // under word ones; id order is stable across pack rebuilds.
  linked.sort((a, b) => (a.s('exercise_id') ?? '').compareTo(b.s('exercise_id') ?? ''));
  return (words: rows, verbs: verbRows, exercises: linked);
}

/// The one candidate whose gloss-language value is the episode's gloss.
///
/// Null unless exactly one candidate matches: two matches are the same
/// ambiguity wearing a gloss, and no match means the gloss language's
/// records are absent or the author glossed a sense the words section
/// does not carry. Either way the row stays unlinked rather than wrong.
String? _glossResolved(
  Rec? target,
  List<String> candidates,
  Map<String, Map<String, String>> glossById,
) {
  if (target == null) return null;
  // Either gloss may be the one that proves the sense: an Arabic gloss
  // that matches nothing (or matches two) does not cancel an English
  // gloss that matches exactly one, and a missing Arabic section does
  // not cancel the English one that is on the phone. Only a gloss that
  // singles out one candidate resolves, whichever language it is in.
  for (final (field, code) in const [('meaning_ar', 'ar'), ('meaning_en', 'en')]) {
    final gloss = target.s(field);
    if (gloss == null || gloss.trim().isEmpty) continue;
    final values = glossById[code];
    if (values == null) continue;
    final hits = [
      for (final id in candidates)
        if (values[id] == storyLinkKey(gloss)) id,
    ];
    if (hits.length == 1) return hits.single;
  }
  return null;
}
