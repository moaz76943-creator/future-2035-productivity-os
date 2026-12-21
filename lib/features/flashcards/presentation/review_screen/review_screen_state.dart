part of '../review_screen.dart';

class _ReviewScreenState extends ConsumerState<ReviewScreen> {
  /// setState for the extension parts (keeps setState protected).
  void _update(VoidCallback fn) => setState(fn);

  List<CardRow>? _queue;
  List<String> _pool = const [];
  List<String> _poolFronts = const [];
  bool _failed = false;
  int _index = 0;
  bool _flipped = false;
  bool _busy = false;
  bool _questionShown = false;

  /// Optional fields revealed so far when the deck reveals them step by step.
  int _revealed = 0;
  AnswerMatch? _match;
  String? _picked;
  List<String>? _options;
  final _typed = TextEditingController();
  final _random = math.Random();
  final Map<ReviewRating, int> _counts = {for (final r in ReviewRating.values) r: 0};
  int _right = 0;
  final List<CardRow> _mistakes = [];
  final _againScheduler = const SessionAgainScheduler();

  /// Session-only comfort options from the app bar menu: softer contrast for
  /// long sessions, and reading every card aloud while travelling.
  bool _calm = false;
  bool _travel = false;

  /// Mode to return to when listening is switched off.
  StudyMode? _modeBeforeListening;

  /// The mode the session is in; the menu can switch to listening and back.
  late StudyMode _mode =
      widget.mode ??
      studyModeFromName(ref.read(settingsProvider).flashStudyMode) ??
      StudyMode.classic;

  /// Multiple choice needs at least two options; a deck too small for that
  /// falls back to the normal flip, so a card is never a one-button quiz.
  bool get _hasChoices => (_options?.length ?? 0) >= 2;
  bool get _practice => widget.scope != StudyScope.scheduled;
  int get _done => _practice ? _right + _mistakes.length : _counts.values.fold(0, (a, b) => a + b);

  CardRow? get _currentCard {
    final q = _queue;
    return q != null && _index < q.length ? q[_index] : null;
  }

  bool _reversed(CardRow c) => StudyRules.reversed(_mode, c.id);
  String _question(CardRow c) => _reversed(c) ? c.back : c.front;
  String _answer(CardRow c) => _reversed(c) ? c.front : c.back;

  // Read once while the element is alive; `ref` must not be used in dispose().
  late final TtsService _tts = ref.read(ttsServiceProvider);

  /// Time spent in this session, added to today's study time on leaving.
  final _session = Stopwatch()..start();
  late final FlashcardsRepository _repoForTime = ref.read(flashcardsRepositoryProvider);

  /// Minted at the start, recorded at the end, counted once however the
  /// session closes (daily_return.dart holds the idempotency rule).
  late final _return = ref.read(returnProvider.notifier);
  late final _eventId = ref.read(returnRepositoryProvider).mintEventId('review');
  late final _resumeStore = ReviewResumeStore(ref.read(databaseProvider));

  @override
  void initState() {
    super.initState();
    _tts;
    _repoForTime;
    _resumeStore;
    _return;
    _eventId;
    _load();
  }

  @override
  void dispose() {
    _typed.dispose();
    _tts.stop();
    _session.stop();
    unawaited(_repoForTime.addStudyTime(_session.elapsed).catchError((Object _) {}));
    // Practice is real work and earns the day; only a scheduled session
    // calls its cards reviews, because only it moved a schedule.
    if (_done > 0) {
      unawaited(
        _return
            .recordSession(
              _eventId,
              items: _done,
              minutes: ReturnRepository.minutesOf(_session.elapsed),
              reviews: _practice ? 0 : _done,
            )
            .catchError((Object _) {}),
      );
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final deck = ref.watch(deckProvider(widget.deckId)).value;
    final card = _currentCard;
    return HeroMode(
      enabled: false,
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          surfaceTintColor: Colors.transparent,
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(deck?.name ?? l10n.flashTitle, maxLines: 1, overflow: TextOverflow.ellipsis),
              Text(
                _practice
                    ? '${studyModeLabel(l10n, _mode)} · ${l10n.studyPractice}'
                    : studyModeLabel(l10n, _mode),
                style: context.text.labelMedium?.copyWith(color: context.lux.ink2),
              ),
            ],
          ),
          actions: [
            if (card != null) ...[
              IconButton(
                key: const Key('reviewSpeakButton'),
                tooltip: l10n.flashcardsReadAloud,
                icon: const Icon(Icons.volume_up_rounded),
                onPressed: () => _speak(card, question: !_flipped),
              ),
              PopupMenuButton<String>(
                key: const Key('reviewMenu'),
                tooltip: l10n.actionMore,
                onSelected: (v) {
                  switch (v) {
                    case 'edit':
                      _edit(card);
                    case 'calm':
                      _update(() => _calm = !_calm);
                      _saveResume();
                    case 'listen':
                      _toggleListening();
                    case 'travel':
                      _update(() => _travel = !_travel);
                      _saveResume();
                      if (_travel) unawaited(_speak(card, question: !_flipped));
                    case 'speech':
                      final deck = ref.read(deckProvider(widget.deckId)).value;
                      if (deck != null) unawaited(showSpeechSheet(context, deck));
                    default:
                      _suspend(card);
                  }
                },
                itemBuilder: (_) => [
                  PopupMenuItem(value: 'edit', child: Text(l10n.cardEdit)),
                  PopupMenuItem(
                    key: const Key('reviewSpeechSettings'),
                    value: 'speech',
                    child: Text(l10n.speechTitle),
                  ),
                  PopupMenuItem(value: 'suspend', child: Text(l10n.flashcardsSuspend)),
                  const PopupMenuDivider(),
                  CheckedPopupMenuItem(
                    key: const Key('reviewCalmOption'),
                    value: 'calm',
                    checked: _calm,
                    child: Text(l10n.reviewCalmVisuals),
                  ),
                  CheckedPopupMenuItem(
                    key: const Key('reviewListenOption'),
                    value: 'listen',
                    checked: _mode == StudyMode.listening,
                    child: Text(l10n.studyModeListening),
                  ),
                  CheckedPopupMenuItem(
                    key: const Key('reviewTravelOption'),
                    value: 'travel',
                    checked: _travel,
                    child: Text(l10n.reviewTravelMode),
                  ),
                ],
              ),
            ],
          ],
        ),
        body: AuroraBackground(
          hue: _hue,
          intensity: _calm ? 0.2 : 0.5,
          child: SafeArea(child: _body(context)),
        ),
      ),
    );
  }
}
