part of '../word_packs_sheet.dart';

/// What the chosen language offers at the chosen level: topics, their branches
/// (each topic becomes a tag in the one deck) and the word count. Only words that have
/// a meaning in the app language count, so the numbers match what is really added.
class _PackPlan {
  const _PackPlan({
    required this.packs,
    required this.levelCounts,
    required this.level,
    required this.ready,
    required this.words,
    required this.meaningOf,
  });

  final LoadedPacks packs;
  final Map<String, int> levelCounts;
  final String? level;

  /// Topic id -> branch ids with enough words.
  final Map<String, List<String>> ready;

  /// Words that will be added (those with a meaning in the app language).
  final int words;

  /// The meaning of a word key in the app language, or null when none is known.
  final String? Function(String key) meaningOf;

  List<String> get branches => [for (final t in ready.values) ...t];
}

extension _PacksBody on _WordPacksSheetState {
  /// Null while loading or after a failure.
  _PackPlan? _plan() {
    final data = _data;
    if (data == null) return null;
    final (learn, mine, en) = data;
    final levelCounts = learn.levelCounts();
    final level = _level != null && levelCounts.containsKey(_level) ? _level : null;
    final minWords = level == null ? 5 : 1;
    // List packs use their own ids but share Arabic meanings: match through them.
    final mineByAr = mine.byArabic();
    final enByAr = en.byArabic();
    final appCode = packCode(_backTag);
    final enKeys = en.keyByWord();
    String? meaningOf(String key) => packMeaning(
      key,
      learn: learn,
      mine: mine,
      en: en,
      arabicApp: appCode == 'ar',
      mineByArabic: mineByAr,
      enByArabic: enByAr,
      appCode: appCode,
      enKeyByWord: enKeys,
    );
    int translated(String b) =>
        learn.branch(b, level: level).keys.where((k) => meaningOf(k) != null).length;
    // English order first, then branches only this language has (list packs
    // use their own ids), so no branch with words is ever left out.
    final ready = <String, List<String>>{};
    var words = 0;
    for (final tree in [en.tree(), learn.tree()]) {
      for (final e in tree.entries) {
        for (final b in e.value) {
          final n = translated(b);
          if (n < minWords) continue;
          final list = ready.putIfAbsent(e.key, () => []);
          if (list.contains(b)) continue;
          list.add(b);
          words += n;
        }
      }
    }
    return _PackPlan(
      packs: data,
      levelCounts: levelCounts,
      level: level,
      ready: ready,
      words: words,
      meaningOf: meaningOf,
    );
  }

  String _name(String id) {
    final (_, mine, en) = _data!;
    return packTopicName(context.l10n, id, mine, en);
  }

  List<Widget> _packsSection(AppLocalizations l10n, TextStyle? muted, _PackPlan? plan) {
    final chosen = _choices.where((l) => l.tag == _learn).firstOrNull;
    return [
      if (chosen != null)
        Padding(
          padding: const EdgeInsets.only(bottom: Space.sm),
          child: ListTile(
            key: const Key('wordPacksChosen'),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(Radii.md),
              side: BorderSide(color: context.lux.hairline),
            ),
            leading: const Icon(Icons.translate_rounded),
            title: Text(chosen.nativeName),
            trailing: const Icon(Icons.swap_horiz_rounded),
            onTap: _backToLanguages,
          ),
        ),
      if (chosen != null) _backTile(l10n),
      if (_failed)
        Column(
          key: const Key('wordPacksError'),
          children: [
            const Icon(Icons.cloud_off_rounded, size: 40),
            const SizedBox(height: Space.xs),
            Text(l10n.wordPacksFailed, style: muted, textAlign: TextAlign.center),
            const SizedBox(height: Space.xs),
            FilledButton.tonalIcon(
              key: const Key('wordPacksRetry'),
              onPressed: () => _pick(_learn!),
              icon: const Icon(Icons.refresh_rounded),
              label: Text(l10n.actionRetry),
            ),
          ],
        )
      else if (plan == null)
        Padding(
          padding: const EdgeInsets.all(Space.lg),
          child: Column(
            children: [
              const CircularProgressIndicator(),
              const SizedBox(height: Space.sm),
              Text(l10n.stateLoading, style: muted),
            ],
          ),
        )
      else ...[
        // The level filter always stays, so an empty level is never a dead end.
        WordPackLevelBar(
          scale: plan.packs.$1.scale,
          totalWords: plan.packs.$1.items.length,
          levelCounts: plan.levelCounts,
          selected: plan.level,
          onSelected: (v) => _update(() => _level = v),
        ),
        if (plan.branches.isEmpty)
          Text(l10n.wordPacksEmpty, style: muted)
        else
          // The whole language (or chosen level) is added as one deck; topics become tags.
          for (final t in plan.ready.entries)
            ListTile(
              key: Key('wordTopic_${t.key}'),
              contentPadding: EdgeInsets.zero,
              leading: Text(plan.packs.$3.emoji[t.key] ?? '', style: context.text.titleLarge),
              title: Text(_name(t.key)),
              subtitle: Text(
                t.value.map(_name).join(' · '),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
      ],
    ];
  }

  /// The pinned main button: add (with progress), then a way back to the decks.
  Widget _addBar(AppLocalizations l10n, _PackPlan plan) {
    final done = plan.branches.every((b) => _added.contains(_addedKey(b, plan.level)));
    final busy = _busy != null;
    final Widget button;
    if (done) {
      button = FilledButton.icon(
        key: const Key('wordPacksAddAll'),
        onPressed: () => Navigator.maybePop(context),
        icon: const Icon(Icons.check_circle_rounded),
        label: Text(l10n.dashOpenDecks),
      );
    } else {
      button = FilledButton.icon(
        key: const Key('wordPacksAddAll'),
        onPressed: busy ? null : () => _addAll(plan),
        icon: busy
            ? const SizedBox.square(
                dimension: 18,
                child: CircularProgressIndicator(strokeWidth: 2.4),
              )
            : const Icon(Icons.download_rounded),
        label: Text(
          busy
              ? '${l10n.stateLoading} $_doneCount/$_totalCount'
              : '${l10n.starterAdd} · ${l10n.deckCards(plan.words)}',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      );
    }
    return DecoratedBox(
      decoration: BoxDecoration(
        color: context.lux.surface,
        border: Border(top: BorderSide(color: context.lux.hairline)),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(Space.page, Space.sm, Space.page, 0),
        child: ConstrainedBox(constraints: const BoxConstraints(minHeight: 52), child: button),
      ),
    );
  }
}
