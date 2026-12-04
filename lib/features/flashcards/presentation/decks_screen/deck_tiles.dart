part of '../decks_screen.dart';

/// Hero banner with the number of due cards across all decks.
class _DueBanner extends ConsumerWidget {
  const _DueBanner();

  Future<void> _reviewNow(BuildContext context, WidgetRef ref) async {
    final id = await ref.read(flashcardsRepositoryProvider).deckWithMostDue();
    if (id == null || !context.mounted) return;
    await context.push(Routes.review(id));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final total = ref.watch(totalDueProvider).value;
    // Nothing due: no banner at all (the decks below say what there is).
    if (total == null || total == 0) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.fromLTRB(Space.page, 0, Space.page, Space.lg),
      child: total == 0
          ? const SizedBox.shrink()
          : AuroraCard(
              hue: _hue,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.flashcardsDueBanner(total),
                    style: context.text.titleMedium?.copyWith(color: Colors.white),
                  ),
                  const SizedBox(height: Space.sm),
                  FilledButton.icon(
                    key: const Key('reviewNowButton'),
                    style: FilledButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: Palette.navy,
                    ),
                    onPressed: () => _reviewNow(context, ref),
                    icon: const Icon(Icons.play_arrow_rounded),
                    label: Text(l10n.dashReviewNow),
                  ),
                ],
              ),
            ),
    );
  }
}

class _DeckTile extends ConsumerWidget {
  const _DeckTile({required this.deck});
  final DeckRow deck;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final fmt = context.fmt;
    final stats = ref.watch(deckStatsProvider(deck.id)).value;
    final color = Color(deck.color);
    final mature = stats == null || stats.total == 0 ? 0.0 : stats.mature / stats.total;
    return LuminousGlassCard(
      accent: color,
      onTap: () => context.push(Routes.deck(deck.id)),
      onLongPress: () => showDeckActions(context, ref, deck),
      padding: const EdgeInsetsDirectional.fromSTEB(Space.lg, Space.md, Space.xs, Space.md),
      child: Row(
        children: [
          GlowRing(
            value: mature,
            hue: _hue,
            size: 52,
            stroke: 5,
            semanticsLabel: l10n.flashcardsMatureRing(fmt.percent(mature)),
            child: ExcludeSemantics(
              child: Text(fmt.number(stats?.total ?? 0), style: context.text.labelLarge),
            ),
          ),
          const SizedBox(width: Space.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  deck.name,
                  style: context.text.titleMedium,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                if (deck.frontLang.isNotEmpty || deck.backLang.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Row(
                    key: Key('deckLangs_${deck.id}'),
                    children: [
                      for (final (i, tag) in [deck.frontLang, deck.backLang].indexed) ...[
                        if (i == 1)
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: Space.xxs),
                            child: Icon(Icons.sync_alt_rounded, size: 14, color: context.lux.ink3),
                          ),
                        Flexible(
                          child: Text(
                            tag.isEmpty ? l10n.flashcardsLangUnset : languageDisplayName(tag),
                            style: context.text.labelMedium?.copyWith(color: context.lux.ink2),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
                if (deck.description.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    deck.description,
                    style: context.text.bodySmall?.copyWith(color: context.lux.ink2),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
                if (stats != null) ...[
                  const SizedBox(height: Space.xs),
                  Wrap(
                    spacing: Space.xs,
                    runSpacing: Space.xxs,
                    children: [
                      LuxPill(label: l10n.deckCards(stats.total)),
                      if (stats.due > 0)
                        LuxPill(
                          label: l10n.flashcardsDueCount(stats.due),
                          color: _hue.a,
                          filled: true,
                        ),
                      if (stats.newCount > 0)
                        LuxPill(label: l10n.flashcardsNewCount(stats.newCount), color: _hue.b),
                    ],
                  ),
                ],
              ],
            ),
          ),
          if (stats != null && stats.due + stats.newCount > 0)
            IconButton.filledTonal(
              key: Key('studyDeck_${deck.id}'),
              tooltip: l10n.flashStudyNow,
              icon: const Icon(Icons.play_arrow_rounded),
              onPressed: () => context.push(Routes.review(deck.id)),
            )
          else
            const SizedBox.shrink(),
          IconButton(
            key: Key('deckMore_${deck.id}'),
            tooltip: l10n.flashDeckActions,
            icon: const Icon(Icons.more_vert_rounded),
            onPressed: () => showDeckActions(context, ref, deck),
          ),
        ],
      ),
    );
  }
}

/// One tap: ten of the hardest cards from every deck as a quick drill. It
/// only practises, so the review schedule is untouched.
class _DailyRoundCard extends StatelessWidget {
  const _DailyRoundCard();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.fromLTRB(Space.page, Space.sm, Space.page, 0),
      child: DeckShortcutCard(
        key: const Key('dailyRoundCard'),
        icon: Icons.bolt_rounded,
        leading: const GlassArtImage(GlassArt.dailyLightning, height: 48),
        title: l10n.gameDailyTitle,
        subtitle: l10n.gameDailyHint,
        color: _hue.a,
        onTap: () => context.push(Routes.dailyRound),
      ),
    );
  }
}
