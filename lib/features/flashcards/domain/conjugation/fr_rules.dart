import 'conjugation.dart';

/// French: regular -er, -ir (finir type) and -re verbs in the present and the imperfect;
/// être, avoir, aller and faire are explicit.
class FrenchRules implements ConjugationRules {
  const FrenchRules();

  static const _irregular = <String, Map<String, List<String>>>{
    'être': {
      'present': ['suis', 'es', 'est', 'sommes', 'êtes', 'sont'],
      'past': ['étais', 'étais', 'était', 'étions', 'étiez', 'étaient'],
    },
    'avoir': {
      'present': ['ai', 'as', 'a', 'avons', 'avez', 'ont'],
      'past': ['avais', 'avais', 'avait', 'avions', 'aviez', 'avaient'],
    },
    'aller': {
      'present': ['vais', 'vas', 'va', 'allons', 'allez', 'vont'],
      'past': ['allais', 'allais', 'allait', 'allions', 'alliez', 'allaient'],
    },
    'faire': {
      'present': ['fais', 'fais', 'fait', 'faisons', 'faites', 'font'],
      'past': ['faisais', 'faisais', 'faisait', 'faisions', 'faisiez', 'faisaient'],
    },
  };
  static const _imperfect = ['ais', 'ais', 'ait', 'ions', 'iez', 'aient'];

  /// "past" here is the imperfect (one simple past form for every verb).
  @override
  String get title => 'Conjugaison';

  @override
  Map<String, String> get tenseLabels => const {'present': 'Présent', 'past': 'Imparfait'};

  @override
  List<String> get pronouns => const ['je', 'tu', 'il / elle', 'nous', 'vous', 'ils'];

  @override
  List<String> get tenses => const ['present', 'past'];

  @override
  List<String>? conjugate(String lemma, String tense) {
    if (_irregular[lemma]?[tense] case final forms?) return forms;
    if (lemma.length < 4 || lemma.contains(' ')) return null;
    final type = lemma.endsWith('er')
        ? 'er'
        : lemma.endsWith('ir')
        ? 'ir'
        : lemma.endsWith('re')
        ? 're'
        : null;
    if (type == null) return null;
    final stem = lemma.substring(0, lemma.length - 2);
    if (tense == 'past') {
      final base = type == 'ir' ? '${stem}iss' : stem;
      return [for (final e in _imperfect) '$base$e'];
    }
    if (tense != 'present') return null;
    final ends = switch (type) {
      'er' => ['e', 'es', 'e', 'ons', 'ez', 'ent'],
      'ir' => ['is', 'is', 'it', 'issons', 'issez', 'issent'],
      _ => ['s', 's', '', 'ons', 'ez', 'ent'],
    };
    return [for (final e in ends) '$stem$e'];
  }
}
