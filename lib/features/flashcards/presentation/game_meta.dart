import 'package:material_ui/material_ui.dart';

import '../../../l10n/gen/app_localizations.dart';
import '../domain/card_game.dart';

/// Name and icon of each game (menu and game screen). A switch without a
/// default: adding a [GameKind] fails to compile until it is listed here.
String gameTitle(AppLocalizations l10n, GameKind k) => switch (k) {
  GameKind.match => l10n.gameMatchTitle,
  GameKind.drill => l10n.gameDrillTitle,
  GameKind.type => l10n.gameTypeTitle,
  GameKind.listen => l10n.studyModeListening,
  GameKind.blitz => l10n.gameBlitzTitle,
};

IconData gameIcon(GameKind k) => switch (k) {
  GameKind.match => Icons.compare_arrows_rounded,
  GameKind.drill => Icons.bolt_rounded,
  GameKind.type => Icons.keyboard_alt_outlined,
  GameKind.listen => Icons.hearing_rounded,
  GameKind.blitz => Icons.timer_outlined,
};
