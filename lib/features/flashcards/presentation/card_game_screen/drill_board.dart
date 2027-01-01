part of '../card_game_screen.dart';

/// One word at a time, four meanings, instant feedback, automatic next card.
/// The word is read aloud when the phone has a voice for its language, else
/// the board is text only and says so once. Variants of the same board:
/// [listenOnly] hides the word until it is answered (listening practice) and
/// [timeLimit] ends the round when the time is up (timed challenge).
class _DrillBoard extends StatefulWidget {
  const _DrillBoard({
    super.key,
    required this.cards,
    required this.speaker,
    required this.random,
    required this.onFinished,
    this.listenOnly = false,
    this.timeLimit,
  });
  final List<CardRow> cards;
  final _GameSpeaker speaker;
  final math.Random random;
  final void Function(_GameResult) onFinished;
  final bool listenOnly;
  final Duration? timeLimit;

  @override
  State<_DrillBoard> createState() => _DrillBoardState();
}

class _DrillBoardState extends State<_DrillBoard> {
  int _index = 0;
  int _answered = 0;
  String? _picked;
  late List<String> _options;
  final List<CardRow> _missed = [];
  Timer? _timer;
  Timer? _clock;
  late int _left = widget.timeLimit?.inSeconds ?? 0;
  bool _done = false;

  /// Listening only: the word has been heard whole at least once.
  /// Options stay closed until then, so a stopped or refused utterance
  /// is never graded as if it had been heard.
  bool _heard = false;
  bool _speakFailed = false;
  final List<CardRow> _played = [];
  int _speakRun = 0;

  CardRow get _card => widget.cards[_index];
  String get _correct => GameRules.tileText(_card.back);
  bool get _timed => widget.timeLimit != null;

