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
