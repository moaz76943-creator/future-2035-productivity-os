part of '../decks_screen.dart';

/// One deck on snowy glass, one row: the progress ring with the card count in
/// it (the only place the number appears), the title with the full language
/// pair, then the 3D cover and the play and options buttons side by side.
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
          _DeckRing(deck: deck, stats: stats),
          const SizedBox(width: Space.sm),
          Expanded(
            child: _DeckInfo(deck: deck, stats: stats),
          ),
          const SizedBox(width: Space.xs),
          _DeckPicture(deck: deck),
          // Both buttons always exist, so an empty deck keeps the same row.
          GlassIconButton(
            key: Key('studyDeck_${deck.id}'),
            art: GlassArt.playGlow,
            size: 38,
            semanticLabel: l10n.flashStudyNow,
            onPressed: playable ? () => context.push(Routes.review(deck.id)) : null,
          ),
          GlassIconButton(
            key: Key('deckMore_${deck.id}'),
            art: GlassArt.optionsButton,
            size: 34,
            semanticLabel: l10n.flashDeckActions,
            onPressed: () => showDeckActions(context, ref, deck),
          ),
        ],
      ),
    );
  }
}

/// The deck's picture: its level icon (A1, B2, N4 ...) when the deck is a
/// level of a language, the language book for a language deck without a
/// level, and a generic cover (picked from the id) for any other deck.
class _DeckPicture extends StatelessWidget {
  const _DeckPicture({required this.deck});

  final DeckRow deck;

  @override
  Widget build(BuildContext context) {
    final level = deckLevelOf(category: deck.category, name: deck.name);
    final hasLanguage = deck.frontLang.isNotEmpty || deck.backLang.isNotEmpty;
    return SizedBox(
      width: 66,
      child: Center(
        child: level != null
            ? DeckLevelIcon(level: level, size: 60)
            : GlassArtImage(
                hasLanguage ? GlassArt.languagesBook : DeckCover.defaultFor(deck.id).art,
                width: 64,
              ),
      ),
    );
  }
}

/// The glass ring around the card count; the arc is the share of mature
/// cards and the tone comes from the deck id.
class _DeckRing extends StatelessWidget {
  const _DeckRing({required this.deck, required this.stats});

  final DeckRow deck;
  final DeckStats? stats;

  @override
  Widget build(BuildContext context) {
    final fmt = context.fmt;
    final total = stats?.total ?? 0;
    final mature = total == 0 ? 0.0 : (stats?.mature ?? 0) / total;
    return GlassProgressRing(
      value: mature,
      size: 46,
      stroke: 4,
      tone: GlassTone.values[deckSlot(deck.id) % GlassTone.values.length],
      semanticsLabel: context.l10n.flashcardsMatureRing(fmt.percent(mature)),
      child: Padding(
        padding: const EdgeInsets.all(7),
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
    final due = stats?.due ?? 0;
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
          // Both languages in full: they wrap onto a second line, never "...".
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Wrap(
              key: Key('deckLangs_${deck.id}'),
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                for (final (i, tag) in [deck.frontLang, deck.backLang].indexed) ...[
                  if (i == 1)
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: Space.xxs),
                      child: Icon(Icons.sync_alt_rounded, size: 14, color: DeepFocusVisuals.aqua),
                    ),
                  Text(
                    tag.isEmpty ? l10n.flashcardsLangUnset : languageDisplayName(tag),
                    style: muted,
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
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        // What is due is news, not a repeat of the total in the ring.
        if (due > 0)
          Padding(
            padding: const EdgeInsets.only(top: Space.xs),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: AlignmentDirectional.centerStart,
              child: GlassCountBadge(
                label: l10n.flashcardsDueCount(due),
                color: DeepFocusVisuals.emerald,
              ),
            ),
          ),
      ],
    );
  }
}
