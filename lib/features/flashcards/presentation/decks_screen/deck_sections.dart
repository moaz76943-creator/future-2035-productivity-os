part of '../decks_screen.dart';

/// No decks yet: the empty picture, then both shortcuts (stacked, full width).
class _EmptyDecks extends StatelessWidget {
  const _EmptyDecks();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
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
          icon: Icons.translate_rounded,
          tone: const Color(0xFF2BB4D3),
          title: l10n.wordPacksTitle,
          subtitle: l10n.wordPacksHint,
          onTap: () => showWordPacks(context),
        ),
        const SizedBox(height: Space.sm),
        GlassQuickCard(
          key: const Key('starterDecksEmpty'),
          icon: Icons.auto_awesome_motion_rounded,
          tone: const Color(0xFF8A70EE),
          title: l10n.starterBrowse,
          subtitle: l10n.starterBrowseHint,
          onTap: () => showStarterDecks(context),
        ),
      ],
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
      padding: const EdgeInsets.only(bottom: Space.lg),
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
      padding: const EdgeInsets.only(top: Space.sm),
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

/// One language: its compact title pill, then its decks
/// (one column, or two side by side on wide screens).
class _LanguageSection extends StatelessWidget {
  const _LanguageSection({required this.code, required this.decks});

  final String code;
  final List<DeckRow> decks;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fmt = context.fmt;
    final columns = GlassPageScaffold.isWide(context) ? 2 : 1;
    final rows = (decks.length / columns).ceil();
    return SliverMainAxisGroup(
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.only(top: Space.md, bottom: Space.sm),
            child: GlassTitleBar(
              title: code.isEmpty ? l10n.flashcardsLangUnset : languageDisplayName(code),
              trailing: Text(
                fmt.number(decks.length),
                style: context.text.labelLarge?.copyWith(
                  color: DeepFocusVisuals.inkDeep,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.only(bottom: Space.sm),
          sliver: SliverList.separated(
            itemCount: rows,
            separatorBuilder: (_, _) => const SizedBox(height: Space.sm),
            itemBuilder: (_, row) =>
                _DeckRow(decks: decks.skip(row * columns).take(columns).toList(), columns: columns),
          ),
        ),
      ],
    );
  }
}

/// One row of deck tiles: a single full-width tile, or [columns] tiles of equal
/// width and equal height (an odd last row leaves its second slot empty).
class _DeckRow extends StatelessWidget {
  const _DeckRow({required this.decks, required this.columns});

  final List<DeckRow> decks;
  final int columns;

  @override
  Widget build(BuildContext context) {
    if (columns == 1) return _DeckTile(deck: decks.single);
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < columns; i++) ...[
            if (i > 0) const SizedBox(width: Space.sm),
            Expanded(child: i < decks.length ? _DeckTile(deck: decks[i]) : const SizedBox()),
          ],
        ],
      ),
    );
  }
}

/// "Ready-made decks" and "Learn languages" side by side: equal widths and one
/// shared height (the taller text sets it), so the whole hint always shows.
class _QuickTiles extends StatelessWidget {
  const _QuickTiles();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.only(top: Space.sm),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: GlassQuickTile(
                key: const Key('starterDecksCard'),
                icon: Icons.auto_awesome_motion_rounded,
                tone: const Color(0xFF8A70EE),
                title: l10n.starterBrowse,
                subtitle: l10n.starterBrowseHint,
                onTap: () => showStarterDecks(context),
              ),
            ),
            const SizedBox(width: Space.sm),
            Expanded(
              child: GlassQuickTile(
                key: const Key('wordPacksCard'),
                icon: Icons.translate_rounded,
                tone: const Color(0xFF2BB4D3),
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
