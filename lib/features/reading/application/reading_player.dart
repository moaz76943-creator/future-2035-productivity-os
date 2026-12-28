import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/platform/focus_tools.dart';
import '../../../core/speech/tts_service.dart';
import '../data/reading_repository.dart';
import '../data/reading_speaker.dart';
import '../domain/language_detect.dart';
import '../domain/reading_prefs.dart';
import '../domain/text_chunker.dart';
import '../domain/text_script.dart';
import 'reader_state.dart';
import 'reading_providers.dart';

final readingPlayerProvider = NotifierProvider.autoDispose<ReadingPlayer, ReaderState>(
  ReadingPlayer.new,
);

/// Plays a text unit by unit: speaks, repeats, rests (shadowing pause), moves
/// on. All timing lives here; the screen only shows [ReaderState].
class ReadingPlayer extends Notifier<ReaderState> {
  int _gen = 0; // bumped by every stop / seek so old loops end
  Timer? _saveTimer;
  Timer? _restTimer;
  int _opening = 0;
  Completer<void>? _rest;
  StreamSubscription<Object?>? _rangeSub;
  int _spokenBase = 0;
  int _furthest = 0;

  /// Document and position last known, for the final save when the screen closes
  /// (a provider's state cannot be read while it is being disposed).
  (String, int)? _snapshot;

  ReadingRepository get _repo => ref.read(readingRepositoryProvider);
  ReadingPrefs get _prefs => ref.read(readingPrefsProvider);

  @override
  ReaderState build() {
    final ambient = ref.read(readingAmbientProvider);
    final speaker = ref.read(readingSpeakerProvider);
    final awake = ref.read(focusToolsProvider);
    unawaited(ambient.setReadingMode(true));
    _rangeSub = speaker.ranges.listen((r) {
      if (!ref.mounted || !state.playing || state.resting) return;
      final s = _spokenBase + r.start;
      state = state.copyWith(word: (start: s, end: _spokenBase + r.end));
    });
    // A speed or voice change is heard straight away.
    ref.listen(readingPrefsProvider.select((p) => (p.rate, p.voice, p.readingVolume, p.ramp)), (
      a,
      b,
    ) {
      if (a != b && state.playing && !state.resting) unawaited(_restartUnit());
    });
    ref.listen(readingPrefsProvider.select((p) => p.natureVolume), (_, v) {
      unawaited(ambient.setLevel(v));
    });
    final repo = _repo;
    ref.onDispose(() {
      _gen++;
      _rangeSub?.cancel();
      _saveTimer?.cancel();
      _wake();
      unawaited(speaker.stop());
      unawaited(awake.keepAwake(false));
      unawaited(ambient.setLevel(1));
      unawaited(ambient.setReadingMode(false));
      final snap = _snapshot;
      if (snap != null) unawaited(repo.savePosition(snap.$1, snap.$2, _furthest));
    });
    return const ReaderState();
  }

  // ------------------------------------------------------------------ open

  Future<void> open(String id) async {
    final request = ++_opening;
    if (state.ready) await pause();
    if (!ref.mounted || request != _opening) return;
    final row = await _repo.get(id);
    if (!ref.mounted || request != _opening) return;
    if (row == null) {
      _snapshot = null;
      _saveTimer?.cancel();
      state = const ReaderState(loading: false);
      return;
    }
    var lang = row.language;
    if (lang.isEmpty) {
      lang = detectReadingLanguage(row.body);
      unawaited(_repo.setLanguage(id, lang));
    }
    final prepared = await _prepare(row.body, lang);
    if (!ref.mounted || request != _opening) return;
    if (state.playing) await pause();
    if (!ref.mounted || request != _opening) return;
    _gen++;
    _saveTimer?.cancel();
    final prefs = _prefs;
    final chunks = prepared.chunks(prefs.mode, wordsPerChunk: prefs.wordsPerChunk);
    final loop = ReadingRepository.decodeLoop(row.loop);
    _furthest = row.furthest;
    state = ReaderState(
      docId: id,
      title: row.title,
      language: lang,
      prepared: prepared,
      chunks: chunks,
      index: chunks.isEmpty ? 0 : chunks.indexAt(row.position),
      loading: false,
      loopA: loop?.$1,
      loopB: loop?.$2,
      bookmarks: ReadingRepository.decodeBookmarks(row.bookmarks),
    ).withDoc(id, ReadingRepository.decodeChapters(row.chapters));
    _snapshot = (id, state.start);
    unawaited(ref.read(readingAmbientProvider).setLevel(prefs.natureVolume));
  }

  Future<PreparedText> _prepare(String text, String lang) async {
    final unspaced = TextScripts.unspaced.contains(languageCodeOf(lang));
    if (!unspaced) return PreparedText(text);
    final breaks = await ref.read(readingSpeakerProvider).segment(text, lang);
    return PreparedText(text, nativeBreaks: breaks);
  }

