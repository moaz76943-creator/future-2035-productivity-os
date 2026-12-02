import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/localization/app_format.dart';
import '../../../app/routing/routes.dart';
import '../../../core/design_system/app_theme.dart';
import '../../../core/design_system/components/states.dart';
import '../../../core/design_system/components/surfaces.dart';
import '../../../core/design_system/tokens.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../../shared/widgets/module_scaffold.dart';
import '../application/search_providers.dart';
import '../data/search_service.dart';
import '../domain/highlight.dart';
import '../../../core/design_system/components/luminous_glass_card.dart';

part 'search_screen/search_widgets.dart';

/// Global, on-device search across all modules.
class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  static const debounce = Duration(milliseconds: 250);

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final _controller = TextEditingController();
  final _focus = FocusNode();
  Timer? _debounce;
  String _query = '';
  SearchCategory? _category;

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _onChanged(String v) {
    _debounce?.cancel();
    _debounce = Timer(SearchScreen.debounce, () {
      if (mounted) setState(() => _query = v.trim());
    });
    // Rebuild for the clear button.
    setState(() {});
  }

  void _setQuery(String v) {
    _debounce?.cancel();
    _controller.value = TextEditingValue(
      text: v,
      selection: TextSelection.collapsed(offset: v.length),
    );
    setState(() => _query = v.trim());
  }

  Future<void> _remember() async {
    final q = _controller.text.trim();
    if (q.isNotEmpty) await ref.read(searchServiceProvider).remember(q);
  }

  void _open(SearchResult r) {
    unawaited(_remember());
    final path = switch (r.category) {
      SearchCategory.task => Routes.task(r.id),
      SearchCategory.project => Routes.project(r.id),
      SearchCategory.note => Routes.note(r.id),
      SearchCategory.flashcard => Routes.deck(r.parentId ?? r.id),
      SearchCategory.deck => Routes.deck(r.id),
      SearchCategory.goal => Routes.goal(r.id),
      SearchCategory.habit => Routes.habit(r.id),
      SearchCategory.event => Routes.event(r.id),
      SearchCategory.session => Routes.focus,
    };
    context.push(path);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return ModuleScaffold(
      title: l10n.moduleSearch,
      hue: ModuleHue.analytics,
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(Space.page, 0, Space.page, Space.sm),
            child: TextField(
              key: const ValueKey('search-field'),
              controller: _controller,
              focusNode: _focus,
              autofocus: true,
              textInputAction: TextInputAction.search,
              onChanged: _onChanged,
              onSubmitted: (v) {
                _setQuery(v);
                unawaited(_remember());
              },
              decoration: InputDecoration(
                hintText: l10n.searchHint,
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: _controller.text.isEmpty
                    ? null
                    : IconButton(
                        tooltip: l10n.actionClear,
                        icon: const Icon(Icons.close_rounded),
                        onPressed: () {
                          _setQuery('');
                          _focus.requestFocus();
                        },
                      ),
              ),
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: _CategoryChips(value: _category, onChanged: _setCategory),
        ),
        if (_query.isEmpty)
          _IntroAndRecent(onPick: _setQuery)
        else
          _Results(request: (query: _query, category: _category), onOpen: _open),
      ],
    );
  }

  void _setCategory(SearchCategory? c) => setState(() => _category = c);
}

String categoryLabel(AppLocalizations l10n, SearchCategory c) => switch (c) {
  SearchCategory.task => l10n.searchCatTask,
  SearchCategory.project => l10n.searchCatProject,
  SearchCategory.note => l10n.searchCatNote,
  SearchCategory.flashcard => l10n.searchCatFlashcard,
  SearchCategory.deck => l10n.searchCatDeck,
  SearchCategory.goal => l10n.searchCatGoal,
  SearchCategory.habit => l10n.searchCatHabit,
  SearchCategory.event => l10n.searchCatEvent,
  SearchCategory.session => l10n.searchCatSession,
};

IconData _icon(SearchCategory c) => switch (c) {
  SearchCategory.task => Icons.check_circle_outline_rounded,
  SearchCategory.project => Icons.folder_rounded,
  SearchCategory.note => Icons.sticky_note_2_rounded,
  SearchCategory.flashcard => Icons.style_rounded,
  SearchCategory.deck => Icons.layers_rounded,
  SearchCategory.goal => Icons.flag_rounded,
  SearchCategory.habit => Icons.autorenew_rounded,
  SearchCategory.event => Icons.event_rounded,
  SearchCategory.session => Icons.timer_rounded,
};

ModuleHue _hue(SearchCategory c) => switch (c) {
  SearchCategory.task => ModuleHue.tasks,
  SearchCategory.project => ModuleHue.projects,
  SearchCategory.note => ModuleHue.notes,
  SearchCategory.flashcard || SearchCategory.deck => ModuleHue.flashcards,
  SearchCategory.goal => ModuleHue.goals,
  SearchCategory.habit => ModuleHue.habits,
  SearchCategory.event => ModuleHue.calendar,
  SearchCategory.session => ModuleHue.focus,
};
