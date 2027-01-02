import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../../core/providers/core_providers.dart';
import '../data/content_srs_repository.dart';
import '../data/content_store.dart';
import '../data/learning_attempt_repository.dart';
import '../data/learning_repository.dart';
import '../data/leech_treatment_repository.dart';
import '../../../core/speech/tts_service.dart';
import '../domain/content_manifest.dart';
import '../domain/content_records.dart';
import '../domain/content_srs.dart';
import '../domain/daily_path.dart';
import '../domain/record_access.dart';

final contentStoreProvider = Provider<ContentStore>((ref) {
  final store = ContentStore();
  ref.onDispose(store.close);
  return store;
});

final learningRepositoryProvider = Provider<LearningRepository>(
  (ref) => LearningRepository(ref.watch(databaseProvider), ref.watch(clockProvider)),
);

/// The manifest. Offline it is the copy on the phone, so downloaded
/// sections keep their counts and sizes instead of vanishing.
final contentManifestProvider = FutureProvider<ContentManifest>(
  (ref) => ref.watch(contentStoreProvider).manifest(),
);

/// Bumped after a download or a removal, so every list that shows what is
/// on the phone reads the disk again. A counter rather than a cache of file
/// states, because the disk is the truth and it is cheap to ask.
class ContentDisk extends Notifier<int> {
  @override
  int build() => 0;
  void changed() => state++;
}

final contentDiskProvider = NotifierProvider<ContentDisk, int>(ContentDisk.new);

/// Files of one section that are on the phone.
final downloadedFilesProvider = FutureProvider.autoDispose
    .family<Set<String>, ({String code, ContentSection section})>((ref, a) async {
      ref.watch(contentDiskProvider);
      final m = await ref.watch(contentManifestProvider.future);
      final entry = m.of(a.code)[a.section];
      if (entry == null) return const {};
      return ref.watch(contentStoreProvider).downloaded(a.code, entry);
    });

/// Files present at any size; the gap between this and
/// [downloadedFilesProvider] is exactly "a newer version is available".
final presentFilesProvider = FutureProvider.autoDispose
    .family<Set<String>, ({String code, ContentSection section})>((ref, a) async {
      ref.watch(contentDiskProvider);
      final m = await ref.watch(contentManifestProvider.future);
      final entry = m.of(a.code)[a.section];
      if (entry == null) return const {};
      return ref.watch(contentStoreProvider).present(a.code, entry);
    });

/// Bytes actually on the phone for one section, measured on disk. The
/// manifest's section size is what a full download would weigh, and
/// printing it beside a lone verb index overstates the phone's use.
final presentBytesProvider = FutureProvider.autoDispose
    .family<int, ({String code, ContentSection section})>((ref, a) async {
      ref.watch(contentDiskProvider);
      final m = await ref.watch(contentManifestProvider.future);
      final entry = m.of(a.code)[a.section];
      if (entry == null) return 0;
      final store = ref.watch(contentStoreProvider);
      return store.presentBytes(a.code, await store.present(a.code, entry));
    });

/// Bytes the levels file adds to the next section download of a
/// language, so the size on a download button is the size of the tap.
/// Zero once the levels are current on the phone; see
/// ContentStore.pendingLevelsBytes for why the number is the manifest's.
final pendingLevelsBytesProvider = FutureProvider.autoDispose.family<int, String>((
  ref,
  code,
) async {
  ref.watch(contentDiskProvider);
  final m = await ref.watch(contentManifestProvider.future);
  return ref.watch(contentStoreProvider).pendingLevelsBytes(code, m);
});

/// Content files one code holds on disk, manifest or no manifest.
final localContentFilesProvider = FutureProvider.autoDispose.family<Set<String>, String>((
  ref,
  code,
) {
  ref.watch(contentDiskProvider);
  return ref.watch(contentStoreProvider).filesOnDisk(code);
});

