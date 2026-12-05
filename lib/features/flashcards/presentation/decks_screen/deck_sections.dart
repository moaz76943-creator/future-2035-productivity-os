part of '../decks_screen.dart';

/// No decks yet: the empty picture, then both shortcuts (stacked, full width).
class _EmptyDecks extends StatelessWidget {
  const _EmptyDecks();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: Space.page),
      child: Column(
        children: [
          EmptyState(
            icon: Icons.style_rounded,
            hue: _hue,
            assetPath: DeepFocusAssets.emptyFlashcards,
            title: l10n.flashEmptyTitle,
            message: l10n.flashEmptyMessage,
          ),
          GlassQuickCard(
            key: const Key('wordPacksEmpty'),
            background: GlassArt.quickCardLanguages,
            icon: GlassArt.learnLanguages,
            title: l10n.wordPacksTitle,
            subtitle: l10n.wordPacksHint,
            onTap: () => showWordPacks(context),
          ),
          const SizedBox(height: Space.sm),
          GlassQuickCard(
            key: const Key('starterDecksEmpty'),
            background: GlassArt.quickCardReadyDecks,
            icon: GlassArt.readyDecks,
            title: l10n.starterBrowse,
            subtitle: l10n.starterBrowseHint,
            onTap: () => showStarterDecks(context),
          ),
        ],
      ),
    );
  }
}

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
      child: AuroraCard(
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

/// One tap: ten of the hardest cards from every deck as a quick drill. It
/// only practises, so the review schedule is untouched.
class _DailyRoundCard extends StatelessWidget {
  const _DailyRoundCard();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.fromLTRB(Space.page, Space.sm, Space.page, 0),
      child: DailyChallengeBanner(
        key: const Key('dailyRoundCard'),
        title: l10n.gameDailyTitle,
        subtitle: l10n.gameDailyHint,
        actionLabel: l10n.actionStart,
        onTap: () => context.push(Routes.dailyRound),
      ),
    );
  }
}

/// One language: its glass title bar with the gold divider, then its decks.
class _LanguageSection extends StatelessWidget {
  const _LanguageSection({required this.code, required this.decks});

  final String code;
  final List<DeckRow> decks;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fmt = context.fmt;
    return SliverMainAxisGroup(
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(Space.page, Space.md, Space.page, Space.xs),
            child: Column(
              children: [
                GlassTitleBar(
                  title: code.isEmpty ? l10n.flashcardsLangUnset : languageDisplayName(code),
                  trailing: Text(
                    fmt.number(decks.length),
                    style: context.text.labelLarge?.copyWith(
                      color: DeepFocusVisuals.inkDeep,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const FractionallySizedBox(widthFactor: 0.6, child: GlassArtDivider()),
              ],
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(Space.page, 0, Space.page, Space.sm),
          sliver: SliverList.separated(
            itemCount: decks.length,
            separatorBuilder: (_, _) => const SizedBox(height: Space.sm),
            itemBuilder: (_, i) => _DeckTile(deck: decks[i]),
          ),
        ),
      ],
    );
  }
}

/// "Ready-made decks" and "Learn languages" side by side, equal widths.
class _QuickTiles extends StatelessWidget {
  const _QuickTiles();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.fromLTRB(Space.page, Space.sm, Space.page, 0),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: GlassQuickTile(
                key: const Key('starterDecksCard'),
                background: GlassArt.quickCardReadyDecks,
                icon: GlassArt.readyDecks,
                title: l10n.starterBrowse,
                subtitle: l10n.starterBrowseHint,
                onTap: () => showStarterDecks(context),
              ),
            ),
            const SizedBox(width: Space.sm),
            Expanded(
              child: GlassQuickTile(
                key: const Key('wordPacksCard'),
                background: GlassArt.quickCardLanguages,
                icon: GlassArt.learnLanguages,
                title: l10n.wordPacksTitle,
                subtitle: l10n.wordPacksHint,
                onTap: () => showWordPacks(context),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