  static String languageCodeOf(String tag) => tag.split(RegExp('[-_]')).first.toLowerCase();

  bool get unspaced => TextScripts.unspaced.contains(languageCodeOf(state.language));

  /// Changes the document language (voice, font, direction) and re-cuts the text.
  Future<void> setLanguage(String tag) async {
    if (!state.ready) return;
    final wasPlaying = state.playing;
    final pauseDone = pause();
    final run = _gen;
    await pauseDone;
    if (!_current(run)) return;
    final offset = state.start;
    final prepared = await _prepare(state.text, tag);
    if (!_current(run)) return;
    final chunks = prepared.chunks(_prefs.mode, wordsPerChunk: _prefs.wordsPerChunk);
    state = state.copyWith(
      language: tag,
      prepared: prepared,
      chunks: chunks,
      index: chunks.isEmpty ? 0 : chunks.indexAt(offset),
    );
    await _repo.setLanguage(state.docId, tag);
    if (_current(run) && wasPlaying) await play();
  }

  // -------------------------------------------------------------- transport

  Future<void> toggle() => state.playing ? pause() : play();

  Future<void> play() async {
    if (!state.ready || state.playing) return;
    final run = ++_gen;
    state = state.copyWith(playing: true, problem: null);
    unawaited(ref.read(focusToolsProvider).keepAwake(true));
    unawaited(_loop(run));
  }

  Future<void> pause() async {
    final run = ++_gen;
    _wake();
    unawaited(ref.read(focusToolsProvider).keepAwake(false));
    unawaited(ref.read(readingAmbientProvider).setLevel(_prefs.natureVolume));
    if (ref.mounted) state = state.copyWith(playing: false, resting: false, word: null);
    await ref.read(readingSpeakerProvider).stop();
    if (_current(run)) await _savePosition();
  }

  /// Moves to unit [i]; keeps playing when it was playing.
  Future<void> seek(int i) => _seek(i, start: state.playing);

  Future<void> _seek(int i, {required bool start}) async {
    if (!state.ready) return;
    final target = i.clamp(0, state.count - 1);
    final run = ++_gen;
    _wake();
    await ref.read(readingSpeakerProvider).stop();
    if (!_current(run)) return;
    state = state.copyWith(index: target, pass: 0, resting: false, word: null, playing: false);
    _scheduleSave();
    if (start) await play();
  }

  /// Tap on the text: jump to the unit at [offset] and start speaking it.
  Future<void> seekOffset(int offset, {bool play = true}) async {
    if (!state.ready) return;
    await _seek(state.chunks!.indexAt(offset), start: play || state.playing);
  }

  Future<void> next() => seek(state.index + 1);
  Future<void> previous() => seek(state.index - 1);
  Future<void> replay() => _seek(state.index, start: true);

  Future<void> _restartUnit() async {
    final i = state.index;
    await seek(i);
  }

  // ------------------------------------------------------------------ modes

  /// Switches the reading unit without losing the place.
  Future<void> setMode(ReadMode mode, {int? wordsPerChunk}) async {
    final prepared = state.prepared;
    if (prepared == null) return;
    final n = wordsPerChunk ?? _prefs.wordsPerChunk;
    ref.read(readingPrefsProvider.notifier).set(_prefs.copyWith(mode: mode, wordsPerChunk: n));
    final offset = state.start;
    final wasPlaying = state.playing;
    final run = ++_gen;
    _wake();
    await ref.read(readingSpeakerProvider).stop();
    if (!_current(run)) return;
    final chunks = prepared.chunks(mode, wordsPerChunk: n);
    state = state.copyWith(
      chunks: chunks,
      index: chunks.isEmpty ? 0 : chunks.indexAt(offset),
      pass: 0,
      resting: false,
      word: null,
      playing: false,
    );
    if (wasPlaying) await play();
  }

  // ------------------------------------------------------------ A-B and marks

  Future<void> markLoopStart() async {
    state = state.copyWith(
      loopA: state.start,
      loopB: state.loopB != null && state.loopB! > state.start ? state.loopB : null,
    );
    await _saveLoop();
  }

  Future<void> markLoopEnd() async {
    final a = state.loopA ?? state.start;
    state = state.copyWith(loopA: a, loopB: state.end > a ? state.end : null);
    await _saveLoop();
  }

  Future<void> clearLoop() async {
    state = state.copyWith(loopA: null, loopB: null);
    await _saveLoop();
  }

  Future<void> _saveLoop() =>
      _repo.setLoop(state.docId, state.looping ? (state.loopA!, state.loopB!) : null);

  Future<void> toggleBookmark() =>
      setBookmark(state.start, !state.bookmarks.contains(state.start));

