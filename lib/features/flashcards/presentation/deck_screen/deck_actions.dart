part of '../deck_screen.dart';

extension _DeckActions on _DeckScreenState {
  Future<void> _editDeck(DeckRow deck) async {
    final r = await showDeckForm(context, initial: deck);
    if (r == null || !mounted) return;
    try {
      await _repo.updateDeck(
        deck.id,
        name: r.name,
        description: r.description,
        category: r.category,
        color: r.color,
        dailyNewLimit: r.dailyNewLimit,
        dailyReviewTarget: r.dailyReviewTarget,
      );
    } catch (_) {
      if (mounted) showMessage(context, context.l10n.errorSaveFailed);
    }
  }

  Future<void> _deleteDeck(DeckRow deck) async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.maybeOf(context);
    final repo = _repo;
    await Navigator.of(context).maybePop();
    await repo.deleteDeck(deck.id);
    messenger
      ?..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(l10n.deletedItem),
          behavior: SnackBarBehavior.floating,
          action: SnackBarAction(
            label: l10n.actionUndo,
            onPressed: () => repo.restoreDeck(deck.id),
          ),
        ),
      );
  }

  /// Cards from the clipboard: the same preview and column mapping as a file.
  Future<void> _paste() async {
    final l10n = context.l10n;
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    if (!mounted) return;
    final text = data?.text ?? '';
    if (text.trim().isEmpty) {
      showMessage(context, l10n.flashClipboardEmpty);
      return;
    }
    // Only text that reads as cards is filled in; anything else on the clipboard
    // (a password, a link, a command) is never shown here.
    await _import(initialText: looksLikeCards(text) ? text : '');
  }

  Future<void> _import({String initialText = ''}) async {
    final l10n = context.l10n;
    final choice = await showDialog<Object>(
      context: context,
      builder: (ctx) => _ImportDialog(initialText: initialText),
    );
    if (choice == null || !mounted) return;
    try {
      final r = switch (choice) {
        // Mapped CSV/TSV rows from the preview step.
        final ParsedImport p => await _repo.importParsed(
          widget.deckId,
          p.cards,
          invalid: p.invalid,
        ),
        final String source when source.trim().isNotEmpty => await _repo.importCards(
          widget.deckId,
          source,
        ),
        _ => null,
      };
      if (r == null || !mounted) return;
      if (!mounted) return;
      final result = r.duplicates == 0 && r.invalid == 0
          ? l10n.importCardsResult(r.added)
          : l10n.importCardsResultDetail(r.added, r.duplicates, r.invalid);
      showMessage(
        context,
        // Kept, and said out loud: these cards resemble ones the deck holds
        // (qol beside qoʻl, a second sense of one front) and an import used
        // to delete them instead. The existing possible-duplicate wording
        // carries the count until a sentence of its own is translated.
        r.similar == 0 ? result : '$result · ${l10n.flashcardsDuplicateTitle}: ${r.similar}',
      );
    } catch (_) {
      if (mounted) showMessage(context, l10n.importFailed);
    }
  }

  Future<void> _export(DeckRow deck) async {
    final l10n = context.l10n;
    final String json;
    try {
      json = await _repo.exportDeck(deck.id);
    } catch (_) {
      if (mounted) showMessage(context, l10n.errorGenericMessage);
      return;
    }
    if (!mounted) return;
    final action = await showAppSheet<String>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: Space.page),
              child: Semantics(
                header: true,
                child: Text(l10n.flashcardsExportTitle, style: ctx.text.titleLarge),
              ),
            ),
            const SizedBox(height: Space.xs),
            ListTile(
              leading: const Icon(Icons.share_rounded),
              title: Text(l10n.actionShare),
              onTap: () => Navigator.pop(ctx, 'share'),
            ),
            ListTile(
              key: const Key('exportCopyTile'),
              leading: const Icon(Icons.copy_rounded),
              title: Text(l10n.flashcardsCopyToClipboard),
              onTap: () => Navigator.pop(ctx, 'copy'),
            ),
            const SizedBox(height: Space.md),
          ],
        ),
      ),
    );
    if (!mounted) return;
    if (action == 'copy') {
      await Clipboard.setData(ClipboardData(text: json));
      if (mounted) showMessage(context, l10n.exportCopied);
    } else if (action == 'share') {
      // A file the other phone opens directly; falls back to text, then to copying.
      await shareJsonFile(context, deck.name, json, message: generalShareText(l10n));
    }
  }

  /// The deck as Excel, CSV, Word or PDF (the same columns the import
  /// reads), and — once something was actually studied — the learned
  /// cards alone as a printable PDF workbook and an Anki package with
  /// their schedule.
  Future<void> _exportFormats(DeckRow deck) async {
    final l10n = context.l10n;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final encoder = ref.read(transferEncoderProvider);
    final db = ref.read(databaseProvider);
    final transfer = CardsTransfer(db);
    final learned = await LearnedCardsExport(db).load(deck.id);
    if (!mounted) return;
    return showTransferSheet(
      context,
      exports: [
        ExportGroup(
          formats: const [
            TransferFormat.xlsx,
            TransferFormat.csv,
            TransferFormat.docx,
            TransferFormat.pdf,
          ],
          build: (f) async => (
            safeFileName(deck.name, f, fallback: 'deck'),
            await encoder.table(await transfer.table(deck.id, deck.name, l10n, rtl: rtl), f),
          ),
        ),
        if (learned.cards.isNotEmpty)
          ExportGroup(
            label: l10n.exportLearnedCards,
            formats: const [TransferFormat.pdf, TransferFormat.anki],
            build: (f) async => (
              safeFileName(deck.name, f, fallback: 'deck'),
              switch (f) {
                TransferFormat.anki => await buildAnkiPackage(
                  deckName: deck.name,
                  cards: learned.cards,
                  fieldNames: [
                    l10n.cardFront,
                    l10n.cardBack,
                    for (final field in CardField.values) cardFieldLabel(l10n, field),
                  ],
                  temp: await getTemporaryDirectory(),
                ),
                _ => await encoder.doc(
                  learnedWorkbookDoc(
                    deckName: deck.name,
                    cards: learned.cards,
                    rtl: rtl,
                    labels: WorkbookLabels(
                      summary: l10n.exportLearnedSummary(learned.cards.length, learned.total),
                      practice: l10n.studyMorePractice,
                      answers: l10n.exportWorkbookAnswers,
                      example: cardFieldLabel(l10n, CardField.example),
                      explanation: cardFieldLabel(l10n, CardField.explanation),
                      notes: cardFieldLabel(l10n, CardField.notes),
                    ),
                  ),
                  f,
                  textColumnLabel: deck.name,
                ),
              },
            ),
          ),
      ],
    );
  }

  Future<void> _toggleSuspend(CardRow card) async {
    final l10n = context.l10n;
    final repo = _repo;
    await repo.setSuspended(card.id, !card.suspended);
    if (!mounted) return;
    showUndoSnack(
      context,
      card.suspended ? l10n.flashcardsResumed : l10n.flashcardsSuspended,
      onUndo: () => repo.setSuspended(card.id, card.suspended),
    );
  }

  Future<String?> _pickDeck(String exceptId) async {
    final l10n = context.l10n;
    final decks = (await _repo.watchDecks().first).where((d) => d.id != exceptId).toList();
    if (!mounted) return null;
    if (decks.isEmpty) {
      showMessage(context, l10n.flashcardsNoOtherDeck);
      return null;
    }
    return showAppSheet<String>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: Space.page),
              child: Text(l10n.flashcardsMoveTo, style: ctx.text.titleLarge),
            ),
            for (final d in decks)
              ListTile(
                leading: Icon(Icons.style_rounded, color: Color(d.color)),
                title: Text(d.name),
                onTap: () => Navigator.pop(ctx, d.id),
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _cardAction(CardRow card, _CardAction a) async {
    final l10n = context.l10n;
    switch (a) {
      case _CardAction.favorite:
        await _repo.setFavorite([card.id], !card.favorite);
      case _CardAction.duplicate:
        final id = await _repo.duplicateCard(card.id);
        final copy = await _repo.getCard(id);
        if (mounted && copy != null) {
          await showCardForm(context, deckId: card.deckId, initial: copy);
        }
      case _CardAction.move:
        final to = await _pickDeck(card.deckId);
        if (to == null) return;
        await _repo.moveCards([card.id], to);
        if (mounted) {
          showUndoSnack(
            context,
            l10n.flashcardsMoved(1),
            onUndo: () => _repo.moveCards([card.id], card.deckId),
          );
        }
      case _CardAction.suspend:
        await _toggleSuspend(card);
      case _CardAction.conjugate:
        final deck = ref.read(deckProvider(widget.deckId)).value;
        if (deck != null && mounted) {
          await showConjugation(context, lang: deck.frontLang, lemma: card.front.trim().toLowerCase());
        }
    }
  }

  Future<void> _bulk(String action, List<CardRow> all) async {
    final l10n = context.l10n;
    final ids = _selected.toList();
    final repo = _repo;
    switch (action) {
      case 'favorite':
        final allFav = all.where((c) => _selected.contains(c.id)).every((c) => c.favorite);
        await repo.setFavorite(ids, !allFav);
      case 'suspend':
        final allSusp = all.where((c) => _selected.contains(c.id)).every((c) => c.suspended);
        await repo.setSuspendedMany(ids, !allSusp);
      case 'tag':
        final tag = await promptText(
          context,
          title: l10n.flashcardsAddTag,
          hint: l10n.flashcardsTagHint,
        );
        if (tag == null || tag.trim().isEmpty) return;
        // Snapshot who already carried the (normalised) tag before adding it,
        // so undo removes it only from cards this tap actually tagged.
        final normalized = repo.normalizeTag(tag);
        final already = <String>{
          for (final c in all)
            if (_selected.contains(c.id) &&
                c.tags.split(RegExp(r'[,\s]+')).contains(normalized))
              c.id,
        };
        await repo.addTag(ids, tag);
        if (mounted) {
          final added = ids.where((id) => !already.contains(id)).toList();
          showUndoSnack(
            context,
            l10n.flashcardsTagAdded(added.length, normalized),
            onUndo: added.isEmpty ? null : () => repo.removeTag(added, tag),
          );
        }
      case 'move':
        final to = await _pickDeck(widget.deckId);
        if (to == null) return;
        await repo.moveCards(ids, to);
        if (mounted) {
          showUndoSnack(
            context,
            l10n.flashcardsMoved(ids.length),
            onUndo: () => repo.moveCards(ids, widget.deckId),
          );
        }
      case 'section':
        final uid = await _pickSection();
        if (uid == null) return;
        // Snapshot each card's previous section (null = none) before the move,
        // so one wrong tap on a large selection can be undone exactly.
        final prior = <String, String?>{
          for (final c in all)
            if (_selected.contains(c.id)) c.id: sectionTagOf(c.tags),
        };
        await repo.setSection(ids, uid.substring(2));
        if (mounted) {
          showUndoSnack(
            context,
            l10n.flashcardsMoved(ids.length),
            onUndo: () {
              final bySection = <String?, List<String>>{};
              prior.forEach((id, section) => bySection.putIfAbsent(section, () => []).add(id));
              for (final entry in bySection.entries) {
                repo.setSection(entry.value, entry.key);
              }
            },
          );
        }
      case 'delete':
        await repo.deleteCards(ids);
        if (mounted) {
          showUndoSnack(context, l10n.deletedItem, onUndo: () => repo.restoreCards(ids));
        }
    }
    if (mounted) _update(_selected.clear);
  }

  Future<void> _deleteCard(CardRow card) async {
    final repo = _repo;
    await repo.deleteCard(card.id);
    if (!mounted) return;
    showUndoSnack(context, context.l10n.deletedItem, onUndo: () => repo.restoreCard(card.id));
  }
}
