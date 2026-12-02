import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/design_system/components/luminous_glass_card.dart';

import '../../../app/localization/app_format.dart';
import '../../../app/routing/routes.dart';
import '../../../core/database/app_database.dart';
import '../../../core/design_system/app_theme.dart';
import '../../../core/design_system/components/indicators.dart';
import '../../../core/design_system/components/states.dart';
import '../../../core/design_system/components/surfaces.dart';
import '../../../core/design_system/tokens.dart';
import '../../../core/theme/deep_focus_visuals.dart';
import '../../../shared/widgets/async_value_view.dart';
import '../../../shared/widgets/dialogs.dart';
import '../../../shared/widgets/module_scaffold.dart';
import '../application/deck_order.dart';
import '../application/flashcards_providers.dart';
import '../domain/world_languages.dart';
import 'deck_tile_actions.dart';
import 'widgets/deck_shortcut_card.dart';
import 'widgets/starter_sheet.dart';
import 'widgets/word_packs_sheet.dart';
import 'widgets/study_summary.dart';
import 'widgets/deck_form_sheet.dart';
import '../data/flashcards_repository.dart';

part 'decks_screen/deck_tiles.dart';
part 'decks_screen/resume_button.dart';

const _hue = ModuleHue.flashcards;

class DecksScreen extends ConsumerWidget {
  const DecksScreen({super.key});

  Future<void> _createDeck(BuildContext context, WidgetRef ref) async {
    final result = await showDeckForm(context);
    if (result == null || !context.mounted) return;
    try {
      await ref
          .read(flashcardsRepositoryProvider)
          .createDeck(
            result.name,
            description: result.description,
            category: result.category,
            color: result.color,
            dailyNewLimit: result.dailyNewLimit,
            dailyReviewTarget: result.dailyReviewTarget,
          );
    } catch (_) {
      if (context.mounted) showMessage(context, context.l10n.errorSaveFailed);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final decks = ref.watch(decksProvider);
    return ModuleScaffold(
      title: l10n.flashTitle,
      hue: _hue,
      actions: [
        IconButton(
          key: const Key('cardSearchButton'),
          tooltip: l10n.flashcardsSearchAll,
          onPressed: () => context.push(Routes.cardSearch),
          icon: const Icon(Icons.manage_search_rounded),
        ),
        // Less frequent actions live in one menu, not as extra icons.
        PopupMenuButton<String>(
          key: const Key('decksMenu'),
          tooltip: l10n.actionMore,
          onSelected: (v) {
            if (v == 'starter') showStarterDecks(context);
            if (v == 'settings') context.push(Routes.settings);
            if (v == 'arrange') {
              showArrangeDecks(context, ref, ref.read(decksProvider).value ?? const []);
            }
          },
          itemBuilder: (_) => [
            PopupMenuItem(
              key: const Key('starterDecksButton'),
              value: 'starter',
              child: Row(
                children: [
                  const Icon(Icons.library_add_outlined, size: 20),
                  const SizedBox(width: Space.sm),
                  Text(l10n.starterTitle),
                ],
              ),
            ),
            PopupMenuItem(
              key: const Key('arrangeDecksItem'),
              value: 'arrange',
              child: Row(
                children: [
                  const Icon(Icons.swap_vert_rounded, size: 20),
                  const SizedBox(width: Space.sm),
                  Text(l10n.flashArrangeDecks),
                ],
              ),
            ),
            PopupMenuItem(
              value: 'settings',
              child: Row(
                children: [
                  const Icon(Icons.settings_outlined, size: 20),
                  const SizedBox(width: Space.sm),
                  Text(l10n.settingsTitle),
                ],
              ),
            ),
          ],
        ),
      ],
      floatingActionButton: FloatingActionButton.extended(
        heroTag: null,
        key: const Key('newDeckFab'),
        onPressed: () => _createDeck(context, ref),
        icon: const Icon(Icons.add_rounded),
        label: Text(l10n.deckNew),
      ),
      slivers: [
        SliverAsyncValueView<List<DeckRow>>(
          value: decks,
          data: (list) {
            if (list.isEmpty) {
              return SliverToBoxAdapter(
                child: Padding(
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
                      DeckShortcutCard(
                        key: const Key('wordPacksEmpty'),
                        icon: Icons.translate_rounded,
                        title: l10n.wordPacksTitle,
                        subtitle: l10n.wordPacksHint,
                        color: _hue.a,
                        onTap: () => showWordPacks(context),
                      ),
                      const SizedBox(height: Space.sm),
                      DeckShortcutCard(
                        key: const Key('starterDecksEmpty'),
                        icon: Icons.library_add_rounded,
                        title: l10n.starterBrowse,
                        subtitle: l10n.starterBrowseHint,
                        color: DeepFocusVisuals.tealPrimary,
                        onTap: () => showStarterDecks(context),
                      ),
                    ],
                  ),
                ),
              );
            }
            final groups = <String, List<DeckRow>>{};
            final order = ref.watch(deckOrderProvider).value ?? const <String>[];
            for (final d in orderDecks(list, order)) {
              groups.putIfAbsent(languageCode(d.frontLang), () => []).add(d);
            }
            final grouped = groups.length > 1;
            return SliverMainAxisGroup(
              slivers: [
                const SliverToBoxAdapter(child: _ResumeButton()),
                const SliverToBoxAdapter(child: TodayStudyCard()),
                const SliverToBoxAdapter(child: _DueBanner()),
                const SliverToBoxAdapter(child: _DailyRoundCard()),
                for (final e in groups.entries) ...[
                  if (grouped)
                    SliverToBoxAdapter(
                      child: SectionHeader(
                        title: e.key.isEmpty
                            ? l10n.flashcardsLangUnset
                            : languageDisplayName(e.key),
                      ),
                    ),
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(Space.page, 0, Space.page, Space.sm),
                    sliver: SliverList.separated(
                      itemCount: e.value.length,
                      separatorBuilder: (_, _) => const SizedBox(height: Space.sm),
                      itemBuilder: (_, i) => _DeckTile(deck: e.value[i]),
                    ),
                  ),
                ],
                // Learning languages and ready-made decks stay in sight.
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(Space.page, Space.xs, Space.page, 0),
                  sliver: SliverToBoxAdapter(
                    child: DeckShortcutCard(
                      key: const Key('wordPacksCard'),
                      icon: Icons.translate_rounded,
                      title: l10n.wordPacksTitle,
                      subtitle: l10n.wordPacksHint,
                      color: _hue.a,
                      onTap: () => showWordPacks(context),
                    ),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(Space.page, Space.sm, Space.page, 96),
                  sliver: SliverToBoxAdapter(
                    child: DeckShortcutCard(
                      key: const Key('starterDecksCard'),
                      icon: Icons.library_add_rounded,
                      title: l10n.starterBrowse,
                      subtitle: l10n.starterBrowseHint,
                      color: DeepFocusVisuals.tealPrimary,
                      onTap: () => showStarterDecks(context),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ],
    );
  }
}
