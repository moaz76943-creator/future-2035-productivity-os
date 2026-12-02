import 'package:material_ui/material_ui.dart';

import '../../../core/design_system/tokens.dart';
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
  GameKind.sentence => l10n.gameSentenceTitle,
};

IconData gameIcon(GameKind k) => switch (k) {
  GameKind.match => Icons.compare_arrows_rounded,
  GameKind.drill => Icons.bolt_rounded,
  GameKind.type => Icons.keyboard_alt_outlined,
  GameKind.listen => Icons.hearing_rounded,
  GameKind.blitz => Icons.timer_outlined,
  GameKind.sentence => Icons.short_text_rounded,
};

/// Medal colours (colour only, no pictures or motion).
Color gameLevelColor(GameLevel l) => switch (l) {
  GameLevel.bronze => const Color(0xFFB0743B),
  GameLevel.silver => const Color(0xFF8E98A4),
  GameLevel.gold => Palette.champagne,
};

String gameLevelName(AppLocalizations l10n, GameLevel l) => switch (l) {
  GameLevel.bronze => l10n.gameLevelBronze,
  GameLevel.silver => l10n.gameLevelSilver,
  GameLevel.gold => l10n.gameLevelGold,
};
