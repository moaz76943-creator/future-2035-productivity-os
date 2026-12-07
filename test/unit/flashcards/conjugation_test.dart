import 'package:flutter_test/flutter_test.dart';
import 'package:future_os/features/flashcards/domain/conjugation/conjugation.dart';

void main() {
  test('english: rules, spelling and explicit irregulars', () {
    expect(conjugate('en', 'walk', 'present'), ['walk', 'walk', 'walks', 'walk', 'walk', 'walk']);
    expect(conjugate('en', 'study', 'present')![2], 'studies');
    expect(conjugate('en', 'watch', 'present')![2], 'watches');
    expect(conjugate('en', 'play', 'past')!.first, 'played');
    expect(conjugate('en', 'love', 'past')!.first, 'loved');
    expect(conjugate('en', 'go', 'past')!.first, 'went');
    expect(conjugate('en', 'be', 'present')!.first, 'am');
  });

  test('spanish: regular endings and irregular table', () {
    expect(conjugate('es', 'hablar', 'present'), [
      'hablo', 'hablas', 'habla', 'hablamos', 'habláis', 'hablan',
    ]);
    expect(conjugate('es', 'comer', 'past')![2], 'comió');
    expect(conjugate('es', 'vivir', 'present')![3], 'vivimos');
    expect(conjugate('es', 'ser', 'present')![0], 'soy');
    expect(conjugate('es', 'xyz', 'present'), isNull);
  });

  test('french: er / ir / re and être', () {
    expect(conjugate('fr', 'parler', 'present')![3], 'parlons');
    expect(conjugate('fr', 'finir', 'present')![2], 'finit');
    expect(conjugate('fr', 'vendre', 'present')![2], 'vend');
    expect(conjugate('fr', 'finir', 'past')![0], 'finissais');
    expect(conjugate('fr', 'être', 'present')![0], 'suis');
  });

  test('arabic: plain three-letter roots only; others are left out, not guessed', () {
    expect(conjugate('ar', 'كتب', 'past')!.first, 'كتبت');
    expect(conjugate('ar', 'كتب', 'present')![2], 'يكتب');
    expect(conjugate('ar', 'استخرج', 'past'), isNull);
    expect(conjugate('de', 'machen', 'present'), isNull);
    expect(conjugationLanguages, containsAll(['en', 'es', 'fr', 'ar']));
  });

  test('every language has a title, tense names and six person labels', () {
    for (final l in conjugationLanguages) {
      final r = conjugationRulesFor(l)!;
      expect(r.title, isNotEmpty);
      expect(r.pronouns, hasLength(6));
      for (final t in r.tenses) {
        expect(r.tenseLabels[t], isNotNull, reason: '$l $t');
      }
    }
  });
}
