part of '../deck_screen.dart';

/// The cards screen as sections: big clean cards of the main groups, tap to go in, sections or
/// words inside, "study this section" / "study all" always at the bottom.
extension _DeckSections on _DeckScreenState {
  /// The sections of this deck, or null when the flat list should show instead (the user chose
  /// "all words", the tree is still loading, or none of the cards belongs to a section).
  _SectionData? _sectionData(DeckRow deck) {
    final prefs = ref.watch(sectionPrefsProvider).value ?? const SectionPrefs();
    final tax = ref.watch(taxonomyProvider).value;
    final cards = ref.watch(deckCardsProvider(deck.id)).value;
    if (prefs.allWords || tax == null || cards == null || cards.isEmpty) return null;
    final edits = ref.watch(sectionEditsProvider).value ?? const SectionEdits();
    final words = ref.watch(sectionWordMapProvider(deck.frontLang)).value ?? const <String, String>{};
    final names = ref
        .watch(sectionNamesProvider(packCode(Localizations.localeOf(context).toLanguageTag())))
        .value ??
        const <String, String>{};
    final now = ref.read(clockProvider).nowUtc();
    final custom = {for (final c in edits.custom) c.id};
    final idOf = <String, String>{};
    final stats = <String, SectionStats>{};
    for (final c in cards) {
      var id = sectionOfCard(tags: c.tags, front: c.front, byWord: words);
      if (id == null || (tax.leaf(id) == null && !custom.contains(id))) id = 'other';
      idOf[c.id] = id;
      final due = c.state != 'new' && !c.suspended && c.dueAt != null && !c.dueAt!.isAfter(now);
      stats[id] =
          (stats[id] ?? const SectionStats()) +
          SectionStats(
            total: 1,
            due: due ? 1 : 0,
            fresh: c.state == 'new' && !c.suspended ? 1 : 0,
            mastered: c.state == 'review' && c.intervalDays >= 21 ? 1 : 0,
          );
    }
    final views = buildSectionTree(
      tax: tax,
      edits: edits,
      statsById: stats,
      nameOf: (n) => names[n.en] ?? n.en,
      otherTitle: context.l10n.sectionsMyWords,
    );
    // Only "my words": nothing to organise, the plain list is the better screen.
    if (views.every((v) => v.node.kind == SecKind.other)) return null;
    return _SectionData(
      tax: tax,
      edits: edits,
      names: names,
      views: views,
      cards: cards,
      uidOfCard: {
        for (final e in idOf.entries) e.key: edits.resolve(_uidOf(e.value, tax)),
      },
      prefs: prefs,
    );
  }

  static String _uidOf(String id, Taxonomy tax) =>
      id == 'other' ? 'o:other' : (tax.leaf(id) != null ? 'l:$id' : 'c:$id');

  /// The sections along [_path] (stops at the first uid that no longer exists); kept in [_trail].
  List<SectionView> _resolveTrail(_SectionData d) {
    var level = d.views;
    final trail = <SectionView>[];
    for (final uid in _path) {
      final next = level.where((v) => v.uid == uid).firstOrNull;
      if (next == null) break;
      trail.add(next);
      level = next.children;
    }
    _trail = trail;
    return trail;
  }

  /// One step up. Sections with a single child were skipped on the way in, so skip them again.
  void _goBack() => _update(() {
    if (_path.isEmpty) return;
    _path.removeLast();
    while (_path.isNotEmpty) {
      final i = _path.length - 1;
      final v = i < _trail.length ? _trail[i] : null;
      if (v == null || v.children.length != 1 || v.node.holdsWords) break;
      _path.removeLast();
    }
  });

