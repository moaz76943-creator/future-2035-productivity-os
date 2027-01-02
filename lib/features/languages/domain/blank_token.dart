import '../../../core/text/apostrophe_fold.dart';

/// [text] with the first whole-token occurrence of [token] blanked, or null
/// when the token only appears inside other words. Letters, combining marks
/// and the apostrophe itself count as word characters in every script here;
/// digits and the rest of the punctuation do not.
///
/// The search folds apostrophe encodings on both sides in the record's
/// language, the way `lessonChoice` compares options, and cuts from the
/// original. A record's two fields can come from two tools — Belarusian
/// verbs already hold both encodings inside one section, and re-encoding a
/// preposition's example alone used to lose 23 measured questions whose
/// adposition kept the other keyboard's mark (`jusqu'à` against
/// `jusqu’à`). The fold replaces one code unit with one, so an index into
/// the folded text is an index into the record's own spelling, and the
/// printed sentence comes back exactly as written outside the blank.
///
/// Only the encoding folds. Presence and position still count, so an example
/// without the mark never proves a form that has it, and Uzbek's two marks
/// stay letters under their own language instead of becoming punctuation.
/// The boundary check reads the folded text for the same reason: U+02BC is
/// a letter to Unicode and `'` is punctuation, so checking the original let
/// the encoding alone decide whether a mark joined two words. The folded
/// mark counts as joining them, which the content needed anyway — the one
/// shipped pair it changes is PRP0005-uk, where `від` was blanked inside
/// `від'їхав` and the real preposition later in the sentence was never
/// asked about.
String? blankToken(String text, String token, {String? lang}) {
  if (token.isEmpty) return null;
  final haystack = foldApostrophes(text, lang: lang);
  final needle = foldApostrophes(token, lang: lang);
  final word = RegExp(r"[\p{L}\p{M}']", unicode: true);
  var from = 0;
  while (true) {
    final i = haystack.indexOf(needle, from);
    if (i < 0) return null;
    final before = i == 0 ? '' : haystack[i - 1];
    final end = i + needle.length;
    final after = end >= haystack.length ? '' : haystack[end];
    if (!word.hasMatch(before) && !word.hasMatch(after)) {
      return '${text.substring(0, i)}___${text.substring(end)}';
    }
    from = i + 1;
  }
}
