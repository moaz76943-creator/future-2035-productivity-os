part of '../word_packs_sheet.dart';

extension _PacksAdd on _WordPacksSheetState {
  /// Adds every branch of the plan not added yet, one deck each, with a
  /// progress count. Stops at the first failure with a clear message (the
  /// button comes back, so trying again adds only what is missing).
  Future<void> _addAll(_PackPlan plan) async {
    final todo = [
      for (final b in plan.branches)
        if (!_added.contains(_addedKey(b, plan.level))) b,
    ];
    final front = _learn;
    if (todo.isEmpty || front == null) return;
    _update(() {
      _busy = 'all';
      _doneCount = 0;
      _totalCount = todo.length;
    });
    var cards = 0;
    try {
      for (final b in todo) {
        if (!mounted) return;
        final added = await _add(b, plan.packs, front: front, level: plan.level);
        if (!mounted) return;
        if (added == null) {
          showMessage(context, context.l10n.errorSaveFailed);
          return;
        }
        cards += added;
        _update(() => _doneCount++);
      }
      if (mounted) showMessage(context, context.l10n.transferImported(cards));
    } finally {
      if (mounted) _update(() => _busy = null);
    }
  }

  /// Adds one branch as a deck. Returns the number of cards, or null on failure.
  Future<int?> _add(
    String key,
    LoadedPacks packs, {
    required String front,
    String? level,
  }) async {
    final (learn, mine, en) = packs;
    final myTag = context.language.tag;
    final l10n = context.l10n;
    String name(String id) => packTopicName(l10n, id, mine, en);
    final repo = ref.read(flashcardsRepositoryProvider);
    // List packs use their own ids but share Arabic meanings: match through them.
    final mineByAr = mine.byArabic();
    final enByAr = en.byArabic();
    // Arabic meanings ship inside list packs: an Arabic app uses them directly.
    final arabicApp = packCode(myTag) == 'ar';
    try {
      final cards = <ImportedCard>[];
      for (final e in learn.branch(key, level: level).entries) {
        final ar = learn.fallbackMeanings[e.key];
        final meaning = mine.items[e.key] ??
            mineByAr[ar] ??
            (arabicApp ? ar : null) ??
            en.items[e.key] ??
            enByAr[ar] ??
            ar;
        if (meaning == null) continue;
        final icon = en.emoji[e.key];
        final back = icon == null ? meaning : '$icon $meaning';
        cards.add(ImportedCard(e.value, back, tags: learn.levels[e.key] ?? ''));
      }
      if (cards.isNotEmpty) {
        final topic = key.split('.').first;
        final title = level == null
            ? '${name(key)} · ${name(topic)}'
            : '${name(key)} · $level';
        final id = await repo.createDeck(
          title,
          color: Palette.swatches[(key.hashCode & 0x7fffffff) % Palette.swatches.length]
              .toARGB32(),
        );
        await repo.setDeckLanguages(id, front: front, back: myTag);
        await repo.importParsed(id, cards);
      }
      // A branch with nothing to explain counts as done: no endless retry loop.
      if (mounted) _update(() => _added.add(_addedKey(key, level)));
      return cards.length;
    } catch (_) {
      return null;
    }
  }
}
