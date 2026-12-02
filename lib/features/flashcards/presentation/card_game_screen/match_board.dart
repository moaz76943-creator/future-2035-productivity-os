part of '../card_game_screen.dart';

/// Matching game: words on one side, meanings on the other, in rounds of
/// five. Tap one of each to join them; a wrong join flashes and is counted
/// as a mistake for both cards.
class _MatchBoard extends StatefulWidget {
  const _MatchBoard({
    super.key,
    required this.rounds,
    required this.speaker,
    required this.random,
    required this.onFinished,
  });
  final List<List<CardRow>> rounds;
  final _GameSpeaker speaker;
  final math.Random random;
  final void Function(_GameResult) onFinished;

  @override
  State<_MatchBoard> createState() => _MatchBoardState();
}

class _MatchBoardState extends State<_MatchBoard> {
  int _round = 0;
  int _joined = 0;
  late List<CardRow> _words;
  late List<CardRow> _meanings;
  final Set<String> _done = {};
  final List<CardRow> _missed = [];
  String? _selWord;
  String? _selMeaning;
  bool _wrong = false;
  Timer? _timer;

  int get _total => widget.rounds.fold(0, (a, r) => a + r.length);
  List<CardRow> get _cards => widget.rounds[_round];

  @override
  void initState() {
    super.initState();
    _startRound();
  }

  @override
  void dispose() {
    _timer?.cancel();
    unawaited(widget.speaker.tts.stop());
    super.dispose();
  }

  void _startRound() {
    _words = [..._cards]..shuffle(widget.random);
    _meanings = [..._cards]..shuffle(widget.random);
    _done.clear();
    _selWord = null;
    _selMeaning = null;
    _wrong = false;
  }

  bool get _locked => _timer?.isActive ?? false;

  void _tapWord(CardRow c) {
    if (_locked) return;
    setState(() => _selWord = _selWord == c.id ? null : c.id);
    if (_selWord != null) unawaited(widget.speaker.say(c.front, front: true, deck: c.deckId));
    _resolve();
  }

  void _tapMeaning(CardRow c) {
    if (_locked) return;
    setState(() => _selMeaning = _selMeaning == c.id ? null : c.id);
    _resolve();
  }

  void _resolve() {
    final w = _selWord;
    final m = _selMeaning;
    if (w == null || m == null) return;
    if (w == m) {
      setState(() {
        _done.add(w);
        _joined++;
        _selWord = null;
        _selMeaning = null;
      });
      if (_done.length == _cards.length) _timer = Timer(const Duration(milliseconds: 450), _next);
      return;
    }
    for (final id in [w, m]) {
      if (!_missed.any((c) => c.id == id)) _missed.add(_cards.firstWhere((c) => c.id == id));
    }
    setState(() => _wrong = true);
    _timer = Timer(const Duration(milliseconds: 600), () {
      if (!mounted) return;
      setState(() {
        _wrong = false;
        _selWord = null;
        _selMeaning = null;
      });
    });
  }

  void _next() {
    if (!mounted) return;
    if (_round + 1 >= widget.rounds.length) {
      widget.onFinished(_GameResult([for (final r in widget.rounds) ...r], List.of(_missed)));
      return;
    }
    setState(() {
      _round++;
      _startRound();
    });
  }

  _TileState _state(String id, String? selected) {
    if (_done.contains(id)) return _TileState.done;
    if (selected != id) return _TileState.idle;
    return _wrong ? _TileState.wrong : _TileState.selected;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    Widget column(
      List<CardRow> items,
      String Function(CardRow) text,
      String? selected,
      void Function(CardRow) onTap,
    ) => Expanded(
      child: Column(
        children: [
          for (final c in items)
            Padding(
              padding: const EdgeInsets.only(bottom: Space.xs),
              child: _GameTile(
                key: Key('match_${c.id}_${identical(items, _words) ? 'w' : 'm'}'),
                text: text(c),
                state: _state(c.id, selected),
                onTap: _done.contains(c.id) ? null : () => onTap(c),
              ),
            ),
        ],
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(Space.page, Space.xs, Space.page, 0),
          child: Row(
            children: [
              Expanded(
                child: GlowBar(
                  value: _joined / _total,
                  hue: _hue,
                  semanticsLabel: l10n.reviewProgress(_joined, _total),
                ),
              ),
              const SizedBox(width: Space.sm),
              ExcludeSemantics(
                child: Text(
                  l10n.reviewProgress(_joined, _total),
                  style: context.text.labelMedium?.copyWith(color: context.lux.ink2),
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(Space.page, Space.sm, Space.page, 0),
          child: Text(
            l10n.gameMatchHint,
            style: context.text.bodyMedium?.copyWith(color: context.lux.ink2),
          ),
        ),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(Space.page),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                column(_words, (c) => GameRules.tileText(c.front), _selWord, _tapWord),
                const SizedBox(width: Space.sm),
                column(_meanings, (c) => GameRules.tileText(c.back), _selMeaning, _tapMeaning),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