  @override
  void initState() {
    super.initState();
    _show();
    if (_timed) _clock = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  @override
  void dispose() {
    _timer?.cancel();
    _clock?.cancel();
    unawaited(widget.speaker.tts.stop());
    super.dispose();
  }

  void _tick() {
    if (!mounted || _done) return;
    setState(() => _left--);
    if (_left <= 0) _finish();
  }

  void _show() {
    _picked = null;
    _heard = false;
    _speakFailed = false;
    _options = StudyRules.choices(_correct, [
      for (final c in widget.cards)
        if (c.id != _card.id) GameRules.tileText(c.back),
    ], widget.random);
    _speak();
  }

  void _speak() {
    if (!widget.listenOnly) {
      unawaited(widget.speaker.say(_card.front, front: true, deck: _card.deckId));
      return;
    }
    final run = ++_speakRun;
    final index = _index;
    unawaited(() async {
      final result = await widget.speaker.say(
        _card.front,
        front: true,
        deck: _card.deckId,
        awaitDone: true,
      );
      if (!mounted || run != _speakRun || index != _index) return;
      // Only a whole hearing opens the options. A replay cut short
      // after that does not un-hear the first one.
      if (result == TtsResult.ok && !_heard) {
        setState(() {
          _heard = true;
          _speakFailed = false;
        });
      } else if (!_heard &&
          (result == TtsResult.unavailable ||
              result == TtsResult.languageUnavailable)) {
        // Playback itself failed (e.g. a network voice with no
        // connection): say so and offer retry or an ungraded skip,
        // never a round that cannot be completed.
        setState(() => _speakFailed = true);
      }
    }());
  }

  void _pick(String option) {
    if (_picked != null || _done) return;
    if (widget.listenOnly && !_heard) return;
    final ok = option == _correct;
    if (!ok) _missed.add(_card);
    _answered++;
    _played.add(_card);
    setState(() => _picked = option);
    final pause = _timed ? (ok ? 350 : 900) : (ok ? 700 : 1500);
    _timer = Timer(Duration(milliseconds: pause), _next);
  }

  /// Skips a card whose playback failed: not answered, not missed,
  /// never graded as heard or as right.
  void _skip() {
    if (_done || _picked != null) return;
    _timer?.cancel();
    _next();
  }

  /// Ends the round once: with the cards answered so far (a timed round may stop early).
  void _finish() {
    if (_done) return;
    _done = true;
    _timer?.cancel();
    _clock?.cancel();
    widget.onFinished(_GameResult(List.of(_played), List.of(_missed)));
  }

  void _next() {
    if (!mounted || _done) return;
    if (_index + 1 >= widget.cards.length) {
      _finish();
      return;
    }
    setState(() {
      _index++;
      _show();
    });
  }

  _TileState _state(String option) {
    if (_picked == null) return _TileState.idle;
    if (option == _correct) return _TileState.done;
    return option == _picked ? _TileState.wrong : _TileState.idle;
  }

  Widget _progress(BuildContext context) {
    final l10n = context.l10n;
    final total = widget.cards.length;
    final label = _timed
        ? context.fmt.number(math.max(_left, 0))
        : l10n.reviewProgress(_index, total);
    final value = _timed ? _left / widget.timeLimit!.inSeconds : _index / total;
    return Padding(
      padding: const EdgeInsets.fromLTRB(Space.page, Space.xs, Space.page, 0),
      child: Row(
        children: [
          Expanded(
            child: GlowBar(value: value, hue: _hue, semanticsLabel: label),
          ),
          const SizedBox(width: Space.sm),
          if (_timed) const Icon(Icons.timer_outlined, size: 16),
          ExcludeSemantics(
            child: Text(label, style: context.text.labelMedium?.copyWith(color: context.lux.ink2)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final word = _card.front;
    final canSpeak = widget.speaker.canSpeak(word, front: true, deck: _card.deckId);
    final hidden = widget.listenOnly && _picked == null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _progress(context),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(Space.page),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if ((_index == 0 || widget.listenOnly) && !canSpeak)
                  Padding(
                    padding: const EdgeInsets.only(bottom: Space.sm),
                    child: Text(
                      l10n.flashcardsTtsLanguageUnavailable,
                      style: context.text.bodySmall?.copyWith(color: context.lux.ink2),
                    ),
                  ),
                AuroraCard(
                  hue: _hue,
                  child: Column(
                    children: [
                      if (hidden)
                        const Icon(Icons.hearing_rounded, size: 40, color: Colors.white)
                      else
                        Text(
                          word,
                          key: const Key('drillWord'),
                          textAlign: TextAlign.center,
                          textDirection: GameRules.isRtl(word)
                              ? TextDirection.rtl
                              : TextDirection.ltr,
                          style: context.text.headlineMedium?.copyWith(color: Colors.white),
                        ),
                      if (canSpeak)
                        IconButton(
                          key: const Key('drillSpeak'),
                          tooltip: l10n.flashcardsReadAloud,
                          color: Colors.white,
                          iconSize: hidden ? 40 : 24,
                          icon: const Icon(Icons.volume_up_rounded),
                          onPressed: _speak,
                        ),
                    ],
                  ),
                ),
                if (widget.listenOnly && _speakFailed && _picked == null) ...[
                  const SizedBox(height: Space.md),
                  Text(
                    l10n.flashcardsTtsUnavailable,
                    style: context.text.bodySmall?.copyWith(color: context.lux.ink2),
                  ),
                  const SizedBox(height: Space.sm),
                  Row(
                    children: [
                      Expanded(
                        child: FilledButton(
                          key: const Key('drillRetry'),
                          onPressed: () {
                            setState(() => _speakFailed = false);
                            _speak();
                          },
                          child: Text(l10n.actionRetry),
                        ),
                      ),
                      const SizedBox(width: Space.sm),
                      Expanded(
                        child: OutlinedButton(
                          key: const Key('drillSkip'),
                          onPressed: _skip,
                          child: Text(l10n.actionSkip),
                        ),
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: Space.lg),
                for (final (i, o) in _options.indexed)
                  Padding(
                    padding: const EdgeInsets.only(bottom: Space.xs),
                    child: _GameTile(
                      key: Key('drillOption_$i'),
                      text: o,
                      state: _state(o),
                      onTap: _picked == null && (!widget.listenOnly || _heard)
                          ? () => _pick(o)
                          : null,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
