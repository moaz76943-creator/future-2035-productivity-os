import 'package:flutter_test/flutter_test.dart';
import 'package:future_os/app/localization/app_locales.dart';
import 'package:future_os/features/languages/domain/content_manifest.dart';
import 'package:future_os/features/languages/presentation/learn_widgets.dart';
import 'package:future_os/features/languages/presentation/section_order.dart';
import 'package:future_os/l10n/gen/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// The wording half of the entrance change, measured on its own.
///
/// Position is a separate commit with its own tests, so either half can be
/// reverted without taking the other with it, and a later reading of which
/// one helped is not confounded by having shipped them as one lump.
void main() {
  test('the entrance names sentences, verbs and stories, not word lists', () {
    final en = lookupAppLocalizations(const Locale('en'));
    final line = learnEntranceSubtitle(en);
    expect(line, 'Words · Sentences · Verbs · Stories …');
    expect(line, isNot(en.wordPacksHint));
    expect(line.toLowerCase(), isNot(contains('word lists')));
  });

  test('the names are the ones the language screen itself shows', () {
    for (final code in ['en', 'ar', 'de']) {
      final l = lookupAppLocalizations(Locale(code));
      final line = learnEntranceSubtitle(l);
      for (final s in leadSections) {
        expect(line, contains(sectionName(l, s)), reason: '$code ${s.id}');
      }
      // Four names must not read as the whole module.
      expect(line.endsWith('…'), isTrue, reason: code);
    }
  });

  test('every registered language can say it without a new key', () {
    for (final lang in AppLocales.all) {
      final l = lookupAppLocalizations(Locale(lang.locale.languageCode));
      final names = [for (final s in leadSections) sectionName(l, s)];
      expect(names.every((n) => n.trim().isNotEmpty), isTrue, reason: lang.tag);
      // A repeated name would make the line read as three sections.
      expect(names.toSet(), hasLength(leadSections.length), reason: lang.tag);
      expect(learnEntranceSubtitle(l), isNot(l.wordPacksHint), reason: lang.tag);
    }
  });

  test('the lead list is four real sections, stories among them', () {
    expect(leadSections.toSet(), hasLength(4));
    expect(
      leadSections,
      containsAll([
        ContentSection.sentences,
        ContentSection.verbs,
        ContentSection.stories,
      ]),
    );
    expect(sectionsWithScreens, containsAll(leadSections));
  });
}
