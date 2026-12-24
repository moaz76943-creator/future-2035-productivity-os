import 'package:flutter_test/flutter_test.dart';
import 'package:future_os/features/languages/domain/code_labels.dart';

/// The contract the label table owes every screen that reads it.
///
/// Nothing here counts entries or namespaces, because the table grows
/// whenever the content learns a new code — the numbers variants, the
/// appendix groups and the letters usage arrived together on 2026-12-19 —
/// and a test with a hand-written total would turn red at each legitimate
/// addition until somebody stopped reading it. The table is walked as it
/// stands instead, through [codeLabelCodes], so an addition is covered the
/// day it lands and a break is still a break: a namespace that loses its
/// codes, an entry that loses one of its languages, or a code that reaches
/// the learner as our bookkeeping.
void main() {
  group('the table as it stands', () {
    test('every namespace carries codes, and every code answers in both '
        'languages or in neither', () {
      expect(codeLabelCodes.isEmpty, isFalse);
      for (final entry in codeLabelCodes.entries) {
        final namespace = entry.key;
        expect(entry.value.isEmpty, isFalse, reason: '$namespace carries no codes');
        for (final code in entry.value) {
          final en = codeLabel(namespace, code, 'en');
          final ar = codeLabel(namespace, code, 'ar');
          // A code that means we do not know is absent in both languages.
          // One language alone would show an Arabic learner a heading an
          // English learner never sees, or the other way round.
          expect(en == null, ar == null, reason: '$namespace/$code speaks one language');
          for (final label in [en, ar]) {
            if (label == null) continue;
            expect(label.trim(), label, reason: '$namespace/$code is padded');
            expect(label.isEmpty, isFalse, reason: '$namespace/$code is blank');
            // The underscore is the shape of a code, and no name we show a
            // learner has one. This is what catches a label that was never
            // written and quietly fell back to the code itself.
            expect(label, isNot(contains('_')), reason: '$namespace/$code shows its code');
            expect(
              label.toLowerCase(),
              isNot('unknown'),
              reason: '$namespace/$code names our ignorance',
            );
          }
        }
      }
    });

    test('a code the table cannot name is absence, in every namespace', () {
      for (final namespace in codeLabelCodes.keys) {
        expect(codeLabel(namespace, 'no_such_code', 'ar'), isNull, reason: namespace);
        expect(codeLabel(namespace, 'no_such_code', 'en'), isNull, reason: namespace);
        expect(codeLabel(namespace, null, 'ar'), isNull, reason: namespace);
      }
      expect(codeLabel('no_such_namespace', 'f', 'ar'), isNull);
    });
  });

  group('the witnesses the screens depend on', () {
    test('Arabic speaks for ar, English for everything else', () {
      // The content explains itself in two languages, so a German meaning
      // language reads the English heading rather than nothing.
      final ar = codeLabel('gender', 'f', 'ar');
      final en = codeLabel('gender', 'f', 'en');
      expect(ar, isNotNull);
      expect(en, isNotNull);
      expect(ar, isNot(en));
      expect(ar, isNot('f'));
      expect(en, isNot('f'));
      expect(codeLabel('gender', 'f', 'de'), en);
      expect(codeLabel('gender', 'f', 'en_GB'), en);
    });

    test('what we do not know, and what is ordinary, say nothing', () {
      // A family member whose relation nobody recorded, and a letter that
      // is simply common: both are absence on screen, not a heading.
      expect(codeLabel('family_relation', 'UNKNOWN', 'ar'), isNull);
      expect(codeLabel('family_relation', 'unknown', 'en'), isNull);
      expect(codeLabel('letters_usage', 'common', 'ar'), isNull);
      expect(codeLabel('letters_usage', 'rare', 'ar'), isNotNull);
    });

    test('the namespaces the numbers and letters screens read are named', () {
      // One witness each, because these are the codes whose absence was
      // invisible: a variant with no name simply showed its form alone, and
      // an appendix group with no name lost the heading its note sat under.
      for (final (namespace, code) in const [
        ('numbers_variant', 'digital'),
        ('numbers_variant', 'classifier'),
        ('numbers_sub', 'eur_coins'),
        ('numbers_sub', 'zar_cash_rounding'),
        ('numbers_sub', 'cardinal'),
        ('letters_usage', 'uncommon'),
        ('synonyms', 'synonym'),
        ('synonyms', 'antonym'),
      ]) {
        expect(codeLabel(namespace, code, 'ar'), isNotNull, reason: '$namespace/$code');
        expect(codeLabel(namespace, code, 'en'), isNotNull, reason: '$namespace/$code');
      }
    });

    test('a caption drops the codes with no name', () {
      expect(codeCaption([null, '', 'x']), 'x');
      expect(codeCaption([null, '']), isNull);
      expect(codeCaption(const []), isNull);
      expect(codeCaption(['a', null, 'b']), 'a · b');
    });
  });
}
