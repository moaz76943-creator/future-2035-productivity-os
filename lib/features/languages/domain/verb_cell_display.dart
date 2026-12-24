/// What a verb cell may honestly show, decided from the cell itself.
///
/// A cell carries a pronoun, a form and the full phrase somebody would
/// actually say, and the three do not always compose. Tamil defective
/// verbs keep a first-person pronoun above an inanimate form whose phrase
/// says "this", Latvian "have" puts the owner in the dative, Cebuano and
/// Filipino replace the free pronoun with a clitic, and a Korean polite
/// addressee may carry no pronoun at all because none exists that a
/// learner should imitate. Printing the pronoun over the form in those
/// cells teaches a combination the language does not say, while the
/// speaker button was already pronouncing the true phrase underneath it.
///
/// The rule shared with the exercise generator is that the cell carries
/// what may be displayed and the interface never assembles a pronoun and
/// a form from two fields on trust. A heading stays only when the phrase
/// itself proves the two belong together; otherwise the phrase stands
/// alone, exactly as it is spoken. Absence keeps its stated reason
/// (`null_reason`) instead of becoming a blank row.
///
/// Proof is textual, so it has honest limits. An attached particle keeps
/// its heading whether it is a Korean topic marker or a Hindi ergative,
/// because no string rule can tell those apart, and a dative built on the
/// pronoun's own stem (Malayalam നിങ്ങൾക്ക്) stays while a suppletive one
/// (Latvian man) does not. Both readings name the right person; what the
/// contract refuses is a pronoun the phrase has replaced outright.
library;

import '../../../core/text/apostrophe_fold.dart';
import 'record_access.dart';

/// How one cell should appear, and whether a check may ask about it.
///
/// [pronoun] is a heading only when the phrase supports it. [text] is the
/// form under that heading, or the whole phrase when it stands alone.
/// [reason] is the data's own explanation for a missing form or pronoun,
/// in Arabic, the language the tables write their notes in. [askable]
/// says whether "this pronoun, which form?" is a real question here.
typedef VerbCellDisplay = ({String? pronoun, String text, String? reason, bool askable});

/// [lang] is the table's tag where the caller knows it, and it only
/// reaches the comparison. Printed text comes back exactly as the record
/// spells it.
VerbCellDisplay verbCellDisplay(Rec cell, {String? lang}) {
  final pronoun = cell.s('pronoun');
  final form = cell.s('form');
  final phrase = cell.s('full_phrase');
  final reason = cell.s('null_reason');
  if (form == null) {
    return (pronoun: pronoun, text: '', reason: reason, askable: false);
  }
  if (pronoun == null) {
    // A stated absence, not missing data: Korean polite and formal
    // addressees have no pronoun worth imitating, so the bare phrase is
    // the lesson and the reason says why the row looks different.
    return (pronoun: null, text: phrase ?? form, reason: reason, askable: false);
  }
  if (phrase == null || _belongs(pronoun, form, phrase, cell.s('column') ?? '', lang)) {
    return (pronoun: pronoun, text: form, reason: null, askable: true);
  }
  return (pronoun: null, text: phrase, reason: reason, askable: false);
}

const _punctuation = '.!?。！？…،,;；:：、';

String _norm(String s) => s.replaceAll(RegExp(r'\s+'), ' ').trim();

String _strip(String s) {
  var out = _norm(s);
  while (out.isNotEmpty && _punctuation.contains(out[0])) {
    out = out.substring(1).trim();
  }
  while (out.isNotEmpty && _punctuation.contains(out[out.length - 1])) {
    out = out.substring(0, out.length - 1).trim();
  }
  return out;
}

List<String> _tokens(String s) => [
  for (final t in _strip(s).split(' '))
    if (_strip(t).isNotEmpty) _strip(t),
];

