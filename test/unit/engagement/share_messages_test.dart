import 'package:flutter_test/flutter_test.dart';
import 'package:future_os/features/engagement/presentation/engagement_share.dart';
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
}
