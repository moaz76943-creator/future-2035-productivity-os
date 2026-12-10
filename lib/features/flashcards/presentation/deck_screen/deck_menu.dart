part of '../deck_screen.dart';

/// Everything that is not a main action, grouped: add cards, export, deck.
extension _DeckMenuSheet on _DeckScreenState {
  Future<void> _openMenu(DeckRow deck) async {
    final l10n = context.l10n;
    Widget item(_DeckMenu m, IconData icon, String label, {bool danger = false}) => ListTile(
      key: Key('deckMenu_${m.name}'),
      leading: Icon(icon, color: danger ? context.lux.danger : null),
      title: Text(label, style: danger ? TextStyle(color: context.lux.danger) : null),
      onTap: () => Navigator.of(context).pop(m),
    );
    // Levels (A1, N5, HSK1 ...) exist only for cards added from a word pack.
    var levels = const <String>[];
    try {
      levels = CardLevels.present([for (final c in await _repo.practiceCards(deck.id)) c.tags]);
    } on Object {
      levels = const [];
    }
    String? level;
    if (!mounted) return;
    // A side panel slides in from the menu's edge: every extra feature in one calm list.
    final choice = await showGeneralDialog<_DeckMenu>(
      context: context,
      barrierDismissible: true,
      barrierLabel: l10n.actionClose,
      transitionDuration: const Duration(milliseconds: 220),
      transitionBuilder: (ctx, anim, _, child) {
        final rtl = Directionality.of(ctx) == TextDirection.rtl;
        return SlideTransition(
          position: Tween(
            begin: Offset(rtl ? -1 : 1, 0),
            end: Offset.zero,
          ).animate(CurvedAnimation(parent: anim, curve: Curves.easeOutCubic)),
          child: child,
        );
      },
      pageBuilder: (ctx, _, _) => Align(
        alignment: AlignmentDirectional.centerEnd,
        child: Material(
          key: const Key('deckSidePanel'),
          color: ctx.lux.surface,
          elevation: 8,
          borderRadius: const BorderRadiusDirectional.horizontal(start: Radius.circular(Radii.xl)),
          child: SizedBox(
            width: math.min(320, MediaQuery.sizeOf(ctx).width * 0.85),
            height: double.infinity,
            child: SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.only(bottom: Space.md),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(Space.page, Space.lg, Space.page, 0),
                      child: Text(
                        deck.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: ctx.text.titleLarge?.copyWith(fontWeight: FontWeight.w700),
                      ),
                    ),
                    SectionHeader(title: l10n.flashGamesTitle),
                    if (levels.isNotEmpty)
                      StatefulBuilder(
                        builder: (_, setLevel) => Padding(
                          padding: const EdgeInsets.symmetric(horizontal: Space.page),
                          child: Wrap(
                            spacing: Space.xs,
                            runSpacing: Space.xs,
                            children: [
                              for (final l in [null, ...levels])
                                LuminousChoiceChip(
                                  key: Key('gameLevel_${l ?? 'all'}'),
                                  label: Text(l ?? l10n.filterAll),
                                  selected: level == l,
                                  onSelected: (_) => setLevel(() => level = l),
                                ),
                            ],
                          ),
                        ),
                      ),
                    for (final k in GameKind.values)
                      ListTile(
                        key: Key('deckMenu_game_${k.name}'),
                        leading: Icon(gameIcon(k)),
                        title: Text(gameTitle(l10n, k)),
                        onTap: () {
                          Navigator.of(ctx).pop();
                          unawaited(context.push(Routes.cardGame(deck.id, k.name, level: level)));
                        },
                      ),
                    SectionHeader(title: l10n.flashMenuAdd),
                    item(_DeckMenu.paste, Icons.content_paste_rounded, l10n.flashPasteCards),
                    item(_DeckMenu.importFile, Icons.download_rounded, l10n.actionImport),
                    SectionHeader(title: l10n.actionExport),
                    item(_DeckMenu.exportJson, Icons.share_outlined, l10n.flashShareDeck),
                    item(_DeckMenu.exportCsv, Icons.table_view_rounded, l10n.transferDeckFormats),
                    SectionHeader(title: l10n.flashMenuDeck),
                    item(_DeckMenu.edit, Icons.edit_outlined, l10n.deckEdit),
                    item(_DeckMenu.pair, Icons.translate_rounded, l10n.pairTitle),
                    item(_DeckMenu.stats, Icons.insights_rounded, l10n.flashcardsStats),
                    item(
                      _DeckMenu.statsTop,
                      ref.read(sectionPrefsProvider).value?.showStats ?? false
                          ? Icons.check_box_outlined
                          : Icons.check_box_outline_blank_rounded,
                      l10n.sectionsShowStats,
                    ),
                    item(_DeckMenu.layout, Icons.view_agenda_outlined, l10n.flashcardsLayoutTitle),
                    item(_DeckMenu.speech, Icons.record_voice_over_outlined, l10n.speechTitle),
                    if (_sectionsNow != null)
                      item(_DeckMenu.reorder, Icons.swap_vert_rounded, l10n.sectionsReorder),
                    item(
                      _DeckMenu.delete,
                      Icons.delete_outline_rounded,
                      l10n.flashcardsDeleteDeck,
                      danger: true,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
    if (choice == null || !mounted) return;
    switch (choice) {
      case _DeckMenu.paste:
        await _paste();
      case _DeckMenu.importFile:
        await _import();
      case _DeckMenu.exportJson:
        await _export(deck);
      case _DeckMenu.exportCsv:
        await _exportFormats(deck);
      case _DeckMenu.edit:
        await _editDeck(deck);
      case _DeckMenu.pair:
        await showDeckLanguagePair(context, ref, deck);
      case _DeckMenu.stats:
        await context.push(Routes.deckStats(deck.id));
      case _DeckMenu.statsTop:
        _setPrefs((p) => p.copyWith(showStats: !p.showStats));
      case _DeckMenu.layout:
        await showLayoutSheet(context, deck);
      case _DeckMenu.speech:
        await showSpeechSheet(context, deck);
      case _DeckMenu.reorder:
        await _reorderSectionsSheet();
      case _DeckMenu.delete:
        await _deleteDeck(deck);
    }
  }

  /// The side menu's way to drag the sections (words and phrases) into the user's own order.
  Future<void> _reorderSectionsSheet() {
    final d = _sectionsNow;
    if (d == null) return Future<void>.value();
    return showAppSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => SectionsReorderSheet(
        views: d.views,
        onReorder: (parent, uids) => _editSections((e) => e.reorder(parent, uids)),
      ),
    );
  }

  /// Reads the list as shown (filters, search and order apply), hands-free.
  Future<void> _toggleListen(DeckRow deck) async {
    final listen = ref.read(listenControllerProvider.notifier);
    if (ref.read(listenControllerProvider).active) {
      listen.stop();
      return;
    }
    if (_shown.isEmpty) {
      showMessage(context, context.l10n.flashListenEmpty);
      return;
    }
    final mode = await _pickListenMode();
    if (mode == null || !mounted) return;
    listen.start(
      _shown,
      frontTag: deck.frontLang,
      backTag: deck.backLang,
      appTag: Localizations.localeOf(context).toLanguageTag(),
      swapped: ref.read(deckViewPrefsProvider).swapped,
      mode: mode,
    );
  }

  /// The three ways to listen: the language being learned, the user's own, or both.
  Future<ListenMode?> _pickListenMode() {
    final l10n = context.l10n;
    Widget tile(ListenMode m, IconData icon, String label) => ListTile(
      key: Key('listenMode_${m.name}'),
      leading: Icon(icon),
      title: Text(label),
      onTap: () => Navigator.of(context).pop(m),
    );
    return showAppSheet<ListenMode>(
      context: context,
      showDragHandle: true,
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.headphones_rounded),
              title: Text(l10n.flashListen, style: context.text.titleMedium),
            ),
            tile(ListenMode.target, Icons.record_voice_over_rounded, l10n.listenSpeakTarget),
            tile(ListenMode.native, Icons.person_rounded, l10n.listenSpeakNative),
            tile(ListenMode.both, Icons.swap_horiz_rounded, l10n.listenSpeakBoth),
          ],
        ),
      ),
    );
  }

  /// Reads one row's first column, or with [back] its second column.
  Future<void> _speakRow(DeckRow deck, CardRow card, {bool back = false}) async {
    final s = ref.read(settingsProvider);
    final swapped = ref.read(deckViewPrefsProvider).swapped != back;
    final tag = swapped ? deck.backLang : deck.frontLang;
    final eff = resolveSpeechTag(
      swapped ? card.back : card.front,
      tag,
      Localizations.localeOf(context).toLanguageTag(),
    );
    final l10n = context.l10n;
    final r = await ref
        .read(ttsServiceProvider)
        .speak(
          swapped ? card.back : card.front,
          languageTag: eff,
          rate: s.flashSpeechRatePercent / 100,
          repeat: s.flashSpeechRepeat,
          pauseMs: s.flashSpeechPauseTenths * 100,
          voice: s.flashVoices[languageCode(eff)],
        );
    if (!mounted) return;
    final message = switch (r) {
      TtsResult.languageUnavailable => l10n.flashcardsTtsLanguageUnavailable,
      TtsResult.unavailable => l10n.flashcardsTtsUnavailable,
      _ => null,
    };
    if (message != null) showMessage(context, message);
  }
}
