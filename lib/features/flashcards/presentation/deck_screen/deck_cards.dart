part of '../deck_screen.dart';

extension _DeckCards on _DeckScreenState {
  List<Widget> _cardSlivers(DeckRow deck) {
    final l10n = context.l10n;
    final cards = ref.watch(deckCardsProvider(deck.id));
    return [
      SliverAsyncValueView<List<CardRow>>(
        value: cards,
        data: (all) {
          if (all.isEmpty) {
            return SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: Space.page),
                child: EmptyState(
                  icon: Icons.note_add_rounded,
                  hue: _hue,
                  compact: true,
                  title: l10n.deckCards(0),
                  message: l10n.deckEmptyCards,
                  actionLabel: l10n.cardNew,
                  onAction: () => showCardForm(context, deckId: deck.id),
                ),
              ),
            );
          }
          // Case-, accent- and Arabic-diacritic-insensitive search.
          final q = StudyRules.searchKey(_query);
          final now = ref.read(clockProvider).nowUtc();
          final tags = <String>{
            for (final c in all) ...c.tags.split(RegExp(r'[,\s]+')).where((t) => t.isNotEmpty),
          }.toList()..sort();
          final shown = all.where((c) {
            final ok = switch (_filter) {
              _CardFilter.all => true,
              _CardFilter.newCards => c.state == 'new' && !c.suspended,
              _CardFilter.due =>
                c.state != 'new' && !c.suspended && c.dueAt != null && !c.dueAt!.isAfter(now),
              _CardFilter.hard => !c.suspended && FlashcardsRepository.isHard(c),
              _CardFilter.favorites => c.favorite,
              _CardFilter.suspended => c.suspended,
            };
            if (!ok) return false;
            if (_tag != null && !c.tags.split(RegExp(r'[,\s]+')).contains(_tag)) return false;
            if (q.isEmpty) return true;
            return StudyRules.searchKey('${c.front} ${c.back} ${c.tags}').contains(q);
          }).toList();
          return SliverMainAxisGroup(
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(Space.page, Space.lg, Space.page, 0),
                  child: TextField(
                    key: const Key('cardSearchField'),
                    controller: _search,
                    onChanged: (v) => _update(() => _query = v),
                    decoration: InputDecoration(
                      hintText: l10n.flashcardsSearchCards,
                      prefixIcon: const Icon(Icons.search_rounded),
                      suffixIcon: _query.isEmpty
                          ? null
                          : IconButton(
                              tooltip: l10n.actionClear,
                              icon: const Icon(Icons.close_rounded),
                              onPressed: () => _update(() {
                                _search.clear();
                                _query = '';
                              }),
                            ),
                    ),
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: SizedBox(
                  height: 56,
                  child: ListView(
                    key: const Key('cardFilters'),
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.fromLTRB(Space.page, Space.xs, Space.page, 0),
                    children: [
                      for (final f in _CardFilter.values)
                        Padding(
                          padding: const EdgeInsetsDirectional.only(end: Space.xs),
                          child: LuminousChoiceChip(
                              key: Key('cardFilter_${f.name}'),
                              accentColor: _hue.a,
                            label: Text(switch (f) {
                              _CardFilter.all => l10n.filterAll,
                              _CardFilter.newCards => l10n.deckNewCards,
                              _CardFilter.due => l10n.deckDue,
                              _CardFilter.hard => l10n.flashcardsHard,
                              _CardFilter.favorites => l10n.flashcardsFavorites,
                              _CardFilter.suspended => l10n.flashcardsSuspendedFilter,
                            }),
                            selected: _filter == f,
                            onSelected: (_) => _update(() => _filter = f),
                          ),
                        ),
                      for (final t in tags)
                        Padding(
                          padding: const EdgeInsetsDirectional.only(end: Space.xs),
                          child: FilterChip(
                            label: Text('#$t'),
                            selected: _tag == t,
                            onSelected: (on) => _update(() => _tag = on ? t : null),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              if (_selected.isNotEmpty)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(Space.page, Space.sm, Space.page, 0),
                    child: LuminousGlassCard(
                      accentColor: ModuleHue.flashcards.a,
                      key: const Key('bulkBar'),
                      elevated: false,
                      padding: const EdgeInsets.symmetric(horizontal: Space.xs, vertical: 2),
                      child: Wrap(
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          IconButton(
                            tooltip: l10n.actionClose,
                            onPressed: () => _update(_selected.clear),
                            icon: const Icon(Icons.close_rounded),
                          ),
                          Padding(
                            padding: const EdgeInsetsDirectional.only(end: Space.xs),
                            child: Text(
                              l10n.flashcardsSelected(_selected.length),
                              style: context.text.titleSmall,
                            ),
                          ),
                          IconButton(
                            tooltip: l10n.flashcardsSelectAll,
                            onPressed: () =>
                                _update(() => _selected.addAll(shown.map((c) => c.id))),
                            icon: const Icon(Icons.select_all_rounded),
                          ),
                          IconButton(
                            key: const Key('bulkFavorite'),
                            tooltip: l10n.flashcardsFavorite,
                            onPressed: () => _bulk('favorite', all),
                            icon: const Icon(Icons.star_outline_rounded),
                          ),
                          IconButton(
                            key: const Key('bulkSuspend'),
                            tooltip: l10n.flashcardsSuspend,
                            onPressed: () => _bulk('suspend', all),
                            icon: const Icon(Icons.pause_circle_outline_rounded),
                          ),
                          IconButton(
                            key: const Key('bulkTag'),
                            tooltip: l10n.flashcardsAddTag,
                            onPressed: () => _bulk('tag', all),
                            icon: const Icon(Icons.sell_outlined),
                          ),
                          IconButton(
                            key: const Key('bulkMove'),
                            tooltip: l10n.flashcardsMoveTo,
                            onPressed: () => _bulk('move', all),
                            icon: const Icon(Icons.drive_file_move_outline),
                          ),
                          IconButton(
                            key: const Key('bulkDelete'),
                            tooltip: l10n.actionDelete,
                            onPressed: () => _bulk('delete', all),
                            icon: const Icon(Icons.delete_outline_rounded),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              SliverToBoxAdapter(
                child: SectionHeader(
                  title: shown.length == all.length
                      ? l10n.deckCards(all.length)
                      : l10n.flashcardsShownOf(shown.length, all.length),
                ),
              ),
              if (shown.isEmpty)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: Space.page),
                    child: Text(
                      l10n.flashcardsSearchEmpty,
                      style: context.text.bodyMedium?.copyWith(color: context.lux.ink2),
                    ),
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: Space.page),
                  sliver: SliverList.separated(
                    itemCount: shown.length,
                    separatorBuilder: (_, _) => const SizedBox(height: Space.xs),
                    itemBuilder: (_, i) {
                      final c = shown[i];
                      void toggle() => _update(
                        () =>
                            _selected.contains(c.id) ? _selected.remove(c.id) : _selected.add(c.id),
                      );
                      return _CardTile(
                        card: c,
                        selecting: _selected.isNotEmpty,
                        selected: _selected.contains(c.id),
                        onTap: _selected.isNotEmpty
                            ? toggle
                            : () => showCardForm(context, deckId: deck.id, initial: c),
                        onLongPress: toggle,
                        onDelete: () => _deleteCard(c),
                        onSpeakFront: () => _speakRow(deck, c),
                        onSpeakBack: () => _speakRow(deck, c, back: true),
                        onAction: (a) => _cardAction(c, a),
                      );
                    },
                  ),
                ),
            ],
          );
        },
      ),
    ];
  }
}
