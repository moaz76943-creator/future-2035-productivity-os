import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/localization/app_format.dart';
import '../../../core/design_system/app_theme.dart';
import '../../../core/design_system/components/luminous_glass_card.dart';
import '../../../core/design_system/components/states.dart';
import '../../../core/design_system/tokens.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../application/flashcards_providers.dart';
import '../data/flashcards_repository.dart';
import '../domain/card_game.dart';
import 'game_meta.dart';

/// Best score and finished rounds of each game played in one deck.
typedef GameStat = ({GameKind kind, int best, int rounds});

final deckGameStatsProvider = FutureProvider.autoDispose.family<List<GameStat>, String>((
  ref,
  deckId,
) async {
  final repo = ref.read(flashcardsRepositoryProvider);
  final out = <GameStat>[];
  for (final k in GameKind.values) {
    final rounds = await repo.gameRounds(deckId, k.name);
    if (rounds == 0) continue;
    out.add((kind: k, best: await repo.gameBest(deckId, k.name), rounds: rounds));
  }
  return out;
});

/// The "Games" section of the deck statistics. Hidden until a game was played.
class DeckGamesStats extends ConsumerWidget {
  const DeckGamesStats({super.key, required this.deckId});
  final String deckId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final stats = ref.watch(deckGameStatsProvider(deckId)).value ?? const <GameStat>[];
    if (stats.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.fromLTRB(Space.page, 0, Space.page, Space.page),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SectionHeader(
            title: l10n.gameStatsTitle,
            padding: const EdgeInsets.only(bottom: Space.sm),
          ),
          for (final s in stats)
            Padding(
              padding: const EdgeInsets.only(bottom: Space.xs),
              child: LuminousGlassCard(
                key: Key('gameStat_${s.kind.name}'),
                accentColor: ModuleHue.flashcards.a,
                elevated: false,
                padding: const EdgeInsets.symmetric(horizontal: Space.md, vertical: Space.sm),
                child: Row(
                  children: [
                    Icon(gameIcon(s.kind), size: 20, color: context.lux.ink2),
                    const SizedBox(width: Space.sm),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(gameTitle(l10n, s.kind), style: context.text.titleSmall),
                          Text(
                            '${l10n.gameBest(s.best)} · ${l10n.gameRoundsCount(s.rounds)}',
                            style: context.text.bodySmall?.copyWith(color: context.lux.ink2),
                          ),
                        ],
                      ),
                    ),
                    if (GameLevel.of(s.best) case final level?)
                      Semantics(
                        label: gameLevelName(l10n, level),
                        child: Icon(
                          Icons.military_tech_rounded,
                          color: gameLevelColor(level),
                          size: 24,
                        ),
                      ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
