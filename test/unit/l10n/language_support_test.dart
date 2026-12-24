import 'dart:convert';
import 'dart:io';

import 'package:cupertino_ui/cupertino_ui.dart' show GlobalCupertinoLocalizations;
import 'package:flutter_test/flutter_test.dart';
import 'package:future_os/app/localization/app_locales.dart';
import 'package:future_os/app/localization/custom_date_data.dart';
import 'package:future_os/app/localization/fallback_localizations.dart';
import 'package:future_os/core/design_system/app_theme.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:material_ui/material_ui.dart';

/// What every language needs beyond its texts, checked against the real
/// libraries (tool/data/l10n_support.json must agree with them).
void main() {
  final support = jsonDecode(File('tool/data/l10n_support.json').readAsStringSync()) as Map;

  test('languages.json and its generated files agree', () async {
    final r = await Process.run('python3', ['tool/gen_languages.py', '--check']);
    expect(r.exitCode, 0, reason: '${r.stdout}${r.stderr}');
  });

  test('every language has date and number data', () async {
    await initializeDateFormatting();
    for (final l in AppLocales.all) {
      final custom = customDatesFor(l.intlLocale);
      if (custom != null) {
        // nn, ceb, tg and Shahmukhi Punjabi: intl has nothing for the first
        // three, and its `pa` data is the wrong script for the fourth.
        expect(custom.date(DateTime(2026, 1, 2)), contains(custom.monthsWide.first), reason: l.tag);
        expect(custom.parseCompact(custom.compact(DateTime(2026, 11, 16))), DateTime(2026, 11, 16));
        expect(custom.parseCompact('2026-02-31'), isNull, reason: l.tag);
        continue;
      }
      expect(DateFormat.localeExists(l.intlLocale), isTrue, reason: l.tag);
      expect(DateFormat.yMMMd(l.intlLocale).format(DateTime(2026, 1, 2)), isNotEmpty);
    }
  });

  test('direction follows the writing system, not the language', () {
    expect(AppLocales.byTag('pa')!.isRtl, isFalse);
    expect(AppLocales.byTag('pa-Arab-PK')!.isRtl, isTrue);
    expect(AppLocales.byTag('ar')!.isRtl, isTrue);
    expect(AppLocales.byTag('tg-TJ')!.isRtl, isFalse);
    expect(AppLocales.rtlDirectionKeys, contains('pa-Arab'));
    expect(AppLocales.rtlDirectionKeys, isNot(contains('pa')));
    // A phone that names the script is judged by the script.
    const keys = {'ar', 'pa-Arab'};
    expect(isRtlLocale(const Locale.fromSubtags(languageCode: 'pa', scriptCode: 'Guru'), keys), isFalse);
    expect(isRtlLocale(const Locale.fromSubtags(languageCode: 'ar', scriptCode: 'Arab'), keys), isTrue);
  });

  testWidgets('the four languages the framework lacks get their own texts', (tester) async {
    for (final tag in ['nn', 'ceb', 'tg-TJ', 'pa-Arab-PK']) {
      late BuildContext ctx;
      await tester.pumpWidget(
        Localizations(
          locale: AppLocales.byTag(tag)!.locale,
          delegates: AppLocales.delegates.skip(1).toList(),
          child: Builder(
            builder: (c) {
              ctx = c;
              return const SizedBox();
            },
          ),
        ),
      );
      await tester.pump();
      final m = MaterialLocalizations.of(ctx);
      // Never English, and for Shahmukhi never Gurmukhi (U+0A00-U+0A7F).
      expect(m.cancelButtonLabel, isNot('Cancel'), reason: tag);
      expect(m.backButtonTooltip, isNot('Back'), reason: tag);
      expect(m.formatMonthYear(DateTime(2026, 11)), isNot(contains('November')), reason: tag);
      expect(m.cancelButtonLabel.runes.any((r) => r >= 0x0A00 && r <= 0x0A7F), isFalse, reason: tag);
      expect(
        Directionality.of(ctx),
        tag == 'pa-Arab-PK' ? TextDirection.rtl : TextDirection.ltr,
        reason: tag,
      );
    }
  });

  test('tool/data/l10n_support.json matches the framework', () {
    final material = (support['material'] as List).cast<String>().toSet();
    final cupertino = (support['cupertino'] as List).cast<String>().toSet();
    for (final code in {
      ...material,
      'ckb',
      'ha',
      'yo',
      'so',
      ...AppLocales.all.map((l) => l.tag),
    }) {
      final locale = Locale(code.split('-').first);
      expect(
        GlobalMaterialLocalizations.delegate.isSupported(locale),
        material.contains(locale.languageCode),
        reason: 'Material $code: run python3 tool/gen_l10n_support_data.py',
      );
      expect(
        GlobalCupertinoLocalizations.delegate.isSupported(locale),
        cupertino.contains(locale.languageCode),
        reason: 'Cupertino $code: run python3 tool/gen_l10n_support_data.py',
      );
    }
  });

  testWidgets('a language Flutter lacks still works, right to left', (tester) async {
    for (final (code, dir) in [('ckb', TextDirection.rtl), ('ha', TextDirection.ltr)]) {
      late BuildContext ctx;
      await tester.pumpWidget(
        Localizations(
          locale: Locale(code),
          delegates: AppLocales.delegates.skip(1).toList(),
          child: Builder(
            builder: (c) {
              ctx = c;
              return const SizedBox();
            },
          ),
        ),
      );
      await tester.pump();
      expect(Directionality.of(ctx), dir, reason: code);
      expect(MaterialLocalizations.of(ctx).okButtonLabel, 'OK', reason: code);
    }
  });

  test('each writing system gets a font that has its letters', () {
    Locale tag(String t) => AppLocales.byTag(t)!.locale;
    expect(AppFonts.primaryFor(tag('ar')), AppFonts.arabic);
    expect(AppFonts.primaryFor(tag('en')), AppFonts.latin);
    expect(AppFonts.primaryFor(tag('hi-IN')), AppFonts.devanagari);
    // The bundled Arabic font lacks Persian and Urdu letters: the phone draws them.
    expect(AppFonts.primaryFor(tag('fa')), isNull);
    expect(AppFonts.primaryFor(tag('ur')), isNull);
    // Han characters look different per language.
    expect(AppFonts.primaryFor(tag('ja')), isNull);
    expect(AppFonts.fallbackFor(tag('ja')).first, contains('JP'));
    expect(AppFonts.fallbackFor(tag('ko')).first, contains('KR'));
    expect(AppFonts.fallbackFor(tag('zh-CN')).first, contains('SC'));
    // Joined and stacked scripts get no letter spacing and more line height.
    for (final t in ['ar', 'fa', 'ur', 'hi-IN', 'th', 'bn']) {
      expect(AppFonts.allowsTracking(tag(t)), isFalse, reason: t);
      expect(AppFonts.lineHeightFactor(tag(t)), greaterThan(1), reason: t);
    }
    expect(AppFonts.allowsTracking(tag('de')), isTrue);
  });

  test('phones get the variant made for their region, never another language', () {
    String pick(Locale l) => AppLocales.resolve(null, [l]).tag;
    expect(pick(const Locale('en', 'AU')), 'en-AU');
    expect(pick(const Locale('en', 'US')), 'en-US');
    expect(pick(const Locale('en', 'CA')), 'en-CA');
    expect(pick(const Locale('en', 'MT')), 'en-GB'); // written Maltese English is British
    expect(pick(const Locale('pa')), 'pa');
    expect(pick(const Locale('pa', 'PK')), 'pa-Arab-PK'); // no script named, still Shahmukhi
    expect(pick(const Locale('tg')), 'tg-TJ');
    expect(pick(const Locale('nn')), 'nn');
    expect(pick(const Locale('ceb')), 'ceb');
    expect(pick(const Locale('en')), 'en');
    expect(pick(const Locale('pt', 'BR')), 'pt-BR');
    expect(pick(const Locale('pt', 'PT')), 'pt-PT');
    expect(pick(const Locale('es', '419')), 'es-419');
    expect(pick(const Locale('es', 'MX')), 'es-419');
    expect(pick(const Locale('es', 'ES')), 'es');
    expect(pick(const Locale('fr', 'CA')), 'fr-CA');
    expect(pick(const Locale('fr', 'FR')), 'fr');
    expect(pick(const Locale('xx')), 'en');
    for (final l in AppLocales.all) {
      expect(AppLocales.forLocale(l.locale), same(l), reason: l.tag);
    }
  });

  test('every language is unique and complete', () {
    final tags = AppLocales.all.map((l) => l.tag).toList();
    expect(tags.toSet().length, tags.length);
    for (final l in AppLocales.all) {
      expect(l.nativeName.trim(), isNotEmpty);
      expect(l.englishName.trim(), isNotEmpty);
      expect(l.script, matches(RegExp(r'^[A-Z][a-z]{3}$')), reason: l.tag);
    }
  });
}
