import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/localization/app_format.dart';
import '../../../app/localization/app_locales.dart';
import '../../../app/routing/routes.dart';
import '../../../core/database/app_database.dart';
import '../../../core/design_system/app_theme.dart';
import '../../../core/design_system/components/states.dart';
import '../../../core/design_system/components/surfaces.dart';
import '../../../core/design_system/tokens.dart';
import '../../../core/theme/deep_focus_visuals.dart';
import '../../../core/widgets/glass_kit/glass_kit.dart';
import '../../../shared/widgets/async_value_view.dart';
import '../../../shared/widgets/dialogs.dart';
import '../../../shared/widgets/glass_page_scaffold.dart';
import '../../backup/presentation/backup_shield.dart';
import '../../languages/presentation/section_order.dart';
import '../application/deck_order.dart';
import '../application/flashcards_providers.dart';
import '../domain/world_languages.dart';
import 'deck_tile_actions.dart';
import 'widgets/deck_cover.dart';
import 'widgets/deck_level_icon.dart';
import 'widgets/starter_sheet.dart';
import 'widgets/study_summary.dart';
import 'widgets/deck_form_sheet.dart';
import '../data/flashcards_repository.dart';

part 'decks_screen/deck_header.dart';
part 'decks_screen/deck_sections.dart';
part 'decks_screen/deck_tiles.dart';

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
    final decks = ref.watch(decksProvider);
    return GlassPageScaffold(
      silk: true,
      showcase: true,
      hue: _hue,
      header: _DecksHeader(
        onSearch: () => context.push(Routes.cardSearch),
        onMenu: (v) => _onMenu(context, ref, v),
      ),
      footer: _NewDeckButton(onPressed: () => _createDeck(context, ref)),
      slivers: [
        SliverAsyncValueView<List<DeckRow>>(
          value: decks,
          onRetry: () => ref.invalidate(decksProvider),
          data: (list) => list.isEmpty
              ? const SliverToBoxAdapter(child: _EmptyDecks())
              : _filledDecks(context, ref, list),
        ),
      ],
    );
  }

  void _onMenu(BuildContext context, WidgetRef ref, String value) {
    // The tiles at the foot of the list are the browsing entrance; this one
    // costs no scrolling however many decks an organizer keeps, and it moves
    // no deck down the page to do it.
    if (value == 'learn') context.push(Routes.learn);
    if (value == 'starter') showStarterDecks(context);
    if (value == 'settings') context.push(Routes.settings);
    if (value == 'arrange') {
      showArrangeDecks(context, ref, ref.read(decksProvider).value ?? const []);
    }
  }

  /// Today's study, due banner and daily round, then the decks grouped by
  /// language (each group under a glass title bar), then the two quick tiles.
  Widget _filledDecks(BuildContext context, WidgetRef ref, List<DeckRow> list) {
    final groups = <String, List<DeckRow>>{};
    final order = ref.watch(deckOrderProvider).value ?? const <String>[];
    final ordered = orderDecks(list, order);
    final allIds = [for (final d in ordered) d.id];
    for (final d in ordered) {
      // The whole tag: British and American decks are two languages to the
      // person studying them, and Shahmukhi is not Gurmukhi.
      groups.putIfAbsent(d.frontLang, () => []).add(d);
    }
    return SliverMainAxisGroup(
      slivers: [
        const SliverToBoxAdapter(child: TodayStudyCard()),
        const SliverToBoxAdapter(child: _DueBanner()),
        const SliverToBoxAdapter(child: _DailyRoundCard()),
        for (final e in groups.entries)
          _LanguageSection(code: e.key, decks: e.value, allIds: allIds),
        const SliverToBoxAdapter(child: _QuickTiles()),
      ],
    );
  }
}
