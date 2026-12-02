part of '../focus_screen.dart';

/// Quick card review after a focus session: at most this many cards.
const _cardBreakMax = 10;

/// Optional, quiet: links the focus screen to one deck. Tap to choose or turn off.
class _CardBreakTile extends ConsumerWidget {
  const _CardBreakTile();

  Future<void> _pick(BuildContext context, WidgetRef ref, List<DeckRow> decks) async {
    final id = await showAppSheet<String>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (ctx) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            ListTile(
              key: const Key('cardBreakOff'),
              leading: const Icon(Icons.block_rounded),
              title: Text(ctx.l10n.studyGoalOff),
              onTap: () => Navigator.pop(ctx, ''),
            ),
            for (final d in decks)
              ListTile(
                key: Key('cardBreak_${d.id}'),
                leading: const Icon(Icons.style_outlined),
                title: Text(d.name, maxLines: 1, overflow: TextOverflow.ellipsis),
                onTap: () => Navigator.pop(ctx, d.id),
              ),
          ],
        ),
      ),
    );
    if (id == null) return;
    await ref.read(focusPrefsProvider.notifier).change((p) => p.copyWith(cardDeckId: id));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final decks = ref.watch(decksProvider).value ?? const <DeckRow>[];
    if (decks.isEmpty) return const SizedBox.shrink();
    final l10n = context.l10n;
    final id = ref.watch(focusPrefsProvider).value?.cardDeckId ?? '';
    final name = decks.where((d) => d.id == id).map((d) => d.name).firstOrNull;
    return LuminousGlassCard(
      key: const Key('cardBreakTile'),
      accentColor: ModuleHue.flashcards.a,
      muted: true,
      onTap: () => _pick(context, ref, decks),
      semanticLabel: '${l10n.focusCardBreak}: ${name ?? l10n.studyGoalOff}',
      child: Row(
        children: [
          const IconOrb(icon: Icons.style_rounded, hue: ModuleHue.flashcards, size: 40),
          const SizedBox(width: Space.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.focusCardBreak, style: context.text.labelMedium),
                Text(
                  name ?? l10n.studyGoalOff,
                  style: context.text.titleSmall,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right_rounded),
        ],
      ),
    );
  }
}

extension _CardBreakOffer on _FocusScreenState {
  /// After a focus session: offers a short review (5-10 due cards) of the
  /// linked deck. Silent when nothing is linked or nothing is due.
  Future<void> _offerCardBreak() async {
    final id = ref.read(focusPrefsProvider).value?.cardDeckId ?? '';
    if (id.isEmpty || !mounted) return;
    final queue = await ref.read(flashcardsRepositoryProvider).reviewQueue(id);
    if (queue.isEmpty || !mounted) return;
    final cards = queue.take(_cardBreakMax).toList();
    final go = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        key: const Key('cardBreakDialog'),
        title: Text(ctx.l10n.flashcardsDueBanner(cards.length)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(ctx.l10n.actionClose)),
          FilledButton(
            key: const Key('cardBreakStart'),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(ctx.l10n.dashReviewNow),
          ),
        ],
      ),
    );
    if (go != true || !mounted) return;
    await Navigator.of(context).push<void>(
      MaterialPageRoute(builder: (_) => ReviewScreen(deckId: id, cards: cards)),
    );
  }
}
