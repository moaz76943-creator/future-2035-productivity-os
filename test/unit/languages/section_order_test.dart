import 'package:flutter_test/flutter_test.dart';
import 'package:future_os/features/languages/domain/content_manifest.dart';
import 'package:future_os/features/languages/presentation/language_screen.dart';
import 'package:future_os/features/languages/presentation/learn_widgets.dart';
import 'package:future_os/features/languages/presentation/section_order.dart';
import 'package:future_os/features/languages/presentation/section_router.dart';
import 'package:future_os/features/languages/presentation/stories_tracks.dart';
import 'package:future_os/l10n/gen/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// The position half of the entrance change (T08, T30), on its own.
///
/// Supported, available and shown are three facts here, and the tests keep
/// them apart: the enum supports, the manifest makes available, and the
/// display list shows. Search inside a language and pinning are not in this
/// batch, so nothing below pretends to cover them.
void main() {
  test('stories move from seventeenth to fourth and nothing else moves', () {
    final before = ContentSection.values;
    expect(before.indexOf(ContentSection.stories), 16, reason: 'the measured starting point');
    final shown = languageDisplaySections(voice: true);
    expect(shown.take(4), leadSections);
    expect(shown.indexOf(ContentSection.stories), 3);
    expect(shown.indexOf(ContentSection.sentences), 1);
    expect(shown.indexOf(ContentSection.verbs), 2);
    // The rest keep their old relative order, so a learner who knew where
    // idioms lived relative to grammar still does.
    expect(
      shown.skip(4),
      [for (final s in before) if (!leadSections.contains(s)) s],
    );
  });

  test('every supported section shows exactly once, with a name of its own', () {
    final l = lookupAppLocalizations(const Locale('en'));
    for (final voice in [true, false]) {
      final shown = languageDisplaySections(voice: voice);
      expect(shown.toSet(), hasLength(shown.length), reason: 'voice=$voice');
      expect(
        shown.toSet(),
        {
          for (final s in ContentSection.values)
            if (voice || s != ContentSection.listening) s,
        },
        reason: 'voice=$voice: only a voiceless listening row ever leaves',
      );
      for (final s in shown) {
        expect(sectionName(l, s).trim(), isNotEmpty, reason: s.id);
        expect(sectionsWithScreens, contains(s), reason: s.id);
      }
    }
  });

  test('a section this language does not have still shows, in its place', () {
    // Available is the manifest's answer, not the order's: a language with
    // only sentences keeps all eighteen rows, and the tiles say the reason.
    final m = ContentManifest.parse({
      'schema': 'content-v2',
      'languages': {
        'de': {
          'sentences': {'records': 5000, 'bytes': 1, 'raw_bytes': 2, 'sha256': 'a' * 64},
        },
      },
    });
    expect(m.of('de').keys, [ContentSection.sentences]);
    final shown = languageDisplaySections(voice: true);
    expect(shown, hasLength(ContentSection.values.length));
    expect(shown[3], ContentSection.stories, reason: 'absence does not reshuffle the page');
  });

  test('test data: a supported kind appears, an unsupported one cannot', () {
    // T30's pair lives in this fixture only. No product section was created
    // for the test: stories are the supported kind, and formal writing is a
    // stranger the parser must drop without a crash or a misread.
    final m = ContentManifest.parse({
      'schema': 'content-v2',
      'languages': {
        'de': {
          'stories': {'records': 13, 'bytes': 1, 'raw_bytes': 2, 'sha256': 'b' * 64},
          'formal_writing': {'records': 9, 'bytes': 1, 'raw_bytes': 2, 'sha256': 'c' * 64},
          'sentences': 'not even a map',
        },
      },
    });
    expect(m.of('de').keys, [ContentSection.stories]);
    expect(m.of('de')[ContentSection.stories]!.records, 13);
    expect(ContentSection.byId('formal_writing'), isNull);
    // A deep link or an old bookmark to the stranger lands on the language,
    // which explains itself, rather than on a blank page.
    expect(learnSectionPage('de', 'formal_writing', 'ar'), isA<LanguageScreen>());
    expect(learnSectionPage('de', 'stories', 'ar'), isA<StoriesScreen>());
  });

  test('every router id the display list can produce opens its own screen', () {
    for (final s in languageDisplaySections(voice: true)) {
      expect(
        learnSectionPage('de', s.id, 'ar'),
        isNot(isA<LanguageScreen>()),
        reason: '${s.id} must not fall through to the language page',
      );
    }
  });
}
