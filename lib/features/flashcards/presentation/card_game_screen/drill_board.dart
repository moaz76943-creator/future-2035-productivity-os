part of '../card_game_screen.dart';

/// Quick drill: one word at a time, four meanings, instant feedback and an
/// automatic next card. The word is read aloud when the phone has a voice
/// for its language; otherwise the drill is text only and says so once.
class _DrillBoard extends StatefulWidget {
  const _DrillBoard({
    super.key,
    required this.cards,
    required this.speaker,
    required this.random,
    required this.onFinished,
  });
  final List<CardRow> cards;
  final _GameSpeaker speaker;
  final math.Random random;
  final void Function(_GameResult) onFinished;

  @override
  State<_DrillBoard> createState() => _DrillBoardState();
}

class _DrillBoardState extends State<_DrillBoard> {
  int _index = 0;
  String? _picked;
  late List<String> _options;
  final List<CardRow> _missed = [];
  Timer? _timer;

  CardRow get _card => widget.cards[_index];
  String get _correct => GameRules.tileText(_card.back);

  @override
  void initState() {
    super.initState();
    _show();
  }

  @override
  void dispose() {
    _timer?.cancel();
    unawaited(widget.speaker.tts.stop());
    super.dispose();
  }

  void _show() {
    _picked = null;
    _options = StudyRules.choices(_correct, [
      for (final c in widget.cards)
        if (c.id != _card.id) GameRules.tileText(c.back),
    ], widget.random);
    unawaited(widget.speaker.say(_card.front, front: true));
  }

  void _pick(String option) {
    if (_picked != null) return;
    final ok = option == _correct;
    if (!ok) _missed.add(_card);
    setState(() => _picked = option);
    _timer = Timer(Duration(milliseconds: ok ? 700 : 1500), _next);
  }

  void _next() {
    if (!mounted) return;
    if (_index + 1 >= widget.cards.length) {
      widget.onFinished(_GameResult(widget.cards.length, List.of(_missed)));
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

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final total = widget.cards.length;
    final word = _card.front;
    final canSpeak = widget.speaker.canSpeak(word, front: true);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(Space.page, Space.xs, Space.page, 0),
          child: Row(
            children: [
              Expanded(
                child: GlowBar(
                  value: _index / total,
                  hue: _hue,
                  semanticsLabel: l10n.reviewProgress(_index, total),
                ),
              ),
              const SizedBox(width: Space.sm),
              ExcludeSemantics(
                child: Text(
                  l10n.reviewProgress(_index, total),
                  style: context.text.labelMedium?.copyWith(color: context.lux.ink2),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(Space.page),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (_index == 0 && !canSpeak)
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
                          icon: const Icon(Icons.volume_up_rounded),
                          onPressed: () => unawaited(widget.speaker.say(word, front: true)),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: Space.lg),
                for (final (i, o) in _options.indexed)
                  Padding(
                    padding: const EdgeInsets.only(bottom: Space.xs),
                    child: _GameTile(
                      key: Key('drillOption_$i'),
                      text: o,
                      state: _state(o),
                      onTap: _picked == null ? () => _pick(o) : null,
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
