/// What a common-error card shows of a record's examples.
///
/// A record carries a wrong form and its correction, and then the same
/// mistake inside an original example sentence, corrected. That was two
/// different texts while the forms were short phrases. The 2026-12-19
/// review made the reviewed example sentence itself the form wherever the
/// phrase was defective — a bracketed gloss, alternatives joined by a
/// slash, or a phrase that was correct while only its example carried the
/// error — because shortening such a record back to a phrase would have
/// shipped a question with no mistake in it. The data is right, and the
/// card pays for it: measured over all 81 files on 2026-12-19, the correct
/// example repeats the correct form on roughly nine cards in twenty, and
/// the learner reads the same sentence twice with an Arabic explanation
/// between the two copies.
///
/// The fix belongs here rather than in the content. An example that adds
/// nothing to the form above it is not shown, and an example that puts the
/// form in a sentence of its own still is, which is most of them.
///
/// Only the correct example reaches the screen today. `commonErrorCard` in
/// `more_sections.dart` has never rendered `example_wrong`, in the section
/// list or in a lesson, although the pack builder ships the field and the
/// section's design pairs the two examples. Whether a card should also show
/// the mistake in its sentence is a teaching decision, not a deduplication
/// one, so this file answers for both directions and the card asks it only
/// about the example it already shows. The counts and the open decision are
/// in `full_review/C11041_EXAMPLE_DEDUP.md`.
library;

import '../../../core/text/apostrophe_fold.dart';

/// Declarative sentence terminators in the scripts this app teaches.
///
/// A form often stops before the full stop its example carries, and that
/// full stop teaches nothing the form did not. Question and exclamation
/// marks are deliberately absent, because they carry the kind of sentence
/// it is: Croatian CE0116 turns on an indirect question that ends with a
/// full stop where its example has a question mark, and a comparison that
/// stripped both would call those two texts the same and hide the point of
/// the record. Ellipsis, colon and comma stay for the same reason.
const _terminators = {
  '.', // most scripts here, Greek and Arabic included
  '。', // ideographic full stop, Japanese and Chinese
  '．', // fullwidth full stop
  '۔', // Arabic full stop, Urdu and Shahmukhi Punjabi
  '।', // danda, Hindi, Marathi, Nepali and Bengali
  '॥', // double danda
  '։', // Armenian full stop
};

/// [s] as a reader meets it, for comparison only and never for display.
///
/// Spacing collapses, because a double space or a French narrow no-break
/// space before a question mark is not a second sentence, and one
/// declarative terminator comes off the end. One, not a run of them, so
/// `Wait...` stays different from `Wait.`
///
/// Everything else stays exactly as written. Case stays, because Spanish
/// CE0171 has `¿con quién hablas?` as its form and `¿Con quién hablas?` as
/// its example, and hiding the example would hide the only properly
/// capitalised copy on the card; German nouns and Turkish dotted I argue
/// the same way. Diacritics and Arabic vowel marks stay, since a tanween or
/// an accent is often the very thing being taught. Internal punctuation,
/// brackets, quotes and the joiners that Persian, Urdu and the Indic
/// scripts spell with all stay, because removing any of them can merge two
/// spellings a learner is meant to tell apart.
///
/// One thing does fold: the encoding of an apostrophe, in the record's
/// language. A mark is spelling and stays, but which codepoint a tool
/// wrote it with is not a second spelling a learner should tell apart,
/// and this card exists to stop one sentence printing twice. Measured
/// 2026-12-19: no record mixes encodings today, Ukrainian common errors
/// already hold both (8 records in U+2019, 13 in U+0027), and
/// re-encoding the example alone would bring the duplicate back on 128
/// real cards. Presence and position still count, so qoʻl and qol stay
/// two texts.
///
/// This is not [normalizeAnswer] and must not become it. That one folds case
/// on purpose, because capitalisation is not the answer a typed check is
/// grading. Here the question is whether two printed texts are one text.
String displayForm(String s, {String? lang}) {
  final spaced = foldApostrophes(s.trim().replaceAll(RegExp(r'\s+'), ' '), lang: lang);
  if (spaced.isEmpty) return spaced;
  final last = spaced.substring(spaced.length - 1);
  return _terminators.contains(last) ? spaced.substring(0, spaced.length - 1).trimRight() : spaced;
}

/// Whether [a] and [b] are the same text to a reader.
///
/// Two absences are not a match. A card with no form and no example has
/// nothing in common with itself, and callers that ask anyway get false
/// rather than a reason to hide something.
bool sameDisplayedText(String? a, String? b, {String? lang}) {
  if (a == null || b == null) return false;
  final left = displayForm(a, lang: lang);
  return left.isNotEmpty && left == displayForm(b, lang: lang);
}

/// [example] when the card gains something by printing it, otherwise null.
///
/// The example comes back exactly as the record spells it, spacing and
/// terminator included, because the comparison's job is to decide and not
/// to edit. An absent or blank example is null, which is what the card
/// already did with it through `Rec.s`, and an example beside a missing
/// form stays, because then it is the only sentence the record has.
String? distinctExample(String? form, String? example, {String? lang}) {
  if (example == null || example.trim().isEmpty) return null;
  return sameDisplayedText(form, example, lang: lang) ? null : example;
}

/// The language tag an intended-meaning note should be laid out in.
///
/// The exercise generator splits a trailing parenthetical off
/// `example_wrong` into `intended_meaning_note` (without the brackets), and
/// most of those notes really are Arabic: `المقصود: نحيف`. Most is not all.
/// Measured over the 81 content files on 2026-12-19, 598 of 3,560 trailing
/// notes are not Arabic at all — `= real`, `meaning: tall`, stage directions
/// in the target language — and the exercise card rendered every one of them
/// with a hardcoded `ar` tag, which laid Latin text out right to left.
///
/// The record declares no language for the note itself, but the prompt does
/// carry `l1`, the language the record glosses in, so the note's own script
/// chooses between the two real candidates instead of inventing a third.
/// That choice matters most where script alone cannot speak: all 165 notes
/// on Arabic-script targets in the measured content are Arabic glosses, not
/// Persian, Urdu or Shahmukhi text, so tagging them with the target would
/// call Arabic Urdu. Direction would survive that mistake today, because
/// `Directed` only reads direction, and a font or a voice would not. A note
/// whose script matches neither candidate gets an undetermined tag that
/// carries only its direction (`und-Arab` or `und`), never a guessed
/// language. A declared tag, if the generator ever ships one, wins over all
/// of this, which is also the only way a future target-language note in
/// Arabic script can say so.
String intendedMeaningNoteTag(
  String note, {
  required String targetTag,
  required bool targetWritesArabicScript,
  String? glossTag,
  bool glossWritesArabicScript = false,
  String? declaredTag,
}) {
  final declared = declaredTag?.trim();
  if (declared != null && declared.isNotEmpty) return declared;
  final gloss = glossTag?.trim();
  if (RegExp(r'\p{Script=Arabic}', unicode: true).hasMatch(note)) {
    if (gloss != null && gloss.isNotEmpty && glossWritesArabicScript) return gloss;
    return targetWritesArabicScript ? targetTag : 'und-Arab';
  }
  if (!targetWritesArabicScript) return targetTag;
  if (gloss != null && gloss.isNotEmpty && !glossWritesArabicScript) return gloss;
  return 'und';
}
