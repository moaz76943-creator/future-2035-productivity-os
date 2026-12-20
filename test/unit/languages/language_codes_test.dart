import 'package:flutter_test/flutter_test.dart';
import 'package:future_os/app/localization/app_locales.dart';
import 'package:future_os/features/languages/domain/language_codes.dart';

/// INTEGRATION_PLAN step 0: no code folds a dialect to its base language
/// except the old topic packs, which say so in their field name.
void main() {
  test('dialects keep their own content code', () {
    expect(contentCodeForTag('en-GB'), 'en_GB');
    expect(contentCodeForTag('en-US'), 'en_US');
    expect(contentCodeForTag('es-419'), 'es_419');
    expect(contentCodeForTag('fr-CA'), 'fr_CA');
    expect(contentCodeForTag('pt-PT'), 'pt_PT');
    expect(contentCodeForTag('de'), 'de');
  });

  test('the exceptions are the counted ones', () {
    expect(contentCodeForTag('pt-BR'), 'pt');
    expect(contentCodeForTag('zh-CN'), 'zh');
    expect(contentCodeForTag('zh-TW'), 'zh_Hant');
    expect(contentCodeForTag('hi-IN'), 'hi');
    expect(contentCodeForTag('tg-TJ'), 'tg-TJ');
    expect(contentCodeForTag('pa-Arab-PK'), 'pa-Arab-PK');
  });

  test('only the old packs fall back to the base language', () {
    expect(legacyPackCode('en-GB'), 'en');
    expect(legacyPackCode('pt-PT'), 'pt');
    expect(legacyPackCode('zh-TW'), 'zh_Hant');
    // Identity never uses that field, so these stay different languages.
    expect(sameLearningLanguage('en', 'en-GB'), isFalse);
    expect(sameLearningLanguage('pa', 'pa-Arab-PK'), isFalse);
    expect(sameLearningLanguage('zh-TW', 'zh_Hant'), isTrue);
    expect(sameLearningLanguage('pt-BR', 'pt'), isTrue);
  });

  test('speech always gets the full tag', () {
    // The script guesser would read these as Arabic and Russian.
    expect(codesForTag('pa-Arab-PK').speech, 'pa-Arab-PK');
    expect(codesForTag('tg-TJ').speech, 'tg-TJ');
    expect(codesForTag('ceb').speech, 'ceb');
  });

  test('hand rules do not speak for a variety they were not written for', () {
    expect(codesForTag('es').handRules, 'es');
    expect(codesForTag('es-419').handRules, isNull);
    expect(codesForTag('en-AU').handRules, 'en');
    expect(codesForTag('de').handRules, isNull);
  });

  test('every registered language has its own content code', () {
    // The guard that keeps step 0 done: a future language whose content
    // code collides with another one fails here, not on a user's phone.
    final byContent = <String, String>{};
    for (final l in AppLocales.all) {
      final c = codesForTag(l.tag);
      expect(c.content, isNotEmpty, reason: l.tag);
      expect(c.taxonomyNames, isNotEmpty, reason: l.tag);
      expect(c.speech, l.tag, reason: l.tag);
      final other = byContent[c.content];
      expect(other, isNull, reason: '${l.tag} and $other share content ${c.content}');
      byContent[c.content] = l.tag;
    }
    expect(byContent.length, AppLocales.all.length);
  });

  test('topic titles never come from the wrong script', () {
    expect(codesForTag('pa').taxonomyNames, 'pa');
    expect(codesForTag('pa-Arab-PK').taxonomyNames, 'pa_Arab');
    expect(codesForTag('nn').taxonomyNames, 'nn');
    expect(codesForTag('en-AU').taxonomyNames, 'en');
    expect(codesForTag('es-419').taxonomyNames, 'es');
  });
}
