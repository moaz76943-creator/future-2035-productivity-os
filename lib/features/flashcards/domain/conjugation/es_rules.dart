import 'conjugation.dart';

/// Spanish: regular -ar / -er / -ir endings for the present and the preterite; the verbs that do
/// not follow them (ser, estar, ir, tener, hacer) are explicit.
class SpanishRules implements ConjugationRules {
  const SpanishRules();

  static const _irregular = <String, Map<String, List<String>>>{
    'ser': {
      'present': ['soy', 'eres', 'es', 'somos', 'sois', 'son'],
      'past': ['fui', 'fuiste', 'fue', 'fuimos', 'fuisteis', 'fueron'],
    },
    'estar': {
      'present': ['estoy', 'estás', 'está', 'estamos', 'estáis', 'están'],
      'past': ['estuve', 'estuviste', 'estuvo', 'estuvimos', 'estuvisteis', 'estuvieron'],
    },
    'ir': {
      'present': ['voy', 'vas', 'va', 'vamos', 'vais', 'van'],
      'past': ['fui', 'fuiste', 'fue', 'fuimos', 'fuisteis', 'fueron'],
    },
    'tener': {
      'present': ['tengo', 'tienes', 'tiene', 'tenemos', 'tenéis', 'tienen'],
      'past': ['tuve', 'tuviste', 'tuvo', 'tuvimos', 'tuvisteis', 'tuvieron'],
    },
    'hacer': {
      'present': ['hago', 'haces', 'hace', 'hacemos', 'hacéis', 'hacen'],
      'past': ['hice', 'hiciste', 'hizo', 'hicimos', 'hicisteis', 'hicieron'],
    },
  };
  static const _present = {
    'ar': ['o', 'as', 'a', 'amos', 'áis', 'an'],
    'er': ['o', 'es', 'e', 'emos', 'éis', 'en'],
    'ir': ['o', 'es', 'e', 'imos', 'ís', 'en'],
  };
  static const _preterite = {
    'ar': ['é', 'aste', 'ó', 'amos', 'asteis', 'aron'],
    'er': ['í', 'iste', 'ió', 'imos', 'isteis', 'ieron'],
    'ir': ['í', 'iste', 'ió', 'imos', 'isteis', 'ieron'],
  };

  @override
  String get title => 'Conjugación';

  @override
  Map<String, String> get tenseLabels => const {'present': 'Presente', 'past': 'Pretérito'};

  @override
  List<String> get pronouns => const ['yo', 'tú', 'él / ella', 'nosotros', 'vosotros', 'ellos'];

  @override
  List<String> get tenses => const ['present', 'past'];

  @override
  List<String>? conjugate(String lemma, String tense) {
    if (_irregular[lemma]?[tense] case final forms?) return forms;
    if (lemma.length < 3 || lemma.contains(' ')) return null;
    final end = lemma.substring(lemma.length - 2);
    final table = switch (tense) {
      'present' => _present[end],
      'past' => _preterite[end],
      _ => null,
    };
    if (table == null) return null;
    final stem = lemma.substring(0, lemma.length - 2);
    return [for (final e in table) '$stem$e'];
  }
}
