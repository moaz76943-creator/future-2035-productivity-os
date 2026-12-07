import 'conjugation.dart';

/// Arabic: a plain three-letter root (form I, no diacritics) takes the past suffixes
/// (تُ، تَ، ... ) and the present prefixes (أ، ت، ي، ن). Other verb shapes return null for now:
/// the owner agrees the rest of the Arabic rules before they are added.
class ArabicRules implements ConjugationRules {
  const ArabicRules();

  @override
  List<String> get tenses => const ['past', 'present'];

  @override
  List<String>? conjugate(String lemma, String tense) {
    // The lemma is the 3rd person past: exactly three letters, no spaces.
    if (!RegExp(r'^[ء-ي]{3}$').hasMatch(lemma)) return null;
    switch (tense) {
      case 'past':
        // I, you (m.), he, we, you (pl.), they
        return ['${lemma}ت', '${lemma}ت', lemma, '${lemma}نا', '${lemma}تم', '${lemma}وا'];
      case 'present':
        return ['أ$lemma', 'ت$lemma', 'ي$lemma', 'ن$lemma', 'ت${lemma}ون', 'ي${lemma}ون'];
    }
    return null;
  }
}