/// Whether [phrase] proves [pronoun] and [form] belong to each other.
///
/// Apostrophe encodings fold first, in the table's language, because the
/// three fields are only as consistent as the tool that last touched one
/// of them. Measured 2026-12-19 over all 29,103 cells carrying a mark: no
/// cell mixes encodings today, but Belarusian verbs already hold 148 cells
/// in U+2019 beside 94 in U+0027 and Finnish 22 beside 10, and
/// re-encoding one field of those real cells flips 10,390 decisions —
/// the heading and the question both go. The elision rules below also
/// named two encodings by hand, so 4,752 French cells (j'accepte and its
/// kin) depended on French never settling on a third. Presence and
/// position still count, and Uzbek folds by position, so qoʻl never
/// proves itself with qol.
bool _belongs(String pronoun, String form, String phrase, String column, String? lang) {
  String norm(String s) => foldApostrophes(_norm(s), lang: lang);
  final p = norm(pronoun);
  final f = norm(form);
  final full = norm(phrase);
  if (_strip(full) == _strip('$p $f') || _strip(full) == _strip('$p$f')) return true;
  if (_strip(full).toLowerCase() == _strip(f).toLowerCase()) {
    // A bare imperative still needs its person label, because du, ihr and
    // Sie are the whole difference between the rows. A bare form in any
    // other column is impersonal or carries its person inside itself
    // (Estonian mulle meeldib, Kannada ಇದು ಒಳಗೊಂಡಿದೆ under "I"), and a
    // nominative heading over it would invent a subject.
    return column.contains('imperative');
  }
  return _pronounIn(p, full) && _formIn(f, full);
}

bool _pronounIn(String pronoun, String full) {
  // Scripts without spaces carry the pronoun inside the phrase itself.
  if (!_strip(full).contains(' ') && !pronoun.contains(' ') && full.contains(pronoun)) {
    return true;
  }
  final words = _tokens(full);
  final parts = _tokens(pronoun);
  if (parts.length > 1) {
    for (var i = 0; i + parts.length <= words.length; i++) {
      if (words.sublist(i, i + parts.length).join(' ') == parts.join(' ')) return true;
    }
    return false;
  }
  final p = parts.isEmpty ? pronoun : parts.first;
  for (final w in words) {
    if (w == p) return true;
    // An attached particle or postposition: Korean 나는, Hindi मैंने,
    // Malayalam നിങ്ങൾക്ക്. One ASCII letter is too weak to claim a word
    // by its first letter, so "I" never proves itself this way.
    final weak = p.length == 1 && p.codeUnitAt(0) < 128;
    if (!weak && w.startsWith(p) && w.length > p.length) return true;
    // Elision: French je before a vowel is j'accepte, not a new subject.
    if (p.length >= 2) {
      final stem = p.substring(0, p.length - 1);
      if (w.startsWith("$stem'") || w.startsWith('$stem’')) return true;
    }
  }
  return false;
}

bool _formIn(String form, String full) {
  if (!_strip(full).contains(' ')) {
    return _strip(full).toLowerCase().contains(_strip(form).toLowerCase());
  }
  // Word order belongs to the language: Czech moves the clitic (já se
  // přizpůsobuji), Cebuano puts the pronoun inside a longer form, and
  // Filipino says the verb first. The form's words being present is the
  // proof, not their sequence. Apostrophe tails count, so j'ai carries ai.
  final have = <String, int>{};
  void add(String w) => have[w] = (have[w] ?? 0) + 1;
  for (final w in _tokens(full)) {
    final lower = w.toLowerCase();
    add(lower);
    for (final mark in const ["'", '’']) {
      if (lower.contains(mark)) add(lower.split(mark).last);
    }
  }
  final need = <String, int>{};
  for (final w in _tokens(form)) {
    final lower = w.toLowerCase();
    need[lower] = (need[lower] ?? 0) + 1;
  }
  return need.entries.every((e) => (have[e.key] ?? 0) >= e.value);
}
