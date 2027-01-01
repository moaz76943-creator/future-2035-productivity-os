part of '../card_game_screen.dart';

/// Complete the sentence: the card's own example with its word hidden (___)
/// and four words to choose from (the word plus three from other cards).
/// After the answer the whole sentence shows and is read aloud when the phone
/// has a voice for the front language; otherwise it is text only.
class _SentenceBoard extends StatefulWidget {
  const _SentenceBoard({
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
  State<_SentenceBoard> createState() => _SentenceBoardState();
}

class _SentenceBoardState extends State<_SentenceBoard> {
  late final List<SentenceItem> _items = SentenceRules.items(widget.cards);
  int _index = 0;
  String? _picked;
  late List<String> _options;
  final List<CardRow> _missed = [];
  Timer? _timer;
  bool _done = false;

  SentenceItem get _item => _items[_index];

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
    _options = StudyRules.choices(_item.word, [
      for (final c in widget.cards)
        if (c.id != _item.card.id) c.front.trim(),
    ], widget.random);
  }

  void _pick(String option) {
    if (_picked != null || _done) return;
    final ok = option == _item.word;
    if (!ok) _missed.add(_item.card);
    setState(() => _picked = option);
    unawaited(
      widget.speaker.say(_item.full, front: true, deck: _item.card.deckId).catchError((Object _) => TtsResult.unavailable),
    );
    _timer = Timer(Duration(milliseconds: ok ? 1400 : 2200), _next);
  }

  void _next() {
    if (!mounted || _done) return;
    if (_index + 1 >= _items.length) {
      _done = true;
      widget.onFinished(_GameResult([for (final i in _items) i.card], List.of(_missed)));
      return;
    }
    setState(() {
      _index++;
      _show();
    });
  }

  _TileState _state(String option) {
    if (_picked == null) return _TileState.idle;
    if (option == _item.word) return _TileState.done;
    return option == _picked ? _TileState.wrong : _TileState.idle;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final shown = _picked == null ? _item.masked : _item.full;
    final label = l10n.reviewProgress(_index, _items.length);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(Space.page, Space.xs, Space.page, 0),
          child: Row(
            children: [
              Expanded(
                child: GlowBar(value: _index / _items.length, hue: _hue, semanticsLabel: label),
              ),
              const SizedBox(width: Space.sm),
              ExcludeSemantics(
                child: Text(
                  label,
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
                AuroraCard(
                  hue: _hue,
                  child: Text(
                    shown,
                    key: const Key('sentenceText'),
                    textAlign: TextAlign.center,
                    textDirection: GameRules.isRtl(shown) ? TextDirection.rtl : TextDirection.ltr,
                    style: context.text.titleLarge?.copyWith(color: Colors.white),
                  ),
                ),
                const SizedBox(height: Space.lg),
                for (final (i, o) in _options.indexed)
                  Padding(
                    padding: const EdgeInsets.only(bottom: Space.xs),
                    child: _GameTile(
                      key: Key('sentenceOption_$i'),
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
