import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/localization/app_format.dart';
import '../../../../core/database/app_database.dart';
import '../../../../core/design_system/app_theme.dart';
import '../../../../core/design_system/components/app_sheet.dart';
import '../../../../core/design_system/tokens.dart';
import '../../application/flashcards_providers.dart';
import '../../data/flashcards_repository.dart';
import 'language_pair_bar.dart';
import 'language_picker.dart';
import 'word_packs_sheet.dart';

/// "I'm learning X, my language is Y" for one deck, in one place: change either
/// side, or jump straight to downloading words for exactly this pair.
Future<void> showDeckLanguagePair(BuildContext context, WidgetRef ref, DeckRow deck) async {
  final download = await showAppSheet<bool>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (_) => _PairSheet(deckId: deck.id),
  );
  if (download != true || !context.mounted) return;
  final now = ref.read(deckProvider(deck.id)).value ?? deck;
  await showWordPacks(
    context,
    learn: now.frontLang.isEmpty ? null : now.frontLang,
    back: now.backLang.isEmpty ? null : now.backLang,
  );
}

class _PairSheet extends ConsumerWidget {
  const _PairSheet({required this.deckId});
  final String deckId;

  Future<void> _change(
    BuildContext context,
    WidgetRef ref,
    DeckRow deck, {
    required bool front,
  }) async {
    final picked = await pickLanguage(
      context,
      current: front ? deck.frontLang : deck.backLang,
      appLanguage: context.l10n.speechAppLanguage,
    );
    if (picked == null) return;
    await ref
        .read(flashcardsRepositoryProvider)
        .setDeckLanguages(
          deck.id,
          front: front ? picked : deck.frontLang,
          back: front ? deck.backLang : picked,
        );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final deck = ref.watch(deckProvider(deckId)).value;
    if (deck == null) return const SizedBox(height: Space.xl);
    final app = l10n.speechAppLanguage;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(Space.page, 0, Space.page, Space.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l10n.pairTitle, style: context.text.titleLarge),
            const SizedBox(height: Space.xxs),
            Text(
              deck.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.text.bodyMedium?.copyWith(color: context.lux.ink2),
            ),
            const SizedBox(height: Space.md),
            LanguagePairBar(
              learn: languageLabelOf(deck.frontLang, app),
              mine: languageLabelOf(deck.backLang, app),
              onLearn: () => _change(context, ref, deck, front: true),
              onMine: () => _change(context, ref, deck, front: false),
            ),
            const SizedBox(height: Space.md),
            FilledButton.icon(
              key: const Key('pairDownload'),
              style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
              icon: const Icon(Icons.download_rounded),
              label: Text(l10n.wordPacksTitle),
              onPressed: () => Navigator.of(context).pop(true),
            ),
          ],
        ),
      ),
    );
  }
}
