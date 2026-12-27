part of '../word_packs_sheet.dart';

extension _PacksAdd on _WordPacksSheetState {
  /// Adds the whole plan as ONE deck named after the language (and level), so the
  /// cards screen stays tidy. Each card carries its topic as a tag (next to its
  /// level), so the topics stay findable inside the deck.
  Future<void> _addAll(_PackPlan plan) async {
    final front = _learn;
    if (front == null || _busy != null) return;
    final chosen = _choices.where((l) => l.tag == front).firstOrNull;
    final language = chosen?.nativeName ?? front;
    final title = plan.level == null ? language : '$language · ${plan.level}';
    _update(() {
      _busy = 'all';
      _doneCount = 0;
      _totalCount = plan.branches.length;
    });
    try {
      final cards = <ImportedCard>[];
      for (final b in plan.branches) {
        if (!mounted) return;
        cards.addAll(_cardsFor(b, plan));
        _update(() => _doneCount++);
      }
      final repo = ref.read(flashcardsRepositoryProvider);
      final myTag = _backTag;
      var imported = cards.length;
      if (cards.isNotEmpty) {
        // The same language pair again (for example after phrases were added to the pack)
        // tops up the deck that already exists: only cards it lacks are added, nothing is
        // changed or removed, and no second copy of the language appears.
        final same = await repo.findDeck(name: title, front: front, back: myTag);
        final id =
            same?.id ??
            await repo.createDeck(
              title,
              category: plan.level ?? '',
              color: Palette.swatches[(front.hashCode & 0x7fffffff) % Palette.swatches.length]
                  .toARGB32(),
            );
        if (same == null) await repo.setDeckLanguages(id, front: front, back: myTag);
        // The word is the identity here, as written: a pack that grew must
        // not add a second card for a front the deck has, and qoʻl must not
        // swallow qol on the way in.
        imported = (await repo.importParsed(id, cards, frontOnly: true)).added;
      }
      if (!mounted) return;
      _update(() => _added.addAll([for (final b in plan.branches) _addedKey(b, plan.level)]));
      showMessage(context, context.l10n.transferImported(imported));
    } catch (_) {
      if (mounted) showMessage(context, context.l10n.errorSaveFailed);
    } finally {
      if (mounted) _update(() => _busy = null);
    }
  }

  /// The cards of one branch, explained in the app language. A word without a meaning in
  /// the app language is left out (see [packMeaning]), never shown in Arabic instead.
  List<ImportedCard> _cardsFor(String key, _PackPlan plan) {
    final (learn, mine, en) = plan.packs;
    // Topic as one tag word (tags split on spaces and commas).
    final topic = packTopicName(
      context.l10n,
      key.split('.').first,
      mine,
      en,
    ).trim().replaceAll(RegExp(r'[,;\s]+'), '_');
    // The section the words belong to travels with every card (tag 'sec_<section>').
    final parts = key.split('.');
    final known = parts.length == 2
        ? ref
              .read(taxonomyProvider)
              .value
              ?.section(parts[0] == 'phrases' ? 'ph_${parts[1]}' : parts[1])
        : null;
    final leaf = known?.id;
    final cards = <ImportedCard>[];
    for (final e in learn.branch(key, level: plan.level).entries) {
      final meaning = plan.meaningOf(e.key);
      if (meaning == null) continue;
      final icon = en.emoji[e.key];
      final back = icon == null ? meaning : '$icon $meaning';
      final tags = [
        learn.levels[e.key] ?? '',
        topic,
        if (leaf != null) 'sec_$leaf',
      ].where((t) => t.isNotEmpty).join(' ');
      final learned = learn.sourceConceptOf(e.key);
      final translated = mine.sourceConceptOf(e.key);
      final source = mine.items[e.key] == meaning && learned == translated ? learned : null;
      cards.add(
        ImportedCard(
          e.value,
          back,
          tags: tags,
          extras: CardExtras(const {}, CardExtras.checkedConceptKey(source)),
        ),
      );
    }
    return cards;
  }
}
