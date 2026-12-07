import 'conjugation.dart';

/// English: present adds -s (-es after s, sh, ch, x, z, o; y -> ies) for he/she; past adds -ed.
/// Irregular past forms and "be" are explicit.
class EnglishRules implements ConjugationRules {
  const EnglishRules();

  static const _past = {
    'go': 'went', 'have': 'had', 'do': 'did', 'make': 'made', 'take': 'took', 'see': 'saw',
    'come': 'came', 'give': 'gave', 'eat': 'ate', 'drink': 'drank', 'write': 'wrote',
    'read': 'read', 'say': 'said', 'know': 'knew', 'think': 'thought', 'buy': 'bought',
    'sit': 'sat', 'run': 'ran', 'speak': 'spoke', 'sleep': 'slept', 'find': 'found',
  };

  @override
  String get title => 'Conjugation';

  @override
  Map<String, String> get tenseLabels => const {'present': 'Present', 'past': 'Past'};

  @override
  List<String> get pronouns => const ['I', 'you', 'he / she', 'we', 'you', 'they'];

  @override
  List<String> get tenses => const ['present', 'past'];

  @override
  List<String>? conjugate(String lemma, String tense) {
    if (lemma.isEmpty || lemma.contains(' ')) return null;
    if (lemma == 'be') {
      return switch (tense) {
        'present' => const ['am', 'are', 'is', 'are', 'are', 'are'],
        'past' => const ['was', 'were', 'was', 'were', 'were', 'were'],
        _ => null,
      };
    }
    switch (tense) {
      case 'present':
        final third = switch (lemma) {
          'have' => 'has',
          'go' => 'goes',
          'do' => 'does',
          _ => _third(lemma),
        };
        return [for (var i = 0; i < 6; i++) i == 2 ? third : lemma];
      case 'past':
        final p = _past[lemma] ?? _regularPast(lemma);
        return List.filled(6, p);
    }
    return null;
  }

  static String _third(String v) {
    if (RegExp(r'(s|sh|ch|x|z|o)$').hasMatch(v)) return '${v}es';
    if (RegExp(r'[^aeiou]y$').hasMatch(v)) return '${v.substring(0, v.length - 1)}ies';
    return '${v}s';
  }

  static String _regularPast(String v) {
    if (v.endsWith('e')) return '${v}d';
    if (RegExp(r'[^aeiou]y$').hasMatch(v)) return '${v.substring(0, v.length - 1)}ied';
    return '${v}ed';
  }

}
