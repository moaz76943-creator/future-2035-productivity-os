part of '../deck_screen.dart';

extension _DeckSectionActions on _DeckScreenState {
  // Migrate before the change, so undoing a carried-over edit (unhide, rename back)
  // edits the id that is actually stored instead of leaving the old one behind.
  void _editSections(SectionEdits Function(SectionEdits) change) {
    final tax = ref.read(taxonomyProvider).value;
    unawaited(
      ref
          .read(sectionEditsProvider.notifier)
          .edit(
            (e) => change(tax == null ? e : e.migrated(tax.migrateUid, follows: tax.editFollows)),
          ),
    );
  }

  /// The bar at the bottom of the section screen: study this section (once inside one),
  /// study everything, and a small add button.
  Widget _studyBar(DeckRow deck, _SectionData d) {
    final l10n = context.l10n;
    final trail = _resolveTrail(d);
    final here = trail.isEmpty ? null : trail.last;
    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width - 2 * Space.page),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (here != null) ...[
            Flexible(
              child: FilledButton.icon(
                key: const Key('studySection'),
                onPressed: () => _studySection(deck, d, here),
                icon: const Icon(Icons.play_arrow_rounded),
                label: Text(l10n.sectionsStudyThis, maxLines: 1, overflow: TextOverflow.ellipsis),
              ),
            ),
            const SizedBox(width: Space.xs),
          ],
          Flexible(
            child: here == null
                ? FilledButton.icon(
                    key: const Key('studyAll'),
                    onPressed: () => showStudySheet(context, deck),
                    icon: const Icon(Icons.school_rounded),
                    label: Text(
                      l10n.sectionsStudyAll,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  )
                : FilledButton.tonalIcon(
                    key: const Key('studyAll'),
                    onPressed: () => showStudySheet(context, deck),
                    icon: const Icon(Icons.school_rounded),
                    label: Text(
                      l10n.sectionsStudyAll,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
          ),
          const SizedBox(width: Space.xs),
          FloatingActionButton.small(
            heroTag: null,
            key: const Key('addCardFab'),
            tooltip: l10n.cardNew,
            onPressed: () => showCardForm(context, deckId: deck.id),
            child: const Icon(Icons.add_rounded),
          ),
        ],
      ),
    );
  }

  /// A short round of the section's cards: due ones first, then new ones. With nothing due or
  /// new it is a plain practice round (the schedule is not touched).
  Future<void> _studySection(DeckRow deck, _SectionData d, SectionView v) async {
    final now = ref.read(clockProvider).nowUtc();
    final all = d.cardsOf(v).where((c) => !c.suspended).toList();
    bool due(CardRow c) => c.state != 'new' && c.dueAt != null && !c.dueAt!.isAfter(now);
    final queue = [...all.where(due), ...all.where((c) => c.state == 'new')];
    final scheduled = queue.isNotEmpty;
    final size = ref.read(settingsProvider).flashSessionSize;
    final picked = (scheduled ? queue : (all..shuffle())).take(size > 0 ? size : 30).toList();
    if (picked.isEmpty || !mounted) return;
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ReviewScreen(
          deckId: deck.id,
          scope: scheduled ? StudyScope.scheduled : StudyScope.practiceAll,
          cards: picked,
        ),
      ),
    );
  }

  Future<void> _newSection(String parentUid) async {
    final l10n = context.l10n;
    final name = await promptText(context, title: l10n.sectionsNew, hint: l10n.sectionsName);
    if (name == null || name.trim().isEmpty) return;
    _editSections((e) => e.addCustom(parentUid, name).$1);
  }

  /// Rename, pin, hide, reorder, merge, add inside, delete (only sections made by the user).
  Future<void> _openSectionMenu(DeckRow deck, _SectionData d, SectionView v) async {
    final l10n = context.l10n;
    final siblings = _trail.isEmpty ? d.views : _trail.last.children;
    final index = siblings.indexWhere((s) => s.uid == v.uid);
    final isOther = v.node.kind == SecKind.other;
    Widget tile(String id, IconData icon, String label) => ListTile(
      key: Key('sectionMenu_$id'),
      leading: Icon(icon),
      title: Text(label),
      onTap: () => Navigator.of(context).pop(id),
    );
    final action = await showAppSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (_) => SafeArea(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: Text(v.emoji, style: const TextStyle(fontSize: 26)),
                title: Text(v.title, style: context.text.titleMedium),
              ),
              if (!isOther) ...[
                tile('rename', Icons.edit_outlined, l10n.sectionsRename),
                tile(
                  'pin',
                  v.pinned ? Icons.push_pin : Icons.push_pin_outlined,
                  v.pinned ? l10n.actionUnpin : l10n.actionPin,
                ),
                tile('hide', Icons.visibility_off_outlined, l10n.sectionsHide),
                if (index > 0) tile('up', Icons.arrow_upward_rounded, l10n.actionMoveUp),
                if (index >= 0 && index < siblings.length - 1)
                  tile('down', Icons.arrow_downward_rounded, l10n.actionMoveDown),
                if (v.node.holdsWords) tile('merge', Icons.merge_type_rounded, l10n.sectionsMerge),
                tile('new', Icons.create_new_folder_outlined, l10n.sectionsNew),
                if (v.node.kind == SecKind.custom)
                  tile('delete', Icons.delete_outline_rounded, l10n.actionDelete),
              ],
            ],
          ),
        ),
      ),
    );
    if (action == null || !mounted) return;
    switch (action) {
      case 'rename':
        final t = await promptText(context, title: l10n.sectionsRename, initial: v.title);
        if (t != null) _editSections((e) => e.rename(v.uid, t));
      case 'pin':
        _editSections((e) => e.setPinned(v.uid, !v.pinned));
      case 'hide':
        _editSections((e) => e.setHidden(v.uid, true));
        showUndoSnack(
          context,
          '${l10n.sectionsHide}: ${v.title}',
          onUndo: () => _editSections((e) => e.setHidden(v.uid, false)),
        );
      case 'up' || 'down':
        final uids = [for (final s in siblings) s.uid];
        final to = action == 'up' ? index - 1 : index + 1;
        uids.insert(to, uids.removeAt(index));
        _editSections((e) => e.reorder(_trail.isEmpty ? 'root' : _trail.last.uid, uids));
      case 'merge':
        final target = await _pickSection(exclude: v.uid);
        if (target != null && target != v.uid) _editSections((e) => e.mergeInto(v.uid, target));
      case 'new':
        await _newSection(_trail.isEmpty ? v.uid : _trail.first.uid);
      case 'delete':
        _editSections((e) => e.removeCustom(v.uid));
    }
  }

  Future<void> _showHiddenSections(_SectionData d) async {
    final l10n = context.l10n;
    await showAppSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (_) => Consumer(
        builder: (ctx, ref, _) {
          final edits = (ref.watch(sectionEditsProvider).value ?? const SectionEdits()).migrated(
            d.tax.migrateUid,
            follows: d.tax.editFollows,
          );
          return SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ListTile(title: Text(l10n.sectionsHidden, style: ctx.text.titleMedium)),
                for (final uid in edits.hidden)
                  ListTile(
                    leading: Text(d.tax.byUid(uid)?.emoji ?? '📁'),
                    title: Text(_titleOfUid(d, uid)),
                    trailing: TextButton(
                      onPressed: () => _editSections((e) => e.setHidden(uid, false)),
                      child: Text(l10n.actionRestore),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  String _titleOfUid(_SectionData d, String uid) {
    final n = d.tax.byUid(uid);
    if (n != null) return d.edits.titles[uid] ?? d.names[n.en] ?? n.en;
    return d.edits.custom.where((c) => c.uid == uid).firstOrNull?.title ?? uid;
  }

  /// Every place a word can be put (all fixed sections, also empty ones, and the user's own),
  /// with a filter field. Returns the node's uid, or null when cancelled.
  Future<String?> _pickSection({String? exclude}) async {
    final tax = ref.read(taxonomyProvider).value;
    if (tax == null) return null;
    final edits = ref.read(sectionEditsProvider).value ?? const SectionEdits();
    final names =
        ref.read(sectionNamesProvider(sectionNamesCode(Localizations.localeOf(context)))).value ??
        const <String, String>{};
    String name(SecNode n) => edits.titles[n.uid] ?? names[n.en] ?? n.en;
    final entries = <(String, String)>[
      ('o:other', context.l10n.sectionsMyWords),
      for (final g in tax.groups)
        for (final s in g.children)
          if (s.uid != exclude) (s.uid, '${name(g)} › ${name(s)}'),
      for (final c in edits.custom)
        if (c.uid != exclude) (c.uid, edits.titles[c.uid] ?? c.title),
    ];
    return showAppSheet<String>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _SectionPicker(entries: entries),
    );
  }
}

class _SectionPicker extends StatefulWidget {
  const _SectionPicker({required this.entries});
  final List<(String, String)> entries;

  @override
  State<_SectionPicker> createState() => _SectionPickerState();
}

class _SectionPickerState extends State<_SectionPicker> {
  String _q = '';

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final q = _q.trim().toLowerCase();
    final shown = [
      for (final e in widget.entries)
        if (q.isEmpty || e.$2.toLowerCase().contains(q)) e,
    ];
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
        child: SizedBox(
          height: MediaQuery.sizeOf(context).height * 0.7,
          child: Column(
            children: [
              ListTile(title: Text(l10n.sectionsMove, style: context.text.titleMedium)),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: Space.page),
                child: TextField(
                  key: const Key('sectionPickerSearch'),
                  onChanged: (v) => setState(() => _q = v),
                  decoration: InputDecoration(
                    hintText: l10n.flashcardsSearchCards,
                    prefixIcon: const Icon(Icons.search_rounded),
                  ),
                ),
              ),
              Expanded(
                child: ListView.builder(
                  itemCount: shown.length,
                  itemBuilder: (_, i) => ListTile(
                    title: Text(shown[i].$2),
                    onTap: () => Navigator.of(context).pop(shown[i].$1),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