  /// Slivers of the section screen at the current place of [_path].
  List<Widget> _sectionSlivers(DeckRow deck, _SectionData d) {
    final l10n = context.l10n;
    final trail = _resolveTrail(d);
    final level = trail.isEmpty ? d.views : trail.last.children;
    final here = trail.isEmpty ? null : trail.last;
    final inWords = here != null && here.node.holdsWords && here.children.isEmpty;
    // A word-holding section lists its own cards (a section of mine may also have sub-sections).
    _sectionCardIds = here != null && here.node.holdsWords ? d.cardIdsDirect(here) : null;
    final groupId = trail.isEmpty || trail.first.node.kind != SecKind.group ? '' : trail.first.node.id;
    return [
      SliverToBoxAdapter(child: _sectionHeader(deck, d, trail)),
      if (!inWords) _sectionGrid(deck, d, level, groupId),
      if (here != null && here.node.holdsWords) ..._cardSlivers(deck),
      if (!inWords && level.isEmpty)
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.all(Space.page),
            child: Text(l10n.sectionsEmpty, style: context.text.bodyMedium),
          ),
        ),
      const SliverToBoxAdapter(child: SizedBox(height: 96)),
    ];
  }

  Widget _sectionGrid(DeckRow deck, _SectionData d, List<SectionView> level, String parentGroup) {
    if (level.isEmpty) return const SliverToBoxAdapter(child: SizedBox.shrink());
    String group(SectionView v) =>
        v.node.kind == SecKind.group ? v.node.id : parentGroup;
    void open(SectionView v) => _update(() {
      var cur = v;
      _path.add(cur.uid);
      while (cur.children.length == 1 && !cur.node.holdsWords) {
        cur = cur.children.first;
        _path.add(cur.uid);
      }
    });
    final depth = _path.isEmpty ? 0 : 1;
    if (d.prefs.listMode) {
      return SliverPadding(
        padding: const EdgeInsets.fromLTRB(Space.page, Space.xs, Space.page, 0),
        sliver: SliverList.separated(
          itemCount: level.length,
          separatorBuilder: (_, _) => const SizedBox(height: Space.xs),
          itemBuilder: (_, i) => SectionRow(
            view: level[i],
            groupId: group(level[i]),
            onTap: () => open(level[i]),
            onMenu: () => _openSectionMenu(deck, d, level[i]),
          ),
        ),
      );
    }
    final extent = MediaQuery.textScalerOf(context).scale(116).clamp(116.0, 210.0);
    return SliverPadding(
      padding: const EdgeInsets.fromLTRB(Space.page, Space.xs, Space.page, 0),
      sliver: SliverGrid.builder(
        itemCount: level.length,
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          mainAxisSpacing: Space.sm,
          crossAxisSpacing: Space.sm,
          mainAxisExtent: extent,
        ),
        itemBuilder: (_, i) => SectionCard(
          view: level[i],
          groupId: group(level[i]),
          depth: depth,
          onTap: () => open(level[i]),
          onMenu: () => _openSectionMenu(deck, d, level[i]),
        ),
      ),
    );
  }

  Widget _sectionHeader(DeckRow deck, _SectionData d, List<SectionView> trail) {
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.fromLTRB(Space.page, Space.sm, Space.page, Space.xs),
      child: Row(
        children: [
          if (trail.isNotEmpty)
            IconButton(
              key: const Key('sectionBack'),
              tooltip: l10n.actionBack,
              onPressed: _goBack,
              icon: const BackButtonIcon(),
            ),
          Expanded(
            child: trail.isEmpty
                ? Wrap(
                    spacing: Space.xs,
                    children: [
                      LuminousChoiceChip(
                        key: const Key('sectionsOn'),
                        label: Text(l10n.sectionsBrowse),
                        selected: true,
                        onSelected: (_) {},
                      ),
                      LuminousChoiceChip(
                        key: const Key('sectionsAllWords'),
                        label: Text(l10n.sectionsAll),
                        selected: false,
                        onSelected: (_) => _setPrefs((p) => p.copyWith(allWords: true)),
                      ),
                    ],
                  )
                : Text(
                    trail.last.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                  ),
          ),
          IconButton(
            key: const Key('sectionViewMode'),
            tooltip: d.prefs.listMode ? l10n.sectionsAsCards : l10n.sectionsAsList,
            onPressed: () => _setPrefs((p) => p.copyWith(listMode: !p.listMode)),
            icon: Icon(d.prefs.listMode ? Icons.grid_view_rounded : Icons.view_list_rounded),
          ),
          IconButton(
            key: const Key('sectionNew'),
            tooltip: l10n.sectionsNew,
            onPressed: () => _newSection(trail.isEmpty ? 'root' : trail.last.uid),
            icon: const Icon(Icons.create_new_folder_outlined),
          ),
          if (d.edits.hidden.isNotEmpty)
            IconButton(
              key: const Key('sectionHidden'),
              tooltip: l10n.sectionsHidden,
              onPressed: () => _showHiddenSections(d),
              icon: const Icon(Icons.visibility_off_outlined),
            ),
        ],
      ),
    );
  }

  /// Back to the sections from the flat list of all words.
  Widget _allWordsBar() {
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.fromLTRB(Space.page, Space.sm, Space.page, 0),
      child: Wrap(
        spacing: Space.xs,
        children: [
          LuminousChoiceChip(
            key: const Key('sectionsOff'),
            label: Text(l10n.sectionsBrowse),
            selected: false,
            onSelected: (_) => _setPrefs((p) => p.copyWith(allWords: false)),
          ),
          LuminousChoiceChip(
            key: const Key('allWordsOn'),
            label: Text(l10n.sectionsAll),
            selected: true,
            onSelected: (_) {},
          ),
        ],
      ),
    );
  }

  void _setPrefs(SectionPrefs Function(SectionPrefs) change) =>
      unawaited(ref.read(sectionPrefsProvider.notifier).edit(change));
}

/// What the section screen needs from the tree and the deck's cards.
class _SectionData {
  const _SectionData({
    required this.tax,
    required this.edits,
    required this.names,
    required this.views,
    required this.cards,
    required this.uidOfCard,
    required this.prefs,
  });

  final Taxonomy tax;
  final SectionEdits edits;
  final Map<String, String> names;
  final List<SectionView> views;
  final List<CardRow> cards;

  /// Card id -> uid of the word-holding section it is shown in (merges applied).
  final Map<String, String> uidOfCard;
  final SectionPrefs prefs;

  static Set<String> _holders(SectionView v) => {
    if (v.node.holdsWords) v.uid,
    for (final c in v.children) ..._holders(c),
  };

  /// Cards inside [v] and everything under it.
  List<CardRow> cardsOf(SectionView v) {
    final uids = _holders(v);
    return [
      for (final c in cards)
        if (uids.contains(uidOfCard[c.id])) c,
    ];
  }

  /// Cards sitting in [v] itself (not in its sub-sections).
  Set<String> cardIdsDirect(SectionView v) => {
    for (final c in cards)
      if (uidOfCard[c.id] == v.uid) c.id,
  };
}
