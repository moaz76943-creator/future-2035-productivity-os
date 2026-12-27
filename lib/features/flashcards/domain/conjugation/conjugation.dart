import '../../../languages/domain/language_codes.dart';
import 'ar_rules.dart';
import 'en_rules.dart';
import 'es_rules.dart';
import 'fr_rules.dart';

/// Verb forms made from the root plus a small rule set per language; nothing is stored word by word.
/// Irregular verbs are the only explicit data (their own tables in each `*_rules.dart`).
/// Pronoun labels are the person slots: 0 I, 1 you, 2 he/she, 3 we, 4 you (pl.), 5 they.
abstract interface class ConjugationRules {
  /// Heading, tense names and person labels in the verb's own language (no app strings needed).
  String get title;
  Map<String, String> get tenseLabels;
  List<String> get pronouns;

  /// Tenses the language offers, in display order ('present', 'past', 'imperative' ...).
  List<String> get tenses;

  /// The six forms of [lemma] in [tense] (slot order above), or null when the rules cannot tell
  /// (so the app shows nothing instead of a wrong form).
  List<String>? conjugate(String lemma, String tense);
}

const _rules = <String, ConjugationRules>{
  'en': EnglishRules(),
  'es': SpanishRules(),
  'fr': FrenchRules(),
  'ar': ArabicRules(),
};

/// Languages that have rules so far (more are added only after the owner agrees the rules).
Iterable<String> get conjugationLanguages => _rules.keys;

/// The hand rules that may speak for [lang], by tag. Spanish rules conjugate
/// vosotros, so they no longer answer for es-419 just because the base code
/// matches; the verb data in content-v2 carries every variety's own tables.
ConjugationRules? conjugationRulesFor(String lang) => _rules[codesForTag(lang).handRules];

/// Forms of [lemma] in [tense] for [lang], or null.
List<String>? conjugate(String lang, String lemma, String tense) =>
    conjugationRulesFor(lang)?.conjugate(lemma.trim().toLowerCase(), tense);
