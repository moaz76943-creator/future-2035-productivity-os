part of '../review_screen.dart';

extension _ReviewResumeActions on _ReviewScreenState {
  String get _today => ref.read(clockProvider).now().toIso8601String().substring(0, 10);

  /// Saved comfort options and, for a practice round in a stable order,
  /// the position to continue from. Returns the index to start at.
  Future<int> _restoreResume(int queueLength) async {
    final saved = await _resumeStore.load(widget.deckId);
    if (!mounted) return 0;
    _update(() {
      _calm = saved.calm;
      _travel = saved.travel;
    });
    final stable = studyOrderFromName(ref.read(settingsProvider).flashOrder) != StudyOrder.random;
    if (!_practice || widget.cards != null || !stable) return 0;
    return saved.resumeAt(scope: widget.scope.name, today: _today, length: queueLength);
  }

  /// Switches between hearing the card first and the normal reading mode,
  /// keeping the card, the queue and the progress as they are.
  void _toggleListening() {
    _update(() {
      if (_mode == StudyMode.listening) {
        _mode = _modeBeforeListening ?? StudyMode.classic;
      } else {
        _modeBeforeListening = _mode;
        _mode = StudyMode.listening;
      }
      _flipped = false;
    });
    _onCardShown();
  }

  /// Fire-and-forget write after every card and every option change.
  void _saveResume() {
    if (widget.cards != null) return;
    final q = _queue;
    final finished = q == null || _index >= q.length;
    unawaited(
      _resumeStore
          .save(
            widget.deckId,
            ReviewResume(
              scope: widget.scope.name,
              index: finished || !_practice ? 0 : _index,
              day: _today,
              calm: _calm,
              travel: _travel,
            ),
          )
          .catchError((Object _) {}),
    );
  }
}
