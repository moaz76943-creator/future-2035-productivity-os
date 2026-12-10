part of 'reader_screen.dart';

extension _ReaderScreenActions on _ReaderScreenState {
  /// Keeps the spoken line near the middle of the page, unless the person is
  /// scrolling by hand (then it waits a few seconds).
  void _follow() {
    if (!ref.read(readingPrefsProvider).autoScroll) return;
    if (DateTime.now().difference(_userScrolledAt) < const Duration(seconds: 4)) return;
    var tries = 0;
    void attempt() {
      if (!mounted) return;
      final s = ref.read(readingPlayerProvider);
      if (!s.ready) return;
      var blockStart = 0;
      for (var i = 0; i < _blocks.length; i += 2) {
        if (_blocks[i + 1] > s.start) {
          blockStart = _blocks[i];
          break;
        }
      }
      if (revealUnit(_activeKey, _scroll, blockStart, s.start, s.end)) return;
      // Its line is not built yet: jump close by the share of text before it, then retry.
      if (tries++ < 3 && _scroll.hasClients && s.text.isNotEmpty) {
        _scroll.jumpTo((s.start / s.text.length * _scroll.position.maxScrollExtent).clamp(0, _scroll.position.maxScrollExtent));
        WidgetsBinding.instance.addPostFrameCallback((_) => attempt());
      }
    }

    WidgetsBinding.instance.addPostFrameCallback((_) => attempt());
  }

  Future<void> _wordMenu(int offset) async {
    final state = ref.read(readingPlayerProvider);
    final prepared = state.prepared;
    if (prepared == null) return;
    final player = ref.read(readingPlayerProvider.notifier);
    if (state.playing) await player.pause();
    if (!mounted) return;
    final around = prepared.around(offset);
    final mode = ref.read(readingPrefsProvider).mode;
    final wordLike = mode == ReadMode.word || mode == ReadMode.phrase;
    await showWordMenu(
      context,
      target: wordLike ? around.word : around.sentence,
      context_: around.sentence,
      language: state.language,
    );
  }

  void _marks() => unawaited(showMarksSheet(context));
  void _ambient() => unawaited(showAmbientSheet(context));
  void _styleSheet() => unawaited(showStyleSheet(context));
  void _practice() => unawaited(showPracticeSheet(context));
}
