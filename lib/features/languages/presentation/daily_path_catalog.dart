import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../application/learn_providers.dart';
import '../domain/content_manifest.dart';
import '../domain/content_records.dart';
import '../domain/daily_path.dart';
import '../domain/record_access.dart';
import '../domain/sentence_verb_links.dart';
import 'story_cast.dart';

/// Sequencing stage, from what each section actually carries.
///
/// Words and verbs are ranked from the project's own corpus and the builder
/// ships that rank and stage (concepts carry `rank`/`daily_path_stage`, the
/// verb index carries `stage`/`concept_rank`). Production `tier` never sets
/// a verb's stage: B1's audit showed it put conceptualize in stage 0 and
/// fenced talk into stage 3, and the earlier version of this function did
/// exactly that anyway. A verb with no shipped stage returns null — it stays
/// present for reviews but is not handed out as new material on a guess.
///
/// Words from a pack built before sequencing shipped fall back to the
/// branch, with one correction: `world.common_02` is the unclassified
/// shelf, not common words, and matching the substring "common" used to put
/// all 3,718 of those concepts in a beginner's first stage.
int? stageOf(ContentSection section, Rec r, {String? branch, int? shippedStage}) {
  if (section == ContentSection.verbs) return shippedStage ?? r.i('stage');
  if (section == ContentSection.words && shippedStage != null) return shippedStage;
  const cefr = {'A1': 0, 'A2': 1, 'B1': 2, 'B2': 3, 'C1': 3};
  if (cefr[r.cefr] case final s?) return s;
  if (section == ContentSection.words) {
    final b = branch ?? '';
    if (b == 'world.common_02' || b.isEmpty) return 2;
    if (b.startsWith('basics')) return 0;
    if (b.startsWith('life') || b.startsWith('home') || b.startsWith('phrases')) return 1;
    return b.startsWith('study') ? 2 : 3;
  }
  final n = r.i('tier') ?? r.i('level') ?? 1;
  return (n - 1).clamp(0, 3);
}

/// The catalog entries of one section, in teaching order.
///
/// Ranked sections sort by rank inside the stage, because the planner keeps
/// catalog order within a goal window and a file sorted by id is not a
/// frequency order. Word cards that would show the identical value twice
/// for the same English label are held back to the best-ranked concept;
/// the same label with a different target value stays, because that
/// difference is the lesson. Verb topics stay empty: their branches are
/// authoring shelves that goal matching hits spuriously.
List<CatalogItem> catalogItems(
  ContentSection section,
  List<Rec> rows, {
  required bool Function(String id) isDone,
  Map<String, Concept> concepts = const {},
}) {
  final items = <CatalogItem>[];
  final seenWord = <String>{};
  final ordered = [...rows];
  int rankOf(Rec r) => section == ContentSection.words
      ? concepts[recordId(section.id, r)]?.rank ?? 1 << 30
      : r.i('concept_rank') ?? 1 << 30;
  ordered.sort((a, b) => rankOf(a).compareTo(rankOf(b)));
  for (final r in ordered) {
    final id = recordId(section.id, r);
    if (id.isEmpty || isDone(id)) continue;
    final concept = concepts[id];
    final stage = stageOf(
      section,
      r,
      branch: concept?.branch,
      shippedStage: section == ContentSection.words ? concept?.dailyPathStage : null,
    );
    if (stage == null) continue;
    if (section == ContentSection.words) {
      final label = (concept?.en ?? '').trim().toLowerCase();
      final value = (r.s('value') ?? '').trim().toLowerCase();
      if (label.isNotEmpty && value.isNotEmpty && !seenWord.add('$label|$value')) continue;
    }
    items.add(CatalogItem(
      section.id,
      id,
      stage,
      section == ContentSection.verbs
          ? ''
          : [?r.s('section_main'), ?r.s('topic'), ?r.s('section_sub'), ?concept?.branch]
              .join(' '),
      '',
      section == ContentSection.words
          ? concept?.rank ?? 0
          : r.i('concept_rank') ?? 0,
      // The verbs this sentence proves, validated span by span; a
      // sentence whose link does not hold carries none, exactly as
      // its chip would not show. Other sections prove no cell here.
      section == ContentSection.sentences
          ? [for (final link in sentenceVerbLinks(r)) link.verbId]
          : const [],
    ));
  }
  return items;
}

/// What is on the phone, in the shape a lesson needs it.
///
/// [present] is wider than [catalog] on purpose. The catalog leaves out
/// what the learner finished, and a review is usually exactly that, so
/// filtering the queue by the catalog would have emptied it again. Stories
/// and goal tracks contribute records and ids but no new material, because
/// B1's rotation is the thirteen core sections it simulated; their
/// questions still bring them back as reviews.
///
/// The records themselves travel now, not only their titles. That is the
/// whole difference between a row that opens a section and a lesson that
/// opens the record: the packs are already unpacked to build the catalog,
/// so keeping references to them costs no second unpacking, and the player
/// can present today's sequence without asking the disk again mid-lesson.
/// Verbs keep their index entry here and download one tier when a table
/// actually opens, exactly as the verbs screen does.
class DailyCatalog {
  const DailyCatalog({
    required this.catalog,
    required this.titles,
    required this.present,
    required this.stages,
    required this.records,
    required this.bySection,
    required this.meanings,
    required this.branches,
  });

  final Map<String, List<CatalogItem>> catalog;
  final Map<String, String> titles;
  final Set<String> present;
  final Map<String, int> stages;

