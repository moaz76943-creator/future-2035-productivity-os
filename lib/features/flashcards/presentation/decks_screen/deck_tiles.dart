part of '../decks_screen.dart';

/// One deck on a glass frame: cover picture with a glowing progress ring,
/// title, language pair, glass badges, and the options and play buttons.
class _DeckTile extends ConsumerWidget {
  const _DeckTile({required this.deck});
  final DeckRow deck;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final stats = ref.watch(deckStatsProvider(deck.id)).value;
    final playable = stats != null && stats.due + stats.newCount > 0;
    return GlassWideFrameCard(
      semanticLabel: deck.name,
      onTap: () => context.push(Routes.deck(deck.id)),
      onLongPress: () => showDeckActions(context, ref, deck),
      child: Row(
        children: [
          _CoverWithRing(deck: deck, stats: stats),
          const SizedBox(width: Space.md),
          Expanded(child: _DeckInfo(deck: deck, stats: stats)),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              GlassIconButton(
                key: Key('deckMore_${deck.id}'),
                art: GlassArt.optionsButton,
                size: 36,
                semanticLabel: l10n.flashDeckActions,
                onPressed: () => showDeckActions(context, ref, deck),
              ),
              if (playable)
                GlassIconButton(
                  key: Key('studyDeck_${deck.id}'),
                  art: GlassArt.playGlow,
                  size: 40,
                  semanticLabel: l10n.flashStudyNow,
                  onPressed: () => context.push(Routes.review(deck.id)),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// The deck's 3D cover (every deck wears one) with the glass ring around the
/// card counter at its corner. Ring colour and cover come from the deck id.
class _CoverWithRing extends StatelessWidget {
  const _CoverWithRing({required this.deck, required this.stats});

  final DeckRow deck;
  final DeckStats? stats;

  @override
  Widget build(BuildContext context) {
    final fmt = context.fmt;
    final total = stats?.total ?? 0;
    final mature = total == 0 ? 0.0 : (stats?.mature ?? 0) / total;
    final slot = deckSlot(deck.id);
    return SizedBox(
      width: 92,
      height: 80,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Align(child: GlassArtImage(DeckCover.defaultFor(deck.id).art, width: 86)),
          PositionedDirectional(
            end: -6,
            bottom: -8,
            child: DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.9),
              ),
              child: GlassProgressRing(
                value: mature,
                size: 42,
                stroke: 4,
                tone: GlassTone.values[slot % GlassTone.values.length],
                semanticsLabel: context.l10n.flashcardsMatureRing(fmt.percent(mature)),
                child: Padding(
                  padding: const EdgeInsets.all(6),
                  child: ExcludeSemantics(
                    child: FittedBox(
                      child: Text(
                        fmt.number(total),
                        style: context.text.labelSmall?.copyWith(
                          color: DeepFocusVisuals.inkDeep,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DeckInfo extends StatelessWidget {
  const _DeckInfo({required this.deck, required this.stats});

  final DeckRow deck;
  final DeckStats? stats;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final muted = context.text.labelMedium?.copyWith(color: DeepFocusVisuals.textMuted);
    final s = stats;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          deck.name,
          style: context.text.titleMedium?.copyWith(
            color: DeepFocusVisuals.textDark,
            fontWeight: FontWeight.w800,
          ),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        if (deck.frontLang.isNotEmpty || deck.backLang.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Row(
              key: Key('deckLangs_${deck.id}'),
              children: [
                for (final (i, tag) in [deck.frontLang, deck.backLang].indexed) ...[
                  if (i == 1)
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: Space.xxs),
                      child: Icon(Icons.sync_alt_rounded, size: 14, color: DeepFocusVisuals.aqua),
                    ),
                  Flexible(
                    child: Text(
                      tag.isEmpty ? l10n.flashcardsLangUnset : languageDisplayName(tag),
                      style: muted,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ],
            ),
          ),
        if (deck.description.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Text(
              deck.description,
              style: context.text.bodySmall?.copyWith(color: DeepFocusVisuals.textMuted),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        if (s != null)
          Padding(
            padding: const EdgeInsets.only(top: Space.xs),
            child: Wrap(
              spacing: Space.xs,
              runSpacing: Space.xxs,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                GlassArtBadge(label: l10n.deckCards(s.total), height: 30),
                if (s.due > 0)
                  GlassCountBadge(
                    label: l10n.flashcardsDueCount(s.due),
                    color: DeepFocusVisuals.emerald,
                  ),
                if (s.newCount > 0)
                  GlassArtBadge(
                    label: l10n.flashcardsNewCount(s.newCount),
                    art: GlassArt.badgeNew,
                    height: 30,
                  ),
              ],
            ),
          ),
      ],
    );
  }
}
