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
        cards.addAll(_cardsFor(b, plan.packs, level: plan.level));
        _update(() => _doneCount++);
      }
      final repo = ref.read(flashcardsRepositoryProvider);
      final myTag = context.language.tag;
      if (cards.isNotEmpty) {
        final id = await repo.createDeck(
          title,
          category: plan.level ?? '',
          color: Palette.swatches[(front.hashCode & 0x7fffffff) % Palette.swatches.length]
              .toARGB32(),
        );
        await repo.setDeckLanguages(id, front: front, back: myTag);
        await repo.importParsed(id, cards);
      }
      if (!mounted) return;
      _update(() => _added.addAll([for (final b in plan.branches) _addedKey(b, plan.level)]));
      showMessage(context, context.l10n.transferImported(cards.length));
    } catch (_) {
      if (mounted) showMessage(context, context.l10n.errorSaveFailed);
    } finally {
      if (mounted) _update(() => _busy = null);
    }
  }

  /// The cards of one branch, explained in the app language where possible.
  List<ImportedCard> _cardsFor(String key, LoadedPacks packs, {String? level}) {
    final (learn, mine, en) = packs;
    final myTag = context.language.tag;
    // Topic as one tag word (tags split on spaces and commas).
    final topic = packTopicName(context.l10n, key.split('.').first, mine, en)
        .trim()
        .replaceAll(RegExp(r'[,;\s]+'), '_');
    // List packs use their own ids but share Arabic meanings: match through them.
    final mineByAr = mine.byArabic();
    final enByAr = en.byArabic();
    // Arabic meanings ship inside list packs: an Arabic app uses them directly.
    final arabicApp = packCode(myTag) == 'ar';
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
      final tags = [learn.levels[e.key] ?? '', topic].where((t) => t.isNotEmpty).join(' ');
      cards.add(ImportedCard(e.value, back, tags: tags));
    }
    return cards;
  }
}