  /// `section|id` to the record, for everything a lesson might name. A
  /// story episode and an authored track item are records here too, under
  /// the ids their questions schedule them by.
  final Map<String, Rec> records;

  /// Whole sections, which is where a check's wrong options come from.
  final Map<String, List<Rec>> bySection;

  /// `words|id` and `sentences|id` in the meaning language, where that
  /// pack is on the phone. Absent is absent: a word with no meaning for
  /// this pair gets no check rather than a meaning from a third language.
  final Map<String, String> meanings;

  final Map<String, String> branches;

  Rec? record(String section, String itemId) => records['$section|$itemId'];
}

final dailyCatalogProvider = FutureProvider.autoDispose
    .family<DailyCatalog, ({String code, String back})>((ref, a) async {
      final code = a.code;
      final catalog = <String, List<CatalogItem>>{};
      final titles = <String, String>{};
      final present = <String>{};
      final stages = <String, int>{};
      final records = <String, Rec>{};
      final bySection = <String, List<Rec>>{};
      final repo = ref.watch(learningRepositoryProvider);
      var concepts = const <String, Concept>{};
      try {
        concepts = await ref.watch(conceptsProvider.future);
      } on Object {
        // Concepts not downloaded: words sequence as general rather than
        // the whole plan failing.
      }

      void keep(String section, String id, Rec r, String? title) {
        if (id.isEmpty) return;
        present.add('$section|$id');
        records['$section|$id'] = r;
        if (title != null) titles['$section|$id'] = title;
      }

      for (final section in ContentSection.core) {
        final file = section == ContentSection.verbs ? 'verbs_index' : section.id;
        final rows = await ref.watch(presentRecordsProvider((code: code, file: file)).future);
        if (rows == null) continue;
        bySection[section.id] = rows;
        final done = await repo.watchProgress(code, section).first;
        catalog[section.id] = catalogItems(
          section,
          rows,
          isDone: (id) => done[id]?.state == 'done',
          concepts: concepts,
        );
        for (final r in rows) {
          final id = recordId(section.id, r);
          if (id.isEmpty) continue;
          final st = stageOf(
            section,
            r,
            branch: concepts[id]?.branch,
            shippedStage:
                section == ContentSection.words ? concepts[id]?.dailyPathStage : null,
          );
          if (st != null) stages['${section.id}|$id'] = st;
          keep(
            section.id,
            id,
            r,
            r.s('value') ??
                r.s('text') ??
                r.s('base_form') ??
                r.s('title') ??
                r.s('form') ??
                r.s('title_target') ??
                r.s('output') ??
                r.s('a') ??
                r.s('correct_form') ??
                r.s('idiom') ??
                r.s('adposition'),
          );
        }
      }

      // Additions that a graded answer can bring back. An exercise normally
      // schedules its source and a dictation its sentence, but a pack whose
      // `srs_ref` is missing schedules the item itself, and a review the
      // player cannot open is a review silently dropped.
      for (final section in const [
        ContentSection.letters,
        ContentSection.exercises,
        ContentSection.listening,
      ]) {
        final rows = await ref.watch(
          presentRecordsProvider((code: code, file: section.id)).future,
        );
        if (rows == null) continue;
        bySection[section.id] = rows;
        for (final r in rows) {
          keep(section.id, recordId(section.id, r), r, r.s('grapheme') ?? r.s('title'));
        }
      }

      final series = await ref.watch(
        presentRecordsProvider((code: code, file: 'stories')).future,
      );
      for (final s in series ?? const <Rec>[]) {
        for (final (i, e) in s.maps('episodes').indexed) {
          final id = '${s.s('series_id')}#${e.i('episode') ?? i + 1}';
          // With the cast: a lesson opens the episode directly and never
          // passes the series page, so dropping it here would leave this
          // path the one place the people stay unnamed.
          keep('stories', id, episodeWithCast(s, e), e.s('title') ?? s.s('title') ?? id);
        }
      }
      final tracks = await ref.watch(
        presentRecordsProvider((code: code, file: 'goal_tracks')).future,
      );
      for (final track in tracks ?? const <Rec>[]) {
        for (final m in track.maps('modules')) {
          for (final item in m.maps('items')) {
            final id = item.s('id');
            if (id == null) continue;
            keep('goal_tracks', id, item, item.s('title') ?? item.s('title_ar') ?? item.s('text') ?? id);
          }
        }
      }

      // The meaning language's copy of the two paired sections. It came
      // down in the same tap that downloaded them, so this reads the disk
      // and never the network: a lesson must not surprise anyone with a
      // download.
      final meanings = <String, String>{};
      if (a.back != code) {
        for (final (section, idKey, textKey) in const [
          ('words', 'id', 'value'),
          ('sentences', 'sentence_id', 'text'),
        ]) {
          final rows = await ref.watch(
            presentRecordsProvider((code: a.back, file: section)).future,
          );
          for (final r in rows ?? const <Rec>[]) {
            final id = r.s(idKey);
            final text = r.s(textKey);
            if (id != null && text != null) meanings['$section|$id'] = text;
          }
        }
      }

      return DailyCatalog(
        catalog: catalog,
        titles: titles,
        present: present,
        stages: stages,
        records: records,
        bySection: bySection,
        meanings: meanings,
        branches: {for (final e in concepts.entries) e.key: e.value.branch},
      );
    });