/// The shared concepts by id, downloaded once and kept for the session.
///
/// A copy already on the phone is read as it stands. The manifest used
/// to come first even then, so a phone with words, meanings and concepts
/// all downloaded still could not open a word list on a day the manifest
/// would not load — the download check had quietly become a network
/// requirement for reading.
final conceptsProvider = FutureProvider<Map<String, Concept>>((ref) async {
  final store = ref.watch(contentStoreProvider);
  if (!await store.hasFile('shared', 'concepts')) {
    final m = await ref.watch(contentManifestProvider.future);
    await store.downloadConcepts(m);
  }
  final rows = await store.read('shared', 'concepts');
  return {for (final c in rows.map(Concept.parse).nonNulls) c.id: c};
});

/// Records of one downloaded file. The screen that asks has already made
/// sure the file is there; this only unpacks it, off the UI thread.
final sectionRecordsProvider = FutureProvider.autoDispose
    .family<List<Map<String, dynamic>>, ({String code, String file})>((ref, a) {
      ref.watch(contentDiskProvider);
      return ref.watch(contentStoreProvider).read(a.code, a.file);
    });

/// Words of a language with their meanings in another, paired by concept.
///
/// A concept one side does not have is left out of the pair rather than
/// filled from a third language. That is the rule packMeaning already
/// follows for the old packs, and it matters more here, where every
/// language can be the meaning of every other.
final wordsProvider = FutureProvider.autoDispose
    .family<List<WordItem>, ({String learn, String back})>((ref, a) async {
      final concepts = await ref.watch(conceptsProvider.future);
      final mine = await ref.watch(sectionRecordsProvider((code: a.learn, file: 'words')).future);
      final theirs = a.back == a.learn
          ? const <Map<String, dynamic>>[]
          : await ref.watch(sectionRecordsProvider((code: a.back, file: 'words')).future);
      final meaning = {
        for (final r in theirs)
          if (r['id'] is String && r['value'] is String) r['id'] as String: r['value'] as String,
      };
      return [
        for (final r in mine)
          if (r['id'] is String && r['value'] is String && meaning.containsKey(r['id']))
            WordItem(
              id: r['id'] as String,
              value: r['value'] as String,
              meaning: meaning[r['id']],
              concept: concepts[r['id']],
            ),
      ];
    });

/// Sentences paired by id, which matches 1:1 across all 81 languages.
final sentencesProvider = FutureProvider.autoDispose
    .family<List<SentenceItem>, ({String learn, String back})>((ref, a) async {
      final mine = await ref.watch(
        sectionRecordsProvider((code: a.learn, file: 'sentences')).future,
      );
      final theirs = a.back == a.learn
          ? const <Map<String, dynamic>>[]
          : await ref.watch(sectionRecordsProvider((code: a.back, file: 'sentences')).future);
      final meaning = {
        for (final r in theirs)
          if (r['sentence_id'] is String && r['text'] is String)
            r['sentence_id'] as String: r['text'] as String,
      };
      return [
        for (final r in mine)
          if (SentenceItem.parse(r) case final s?) s.withMeaning(meaning[s.id]),
      ];
    });

final inStudyProvider = StreamProvider.autoDispose
    .family<Set<String>, ({String code, ContentSection section})>(
      (ref, a) => ref.watch(learningRepositoryProvider).watchInStudy(a.code, a.section),
    );

final sectionProgressProvider = StreamProvider.autoDispose
    .family<Map<String, LearningProgressRow>, ({String code, ContentSection section})>(
      (ref, a) => ref.watch(learningRepositoryProvider).watchProgress(a.code, a.section),
    );

final doneCountsProvider = StreamProvider.autoDispose.family<Map<String, int>, String>(
  (ref, code) => ref.watch(learningRepositoryProvider).watchDoneCounts(code),
);

