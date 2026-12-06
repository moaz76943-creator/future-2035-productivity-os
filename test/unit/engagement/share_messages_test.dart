import 'package:flutter_test/flutter_test.dart';
import 'package:future_os/features/engagement/presentation/engagement_share.dart';
import 'package:future_os/l10n/gen/app_localizations.dart';
import 'package:future_os/l10n/gen/app_localizations_ar.dart';
import 'package:future_os/l10n/gen/app_localizations_en.dart';
import 'package:future_os/shared/share_text.dart';

void main() {
  final en = AppLocalizationsEn();
  final ar = AppLocalizationsAr();

  test('every share message ends with the official store link', () {
    for (final l in [en, ar]) {
      for (final t in [
        achievementShareText(l, 25),
        streakShareText(l, 7),
        weeklyShareText(l, '3 h'),
        generalShareText(l),
        challengeShareText(l),
        notesShareText(l, 'x'),
        tasksShareText(l),
        goalsShareText(l),
        soundsShareText(l),
      ]) {
        expect(t.endsWith('\n$appDownloadLink'), isTrue);
      }
    }
  });

  test('weekly message carries the time and never a placeholder', () {
    final t = weeklyShareText(en, '5 h 20 min');
    expect(t, contains('5 h 20 min'));
    expect(t, isNot(contains('{')));
    expect(weeklyShareText(ar, '2 h'), contains('2 h'));
  });

  test('achievement minutes below one are shown as one', () {
    expect(achievementShareText(en, 0), contains('1-minute'));
  });

  test('screen invitations read well in every language and keep user content out', () async {
    for (final locale in AppLocalizations.supportedLocales) {
      final l10n = await AppLocalizations.delegate.load(locale);
      final texts = {
        'tasks': tasksShareText(l10n),
        'goals': goalsShareText(l10n),
        'sounds': soundsShareText(l10n),
      };
      for (final e in texts.entries) {
        final why = '${e.key} in $locale';
        final lines = e.value.split('\n');
        // One invitation line, one link line: nothing else travels with it.
        expect(lines, hasLength(3), reason: why);
        expect(lines.last, appDownloadLink, reason: why);
        expect(lines.first, contains('Deep Focus'), reason: why);
        expect(e.value, isNot(contains('{')), reason: why);
        expect(lines.first.trim(), isNotEmpty, reason: why);
        expect(lines[1].trim(), isNotEmpty, reason: why);
      }
      // Each screen has its own wording, never the general text again.
      expect(texts['tasks'], isNot(texts['goals']), reason: '$locale');
      expect(texts['goals'], isNot(texts['sounds']), reason: '$locale');
      expect(texts['tasks'], isNot(generalShareText(l10n)), reason: '$locale');
    }
  });
}
