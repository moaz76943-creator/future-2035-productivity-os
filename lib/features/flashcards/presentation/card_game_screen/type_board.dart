part of '../card_game_screen.dart';

/// Typing game: the word is shown (and spoken when the phone has a voice),
/// the meaning is typed. Spelling slips count as right (same check as the
/// typed review). Each card is asked in the direction whose answer can be
/// typed on an ordinary keyboard (never kanji or kana, see GameRules.typable).
class _TypeBoard extends StatefulWidget {
  const _TypeBoard({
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
  State<_TypeBoard> createState() => _TypeBoardState();
}

class _TypeBoardState extends State<_TypeBoard> {
  int _index = 0;
  AnswerMatch? _match;
  final _typed = TextEditingController();
  final List<CardRow> _missed = [];

  CardRow get _card => widget.cards[_index];
  bool get _reversed => GameRules.typeReversed(_card) ?? false;
  String get _question => GameRules.tileText(_reversed ? _card.back : _card.front);
  String get _answer => _reversed ? _card.front : _card.back;

  @override
  void initState() {
    super.initState();
    _speakQuestion();
  }

  @override
  void dispose() {
    _typed.dispose();
    unawaited(widget.speaker.tts.stop());
    super.dispose();
  }

  void _speakQuestion() =>
      unawaited(widget.speaker.say(_question, front: !_reversed, deck: _card.deckId));

  void _check() {
    if (_typed.text.trim().isEmpty || _match != null) return;
    final m = StudyRules.check(_typed.text, _answer);
    if (m == AnswerMatch.wrong) _missed.add(_card);
    setState(() => _match = m);
  }

  void _next() {
    if (_index + 1 >= widget.cards.length) {
      widget.onFinished(_GameResult(widget.cards, List.of(_missed)));
      return;
    }
    _typed.clear();
    setState(() {
      _index++;
      _match = null;
    });
    _speakQuestion();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final total = widget.cards.length;
    final q = _question;
    final canSpeak = widget.speaker.canSpeak(q, front: !_reversed, deck: _card.deckId);
    final wrong = _match == AnswerMatch.wrong;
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
                AuroraCard(
                  hue: _hue,
                  child: Column(
                    children: [
                      Text(
                        q,
                        key: const Key('typeQuestion'),
                        textAlign: TextAlign.center,
                        textDirection: GameRules.isRtl(q) ? TextDirection.rtl : TextDirection.ltr,
                        style: context.text.headlineMedium?.copyWith(color: Colors.white),
                      ),
                      if (canSpeak)
                        IconButton(
                          key: const Key('typeSpeak'),
                          tooltip: l10n.flashcardsReadAloud,
                          color: Colors.white,
                          icon: const Icon(Icons.volume_up_rounded),
                          onPressed: _speakQuestion,
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: Space.lg),
                TextField(
                  key: const Key('typeField'),
                  controller: _typed,
                  enabled: _match == null,
                  autofocus: true,
                  textInputAction: TextInputAction.done,
                  // The answer's own direction: Arabic is typed right to left in any app language.
                  textDirection: GameRules.isRtl(_answer) ? TextDirection.rtl : TextDirection.ltr,
                  onSubmitted: (_) => _check(),
                  decoration: InputDecoration(hintText: l10n.studyTypeAnswer),
                ),
                if (wrong) ...[
                  const SizedBox(height: Space.sm),
                  _directional(context, _answer, context.text.titleMedium),
                ],
                const SizedBox(height: Space.md),
                ValueListenableBuilder<TextEditingValue>(
                  valueListenable: _typed,
                  builder: (_, v, _) => FilledButton(
                    key: Key(_match == null ? 'typeCheck' : 'typeNext'),
                    style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
                    onPressed: _match != null
                        ? _next
                        : v.text.trim().isEmpty
                        ? null
                        : _check,
                    child: Text(_match == null ? l10n.studyCheck : l10n.actionContinue),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _directional(BuildContext context, String text, TextStyle? style) => Text(
    text,
    textAlign: TextAlign.start,
    textDirection: GameRules.isRtl(text) ? TextDirection.rtl : TextDirection.ltr,
    style: style,
  );
}
