part of '../review_screen.dart';

extension _ReviewViews on _ReviewScreenState {
  Widget _body(BuildContext context) {
    final l10n = context.l10n;
    final queue = _queue;
    if (_failed) {
      return ErrorState(
        title: l10n.errorGenericTitle,
        message: l10n.errorLoadFailed,
        retryLabel: l10n.actionRetry,
        onRetry: () {
          _update(() => _failed = false);
          _load();
        },
      );
    }
    if (queue == null) return LoadingState(label: l10n.stateLoading, rows: 2);
    if (queue.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(Space.page),
        child: EmptyState(
          icon: Icons.check_circle_outline_rounded,
          hue: _hue,
          title: l10n.flashcardsNothingToStudy,
          message: switch (widget.scope) {
            StudyScope.practiceMistakes => l10n.studyNoMistakes,
            StudyScope.scheduled => l10n.deckNothingDue,
            _ => l10n.studyNoMatchingCards,
          },
          actionLabel: l10n.actionBack,
          onAction: () => Navigator.of(context).maybePop(),
        ),
      );
    }
    if (_index >= queue.length) return _ReviewAnswerViews(this)._summary(context);

    final card = queue[_index];
    final question = _question(card);
    final layout = ref.watch(cardLayoutProvider(widget.deckId)).value ?? const CardLayout();
    final mediaState = ref.watch(cardMediaProvider(card.id));
    final media = mediaState.value ?? const <CardMediaRow>[];
    final extras = CardExtras.decode(card.extra);
    final uploadedAnswerImage = _image(media, question: false, card: card);
    final shouldUsePackAnswer = _flipped && mediaState.hasValue && uploadedAnswerImage == null;
    final deck = shouldUsePackAnswer
        ? ref.watch(deckProvider(widget.deckId)).value
        : null;
    var conceptKey = extras.conceptKey;
    if (shouldUsePackAnswer && conceptKey == null &&
        card.tags.split(RegExp(r'[,;\s]+')).any((tag) => tag.startsWith('sec_'))) {
      if (deck != null && deck.frontLang.isNotEmpty && deck.backLang.isNotEmpty) {
        conceptKey = ref
            .watch(legacyPackPicturesProvider((deck.frontLang, deck.backLang)))
            .value
            ?.exactConcept(card.front, card.back);
      }
    }
    final pictureRequest = shouldUsePackAnswer && conceptKey != null
        ? (key: conceptKey, front: deck?.frontLang, back: deck?.backLang)
        : null;
    final packAnswerImage = pictureRequest == null
        ? null
        : ref.watch(curatedWordPictureProvider(pictureRequest)).value;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(Space.page, Space.xs, Space.page, 0),
          child: Row(
            children: [
              Expanded(
                child: GlowBar(
                  value: _index / queue.length,
                  hue: _hue,
                  semanticsLabel: l10n.reviewProgress(_index, queue.length),
                ),
              ),
              const SizedBox(width: Space.sm),
              ExcludeSemantics(
                child: Text(
                  l10n.reviewProgress(_index, queue.length),
                  style: context.text.labelMedium?.copyWith(color: context.lux.ink2),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.all(Space.page),
            // The user's flashcard text size (Settings → Appearance).
            child: MediaQuery(
              data: MediaQuery.of(context).copyWith(
                textScaler: TextScaler.linear(
                  MediaQuery.textScalerOf(context).scale(1) *
                      ref.watch(settingsProvider.select((s) => s.flashTextPercent)) /
                      100,
                ),
              ),
              child: Opacity(
                opacity: _calm ? 0.88 : 1,
                child: _FlipCard(
                key: ValueKey('card-$_index'),
                front: question,
                back: _answer(card),
                extras: extras,
                flipped: _flipped,
                hideFront: !_questionShown && !_flipped,
                onRevealFront: () => _update(() => _questionShown = true),
                verdict: _match,
                onSpeakField: _speakField,
                onSpeakQuestion: () => _speakSide(card, question: true),
                onSpeakAnswer: () => _speakSide(card, question: false),
                layout: layout,
                items: _answerItems(card, layout),
                questionItems: _sideItems(card, layout, question: true),
                questionImage: _image(media, question: true, card: card),
                answerImage: uploadedAnswerImage ?? packAnswerImage,
                onZoomAnswerImage: pictureRequest != null && packAnswerImage != null
                    ? () => _zoomPackPicture(context, pictureRequest, packAnswerImage)
                    : null,
                onPlayQuestionAudio: _audioOf(media, question: true, card: card),
                onPlayAnswerAudio: _audioOf(media, question: false, card: card),
                lapses: card.lapses,
                stability: card.stability,
                revealed: layout.stepReveal ? _revealed : 1 << 30,
                onRevealMore: layout.stepReveal ? () => _update(() => _revealed++) : null,
                // Answer modes flip only by answering.
                onFlip: _mode == StudyMode.typed || (_mode == StudyMode.choice && _hasChoices)
                    ? null
                    : () {
                        _update(() => _flipped = !_flipped);
                        if (_flipped) _answerShown(card);
                      },
                ),
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(Space.page, 0, Space.page, Space.lg),
          child: _flipped
              ? _ReviewAnswerViews(this)._afterAnswer(card)
              : _beforeAnswer(card),
        ),
      ],
    );
  }

  void _zoomPackPicture(
    BuildContext context, CuratedPictureRequest request, Uint8List fallback,
  ) {
    final large = ref.read(curatedWordMediaProvider).imageFor(
      request.key,
      frontLocale: request.front,
      backLocale: request.back,
      large: true,
    );
    unawaited(showDialog<void>(
      context: context,
      builder: (dialogContext) => Dialog(
        child: Stack(
          children: [
            AspectRatio(
              aspectRatio: 1,
              child: InteractiveViewer(
                maxScale: 4,
                child: FutureBuilder<Uint8List?>(
                  future: large,
                  builder: (_, snapshot) => Image.memory(
                    snapshot.data ?? fallback,
                    fit: BoxFit.contain,
                    gaplessPlayback: true,
                    errorBuilder: (_, _, _) =>
                        Image.memory(fallback, fit: BoxFit.contain),
                  ),
                ),
              ),
            ),
            PositionedDirectional(
              end: 0,
              top: 0,
              child: CloseButton(onPressed: () => Navigator.of(dialogContext).pop()),
            ),
          ],
        ),
      ),
    ));
  }

  Widget _beforeAnswer(CardRow card) {
    final l10n = context.l10n;
    switch (_mode) {
      case StudyMode.typed:
        return Row(
          children: [
            Expanded(
              child: TextField(
                key: const Key('typedAnswerField'),
                controller: _typed,
                autofocus: true,
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => _checkTyped(card),
                decoration: InputDecoration(hintText: l10n.studyTypeAnswer),
              ),
            ),
            const SizedBox(width: Space.sm),
            ValueListenableBuilder<TextEditingValue>(
              valueListenable: _typed,
              builder: (_, v, _) => FilledButton(
                key: const Key('checkAnswerButton'),
                style: FilledButton.styleFrom(minimumSize: const Size(0, 52)),
                onPressed: v.text.trim().isEmpty ? null : () => _checkTyped(card),
                child: Text(l10n.studyCheck),
              ),
            ),
          ],
        );
      case StudyMode.choice when _hasChoices:
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (i, o) in (_options ?? const <String>[]).indexed)
              Padding(
                padding: const EdgeInsets.only(bottom: Space.xs),
                child: OutlinedButton(
                  key: Key('choice_$i'),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(52),
                    alignment: AlignmentDirectional.centerStart,
                  ),
                  onPressed: () => _pick(card, o),
                  // Never cut: long or composed text wraps, in its own direction.
                  child: Text(
                    o,
                    textAlign: TextAlign.start,
                    textDirection: Bidi.detectRtlDirectionality(o)
                        ? TextDirection.rtl
                        : TextDirection.ltr,
                  ),
                ),
              ),
          ],
        );
      default:
        return FilledButton.icon(
          key: const Key('showAnswerButton'),
          style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
          onPressed: () {
            _update(() => _flipped = true);
            _answerShown(card);
          },
          icon: const Icon(Icons.flip_rounded),
          label: Text(l10n.reviewShowAnswer),
        );
    }
  }
}
