import 'package:material_ui/material_ui.dart';

import '../../../l10n/gen/app_localizations.dart';
import '../../../shared/share_text.dart';

/// "I just finished a N minute focus session ..." with the store link.
String achievementShareText(AppLocalizations l10n, int minutes) =>
    '${l10n.engageShareAchievement(minutes < 1 ? 1 : minutes)}\n$appDownloadLink';

/// The general invitation (settings, decks, the rate/share card) with the link.
String generalShareText(AppLocalizations l10n) => '${l10n.engageShareGeneral}\n$appDownloadLink';

Future<void> shareAchievement(BuildContext context, int minutes) =>
    shareText(context, achievementShareText(AppLocalizations.of(context), minutes));

Future<void> shareApp(BuildContext context) =>
    shareText(context, generalShareText(AppLocalizations.of(context)));

/// Streak pride message (3, 7, 14, 30 days) with the store link.
String streakShareText(AppLocalizations l10n, int days) =>
    '${l10n.engageShareStreak(days)}\n$appDownloadLink';

/// Notes or a study summary: the content first, then the introduction and link.
String notesShareText(AppLocalizations l10n, String content) {
  final body = content.trim();
  return '${body.isEmpty ? '' : '$body\n\n'}${l10n.engageShareNotes}\n$appDownloadLink';
}

/// Light invitation to a focus-minutes challenge.
String challengeShareText(AppLocalizations l10n) =>
    '${l10n.engageShareChallenge}\n$appDownloadLink';

Future<void> shareNotes(BuildContext context, String content) =>
    shareText(context, notesShareText(AppLocalizations.of(context), content));

Future<void> shareChallenge(BuildContext context) =>
    shareText(context, challengeShareText(AppLocalizations.of(context)));
