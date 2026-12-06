import 'package:flutter_test/flutter_test.dart';
import 'package:future_os/features/flashcards/domain/world_languages.dart';

void main() {
  group('worldLanguages', () {
    test('contains expected entries', () {
      expect(worldLanguages['en'], 'English');
      expect(worldLanguages['de'], 'Deutsch');
      expect(worldLanguages['zh'], '中文');
      expect(worldLanguages['ar'], 'العربية');
      expect(worldLanguages.length, greaterThan(100));
    });

    test('all keys are lowercase', () {
      for (final key in worldLanguages.keys) {
        expect(key, key.toLowerCase());
      }
    });

    test('all values are non-empty', () {
      for (final value in worldLanguages.values) {
        expect(value, isNotEmpty);
      }
    });
  });

  group('languageCode', () {
    test('extracts base code from simple tag', () {
      expect(languageCode('en'), 'en');
      expect(languageCode('de'), 'de');
    });

    test('extracts base code from hyphenated tag', () {
      expect(languageCode('en-US'), 'en');
      expect(languageCode('pt-BR'), 'pt');
      expect(languageCode('zh-CN'), 'zh');
    });

    test('extracts base code from underscore tag', () {
      expect(languageCode('en_US'), 'en');
      expect(languageCode('zh_Hant_TW'), 'zh');
    });

    test('handles mixed separators', () {
      expect(languageCode('en-US_POSIX'), 'en');
    });

    test('lowercases the result', () {
      expect(languageCode('EN-us'), 'en');
      expect(languageCode('ZH-Hant'), 'zh');
    });

    test('handles empty string', () {
      expect(languageCode(''), '');
    });
  });

  group('languageRegion', () {
    test('returns region for hyphenated tag', () {
      expect(languageRegion('en-US'), 'US');
      expect(languageRegion('pt-BR'), 'BR');
      expect(languageRegion('zh-CN'), 'CN');
    });

    test('returns region for underscore tag', () {
      expect(languageRegion('en_US'), 'US');
      expect(languageRegion('zh_Hant_TW'), 'TW');
    });

    test('returns empty for language-only tag', () {
      expect(languageRegion('en'), '');
      expect(languageRegion('de'), '');
    });

    test('returns empty for tag with script but no region', () {
      expect(languageRegion('zh_Hant'), '');
    });

    test('uppercases the region', () {
      expect(languageRegion('en-us'), 'US');
      expect(languageRegion('pt_br'), 'BR');
    });

    test('handles numeric region codes', () {
      expect(languageRegion('en-001'), '001');
    });

    test('ignores non-region parts', () {
      expect(languageRegion('zh-Hant-CN'), 'CN');
      expect(languageRegion('sr-Latn-RS'), 'RS');
    });

    test('handles empty string', () {
      expect(languageRegion(''), '');
    });
  });

  group('languageDisplayName', () {
    test('returns endonym for known code with no local name', () {
      expect(languageDisplayName('de'), 'Deutsch');
      expect(languageDisplayName('fr'), 'Français');
      expect(languageDisplayName('ja'), '日本語');
    });

    test('includes region when present', () {
      expect(languageDisplayName('de-AT'), 'Deutsch (AT)');
      expect(languageDisplayName('pt-BR'), 'Português (BR)');
      expect(languageDisplayName('en-US'), 'English (US)');
    });

    test('returns tag for unknown code', () {
      expect(languageDisplayName('xx'), 'xx');
      expect(languageDisplayName('xx-YY'), 'xx-YY');
    });

    test('handles empty localLanguageNames (default)', () {
      // localLanguageNames is const {} by default
      expect(languageDisplayName('es'), 'Español');
      expect(languageDisplayName('es-MX'), 'Español (MX)');
    });
  });

  group('languageSearchText', () {
    test('is lowercased', () {
      final result = languageSearchText('de-AT');
      expect(result, result.toLowerCase());
    });

    test('contains display name', () {
      final result = languageSearchText('de');
      expect(result, contains('deutsch'));
    });

    test('contains endonym', () {
      final result = languageSearchText('de');
      expect(result, contains('deutsch'));
    });

    test('contains tag', () {
      final result = languageSearchText('de-AT');
      expect(result, contains('de-at'));
    });

    test('contains language code', () {
      final result = languageSearchText('de-AT');
      expect(result, contains('de'));
    });

    test('works for various languages', () {
      expect(languageSearchText('en'), contains('english'));
      expect(languageSearchText('zh'), contains('中文'.toLowerCase()));
      expect(languageSearchText('ar'), contains('العربية'.toLowerCase()));
      expect(languageSearchText('ja'), contains('日本語'.toLowerCase()));
    });

    test('handles unknown codes', () {
      final result = languageSearchText('xx-YY');
      expect(result, contains('xx-yy'));
      expect(result, contains('xx'));
    });
  });
}
