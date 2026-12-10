import '../../../core/speech/tts_service.dart';
import '../data/reading_speaker.dart';
import '../domain/chunk_list.dart';
import '../domain/text_chunker.dart';

/// Everything the reading screen shows.
class ReaderState {
  const ReaderState({
    this.docId = '',
    this.title = '',
    this.language = 'en',
    this.prepared,
    this.chunks,
    this.index = 0,
    this.pass = 0,
    this.playing = false,
    this.resting = false,
    this.loading = true,
    this.word,
    this.loopA,
    this.loopB,
    this.bookmarks = const [],
    this.chapters = const [],
    this.problem,
  });

  final String docId;
  final String title;

  /// BCP-47 tag used for the voice and the font.
  final String language;
  final PreparedText? prepared;
  final ChunkList? chunks;

  /// Current unit and the repetition being spoken (0-based).
  final int index;
  final int pass;
  final bool playing;

  /// In the quiet gap between two repetitions (shadowing).
  final bool resting;
  final bool loading;

  /// Word being spoken now (offsets in the text), when the engine reports it.
  final SpokenRange? word;

  /// A-B loop as offsets; both set = looping.
  final int? loopA;
  final int? loopB;
  final List<int> bookmarks;
  final List<(String, int)> chapters;

  /// Why speech could not start (language data missing, no engine).
  final TtsResult? problem;

  String get text => prepared?.text ?? '';
  int get count => chunks?.length ?? 0;
  bool get ready => !loading && count > 0;
  bool get looping => loopA != null && loopB != null;

  int get start => ready ? chunks!.start(index) : 0;
  int get end => ready ? chunks!.end(index) : 0;

  static const _keep = Object();

  ReaderState copyWith({
    String? title,
    String? language,
    PreparedText? prepared,
    ChunkList? chunks,
    int? index,
    int? pass,
    bool? playing,
    bool? resting,
    bool? loading,
    Object? word = _keep,
    Object? loopA = _keep,
    Object? loopB = _keep,
    List<int>? bookmarks,
    Object? problem = _keep,
  }) => ReaderState(
    docId: docId,
    title: title ?? this.title,
    language: language ?? this.language,
    prepared: prepared ?? this.prepared,
    chunks: chunks ?? this.chunks,
    index: index ?? this.index,
    pass: pass ?? this.pass,
    playing: playing ?? this.playing,
    resting: resting ?? this.resting,
    loading: loading ?? this.loading,
    word: identical(word, _keep) ? this.word : word as SpokenRange?,
    loopA: identical(loopA, _keep) ? this.loopA : loopA as int?,
    loopB: identical(loopB, _keep) ? this.loopB : loopB as int?,
    bookmarks: bookmarks ?? this.bookmarks,
    chapters: chapters,
    problem: identical(problem, _keep) ? this.problem : problem as TtsResult?,
  );

  ReaderState withDoc(String id, List<(String, int)> chapters) => ReaderState(
    docId: id,
    title: title,
    language: language,
    prepared: prepared,
    chunks: chunks,
    index: index,
    pass: pass,
    playing: playing,
    resting: resting,
    loading: loading,
    word: word,
    loopA: loopA,
    loopB: loopB,
    bookmarks: bookmarks,
    chapters: chapters,
    problem: problem,
  );
}