  /// Adds or removes the bookmark at [offset] without moving the reading
  /// position, so deleting a mark from the sheet (and undoing it) never
  /// disturbs where the reader currently is.
  Future<void> setBookmark(int offset, bool present) async {
    final marks = [...state.bookmarks];
    if (present) {
      if (!marks.contains(offset)) marks.add(offset);
    } else {
      marks.remove(offset);
    }
    marks.sort();
    state = state.copyWith(bookmarks: marks);
    await _repo.setBookmarks(state.docId, marks);
  }

  // ------------------------------------------------------------- the loop

  bool _current(int run) => ref.mounted && run == _gen;
  bool _active(int run) => _current(run) && state.playing;

  Future<void> _loop(int run) async {
    final speaker = ref.read(readingSpeakerProvider);
    final ambient = ref.read(readingAmbientProvider);
    while (_active(run)) {
      final prefs = _prefs;
      final i = state.index;
      final chunks = state.chunks!;
      final raw = state.text.substring(chunks.start(i), chunks.end(i));
      final lead = raw.length - raw.trimLeft().length;
      final text = raw.trim();
      for (var pass = 0; pass < prefs.repeat; pass++) {
        if (!_active(run)) return;
        state = state.copyWith(pass: pass, resting: false, word: null);
        unawaited(ambient.setLevel(prefs.duck ? prefs.natureVolume * 0.45 : prefs.natureVolume));
        final clock = Stopwatch()..start();
        final result = await _speak(speaker, text, chunks.start(i) + lead, prefs, pass, run);
        if (!_active(run)) return;
        if (result == TtsResult.stopped) {
          // Cut short by speech elsewhere, not a missing voice: pause
          // where the learner is, without the voice-missing banner.
          await pause();
          return;
        }
        if (result != TtsResult.ok) {
          state = state.copyWith(problem: result);
          await pause();
          return;
        }
        unawaited(ambient.setLevel(prefs.natureVolume));
        final gap = prefs.pauseMs < 0 ? clock.elapsedMilliseconds.clamp(600, 8000) : prefs.pauseMs;
        if (gap > 0) {
          state = state.copyWith(resting: true, word: null);
          await _wait(gap);
          if (!_active(run)) return;
        }
      }
      var next = i + 1;
      final a = state.loopA;
      final b = state.loopB;
      if (a != null && b != null && chunks.end(i) >= b) next = chunks.indexAt(a);
      if (next >= chunks.length) {
        _furthest = state.text.length;
        state = state.copyWith(playing: false, resting: false, word: null, pass: 0);
        unawaited(ref.read(focusToolsProvider).keepAwake(false));
        await _savePosition(finished: true);
        return;
      }
      state = state.copyWith(index: next, pass: 0, resting: false, word: null);
      _scheduleSave();
    }
  }

  /// Speaks [text] in pieces the engine accepts; [base] is where it starts in the document.
  Future<TtsResult> _speak(
    ReadingSpeaker speaker,
    String text,
    int base,
    ReadingPrefs prefs,
    int pass,
    int run,
  ) async {
    var from = 0;
    while (from < text.length) {
      var to = (from + 3000).clamp(0, text.length);
      if (to < text.length) {
        final space = text.lastIndexOf(RegExp(r'\s'), to);
        if (space > from) to = space;
        // Do not split a UTF-16 surrogate pair in long unspaced passages.
        if ((text.codeUnitAt(to) & 0xfc00) == 0xdc00) to--;
      }
      _spokenBase = base + from;
      final r = await speaker.say(
        text.substring(from, to),
        tag: state.language,
        rate: prefs.rateFor(pass),
        volume: prefs.readingVolume,
        voice: prefs.voice.isEmpty ? null : prefs.voice,
      );
      if (r != TtsResult.ok || !_active(run)) return r;
      from = to;
    }
    return TtsResult.ok;
  }

  void _wake() {
    _restTimer?.cancel();
    _restTimer = null;
    final c = _rest;
    _rest = null;
    if (c != null && !c.isCompleted) c.complete();
  }

  Future<void> _wait(int ms) {
    final c = _rest = Completer<void>();
    _restTimer = Timer(Duration(milliseconds: ms), _wake);
    return c.future;
  }

  // ------------------------------------------------------------- persistence

  void _scheduleSave() {
    _snapshot = (state.docId, state.start);
    _saveTimer?.cancel();
    _saveTimer = Timer(const Duration(seconds: 2), () => unawaited(_savePosition()));
  }

  Future<void> _savePosition({bool finished = false}) async {
    _saveTimer?.cancel();
    if (!ref.mounted || state.docId.isEmpty || !state.ready) return;
    final at = finished ? 0 : state.start;
    _snapshot = (state.docId, at);
    if (state.end > _furthest) _furthest = state.end;
    await _repo.savePosition(state.docId, at, _furthest);
  }
}