/// Languages the phone's engine can speak, asked once. Listening hides
/// itself when the answer does not cover the language (ceb, mn, tg and
/// pa-Arab-PK have no documented voice at all, and a phone may lack others);
/// it never borrows another language's voice to fill the gap.
final speechLanguagesProvider = FutureProvider<List<String>>(
  (ref) => ref.watch(ttsServiceProvider).languages(),
);

final voiceAvailableProvider = FutureProvider.family<bool, String>((ref, tag) async {
  final available = await ref.watch(speechLanguagesProvider.future);
  return voiceFor(tag, available);
});

/// Bytes on the phone per language, for the storage screen.
final storageProvider = FutureProvider.autoDispose<Map<String, int>>((ref) {
  ref.watch(contentDiskProvider);
  return ref.watch(contentStoreProvider).storageByLanguage();
});

/// Records of a section that is already on the phone, or null when it is
/// not. The daily path and dialect comparison compose whatever is
/// downloaded, so absence is an answer for them rather than an error.
final presentRecordsProvider = FutureProvider.autoDispose
    .family<List<Rec>?, ({String code, String file})>((ref, a) async {
      ref.watch(contentDiskProvider);
      try {
        return await ref.watch(contentStoreProvider).read(a.code, a.file);
      } on ContentException {
        return null;
      }
    });

final contentSrsRepositoryProvider = Provider<ContentSrsRepository>(
  (ref) => ContentSrsRepository(ref.watch(databaseProvider), ref.watch(clockProvider)),
);

/// Progress and schedule for one answer, in one transaction under one
/// attempt identity. All three repositories share the connection
/// above, which is what makes the single transaction possible at all.
final learningAttemptRepositoryProvider = Provider<LearningAttemptRepository>(
  (ref) => LearningAttemptRepository(
    ref.watch(databaseProvider),
    ref.watch(learningRepositoryProvider),
    ref.watch(contentSrsRepositoryProvider),
  ),
);

/// Treatment for items that keep not sticking. It schedules nothing itself:
/// the record's own body recorded the graded answer, and this writes the
/// acknowledgement and the log row beside it.
final leechTreatmentRepositoryProvider = Provider<LeechTreatmentRepository>(
  (ref) => LeechTreatmentRepository(
    ref.watch(databaseProvider),
    ref.watch(clockProvider),
    ref.watch(contentSrsRepositoryProvider),
  ),
);

/// Everything scheduled in one language, live, so answering an exercise
/// changes today's path without a restart.
final contentStatesProvider = StreamProvider.autoDispose.family<List<ContentState>, String>(
  (ref, code) => ref.watch(contentSrsRepositoryProvider).watchStates(code),
);

/// Accuracy, days away and today's new dose. Re-read whenever the states
/// change, because a graded answer moves all three at once.
final contentPacingProvider = FutureProvider.autoDispose
    .family<({double? accuracy7d, int daysAway, int introducedToday}), String>((ref, code) {
      ref.watch(contentStatesProvider(code));
      return ref.watch(contentSrsRepositoryProvider).pacing(code);
    });

/// The level, goal and minutes the learner chose for this language.
final pathProfileProvider = FutureProvider.autoDispose.family<PathProfile, String>(
  (ref, code) => ref.watch(contentSrsRepositoryProvider).profile(code),
);

/// The level suggestion already dismissed for this language, if any.
final dismissedSuggestionProvider = FutureProvider.autoDispose.family<String?, String>(
  (ref, code) => ref.watch(contentSrsRepositoryProvider).dismissedSuggestion(code),
);

/// One dialect family's records, or null while it is not on the phone.
///
/// Null rather than a download, because the screen has to show what the
/// family costs before spending it. Concepts come down on their own — every
/// language needs them — but a 394 KB Chinese comparison is a choice.
final dialectFamilyProvider = FutureProvider.autoDispose.family<List<Rec>?, String>((
  ref,
  fileName,
) async {
  ref.watch(contentDiskProvider);
  try {
    return await ref.watch(contentStoreProvider).read('shared', fileName);
  } on ContentException {
    return null;
  }
});
