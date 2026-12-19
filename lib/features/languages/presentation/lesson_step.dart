import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/localization/app_format.dart';
import '../../../core/design_system/app_theme.dart';
import '../../../core/design_system/tokens.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../../shared/widgets/async_value_view.dart';
import '../domain/code_labels.dart';
import '../domain/content_manifest.dart';
import '../domain/content_records.dart';
import '../domain/exercise_grading.dart';
import '../domain/content_srs.dart';
import '../domain/lesson_check.dart';
import '../domain/record_access.dart';
import 'daily_path_catalog.dart';
import 'dialogue_listening.dart';
import 'exercise_card.dart';
import 'explanation_screens.dart';
import 'learn_widgets.dart';
import 'leech_extras.dart';
import 'letters_screen.dart';
import 'lesson_check_card.dart';
import 'listening_letters.dart';
import 'more_sections.dart';
import 'reading_screens.dart';
import 'record_exercise.dart';
import 'section_common.dart';
import 'track_items.dart';
import 'verbs_screen.dart';
import 'word_links_extras.dart';

/// One record of today's lesson, presented and then checked.
///
/// The order is the pedagogy, and it differs by what the item is. New
/// material is shown whole first and checked straight after, because
/// asking about a word nobody has met measures guessing. A review asks
/// first and only then shows the record, because showing the answer and
/// asking about it a moment later would schedule the learner's short-term
/// memory and call it retention. Texts, episodes, exercises and dictation
/// keep their own shape in both cases: a text's questions come after the
/// text, which is what reading it again means.
///
/// Every body here is the section's own, shared with its page. A second
/// rendering written for the player would drift from the first within a
/// content version or two, and the learner would meet the same record
/// looking like two different things.
class LessonStep extends ConsumerWidget {
  const LessonStep({
    super.key,
    required this.args,
    required this.catalog,
    required this.item,
    required this.record,
    required this.review,
    required this.answered,
    required this.choice,
    required this.onFinished,
    this.treatment = false,
  });

  final SectionArgs args;
  final DailyCatalog catalog;
  final ContentRef item;
  final Rec record;
  final bool review;
  final bool answered;

  /// Built by the player, which caches each section's pool for the lesson.
  final LessonChoice? choice;

  /// `(correct, total)`, with a total of zero for an item that could only
  /// be marked done. The recording itself has already happened by then,
  /// here or inside the body that owns the questions, so the player counts
  /// and never schedules anything a second time.
  final void Function(int correct, int total) onFinished;

  /// Whether this step belongs to a treatment session rather than the day.
  ///
  /// Only the leech screen sets it, and that screen has no door while its
  /// constant ships off. It changes order and context, never the check:
  /// a text shows its words and grammar first, a dialogue its key phrases,
  /// and a grammar card ends with its neighbours. A story is left alone
  /// even here; its episode ending has an order designed for a plot.
  final bool treatment;

  ContentSection get section => ContentSection.byId(item.section) ?? ContentSection.words;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final check = _check(context, ref);
    final body = KeyedSubtree(key: const ValueKey('lessonBody'), child: _body(context, ref));
    if (check == null) return body;
    final card = KeyedSubtree(key: const ValueKey('lessonCheck'), child: check);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: review
          ? [
              card,
              if (answered) ...[const SizedBox(height: Space.md), body],
            ]
          : [body, const SizedBox(height: Space.md), card],
    );
  }

  /// Null where the body carries its own questions, or where the record
  /// cannot honestly support a check at all.
  Widget? _check(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    if (item.section == 'common_errors') {
      final wrong = record.s('wrong_form');
      final accepted = [?record.s('correct_form'), ?record.s('example_correct')];
      if (wrong == null || accepted.isEmpty) return null;
      return TypedCheck(
        prompt: wrong,
        tag: args.tag,
        accepted: accepted,
        instruction: l10n.exerciseErrorCorrection,
        onAnswered: (o) => _recordOutcome(ref, o),
      );
    }
    final c = choice;
    if (c == null) return null;
    return ChoiceCheck(
      prompt: c.pair.prompt,
      promptTag: c.pair.promptTag,
      options: c.options,
      answer: c.pair.answer,
      answerTag: c.pair.answerTag,
      caption: c.pair.caption,
      instruction: _instruction(l10n),
      onAnswered: (ok) => _record(ref, ok),
    );
  }

  String _instruction(AppLocalizations l10n) => switch (item.section) {
    'words' => l10n.exerciseWordMeaning,
    'prepositions' => l10n.exerciseFillBlank,
    _ => sectionName(l10n, section),
  };

  /// A typed correction the learner judged themselves. It goes through the
  /// exercise door, not [recordProgress], because an unproved mismatch must
  /// not become an Again on its way through a lesson.
  void _recordOutcome(WidgetRef ref, ExerciseOutcome outcome) {
    recordExerciseOutcome(ref, args, section, item.itemId, outcome);
    final (correct, total) = outcome.score;
    onFinished(correct, total);
  }

  void _record(WidgetRef ref, bool correct, {String? facet}) {
    recordProgress(
      ref,
      args,
      section,
      item.itemId,
      correct: correct ? 1 : 0,
      total: 1,
      // A verb cell is scheduled as that cell. Everything else is the
      // record itself, which is what an empty facet already means.
      srsRef: facet == null
          ? null
          : {'section': item.section, 'item_id': item.itemId, 'facet': facet},
    );
    onFinished(correct ? 1 : 0, 1);
  }

  Widget _body(BuildContext context, WidgetRef ref) {
    final r = record;
    Column column(List<Widget> children) =>
        Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children);
    // The heading a page would have carried in its title bar. Only the
    // sections whose check lives inside the body get one here: a review
    // card that printed the record's title above its question would often
    // be printing the answer.
    final heading = catalog.titles['${item.section}|${item.itemId}'];
    Widget titled(Widget child) => column([
      if (heading != null) ...[
        Directed(heading, tag: args.tag, style: context.text.titleLarge),
        const SizedBox(height: Space.sm),
      ],
      child,
    ]);
    return switch (item.section) {
      // A stuck word meets its card first and then, where our corpus
      // really uses it, the sentences that do. Most words have none and
      // the extras are simply empty; the ordinary lesson never asks.
      'words' => treatment
          ? column([_paired(context), ...treatmentWordExtras(context, args, catalog, r)])
          : _paired(context),
      'sentences' => _paired(context),
      'verbs' => _verb(context, ref),
      'conversations' =>
        titled(column(dialogueBody(context, args, r, phrasesFirst: treatment))),
      'collocations' => column([
        Directed(r.s('form') ?? '', tag: args.tag, style: context.text.titleLarge),
        const SizedBox(height: Space.sm),
        ...collocationBody(context, args, r),
      ]),
      'grammar' => titled(column([
        ...grammarBody(context, args, r),
        if (treatment) ...relatedGrammar(context, args, catalog, r),
      ])),
      // Extras before the body, so TextBody's questions still come last
      // and schedule the text once. Nothing on the phone means an empty
      // list here, and the text opens with its body as it always has.
      'graded_texts' => titled(column([
        if (treatment) ...treatmentTextExtras(context, args, catalog, r),
        TextBody(
          args: args,
          record: r,
          section: section,
          itemId: item.itemId,
          onGraded: onFinished,
          // Treatment opened with the words above; an ordinary lesson
          // ends with them instead, and neither shows the list twice.
          wordsAtEnd: !treatment,
        ),
      ])),
      'stories' => titled(
        TextBody(
          args: args,
          record: r,
          section: section,
          itemId: item.itemId,
          onGraded: onFinished,
        ),
      ),
      'numbers_time' => numberTile(args, r),
      'word_families' => column([
        Directed(familyHead(r), tag: args.tag, style: context.text.titleLarge),
        const SizedBox(height: Space.sm),
        ...familyBody(args, r),
      ]),
      'synonyms_antonyms' => synonymCard(context, args, r),
      'common_errors' => commonErrorCard(context, args, r),
      'idioms' => column([
        Directed(r.s('idiom') ?? '', tag: args.tag, style: context.text.titleLarge),
        const SizedBox(height: Space.sm),
        ...idiomBody(context, args, r),
      ]),
      'prepositions' => column([
        Directed(r.s('adposition') ?? '', tag: args.tag, style: context.text.titleLarge),
        const SizedBox(height: Space.sm),
        ...prepositionBody(context, args, r),
      ]),
      'letters' => column(letterBody(context, args, r)),
      // An exercise and a dictation already are their check, and both
      // schedule the sentence or verb cell they were built from.
      'exercises' => ExerciseCard(
        args: args,
        record: r,
        onAnswered: (o) {
          final (correct, total) = o.score;
          onFinished(correct, total);
        },
      ),
      'listening' =>
        r.s('mode') == 'dialogue_listening'
            ? DialogueListeningBody(
                args: args,
                record: r,
                // A dialogue the builder could not ask about fairly
                // never calls this, and the player gives it its own
                // Done button instead of stranding the lesson.
                onGraded: (ok) => onFinished(ok ? 1 : 0, 1),
              )
            : DictationBody(args: args, record: r, onGraded: (ok) => onFinished(ok ? 1 : 0, 1)),
      // A task's title is Arabic because the task is, so it keeps its
      // own tag rather than taking the language being learned.
      'goal_tracks' => column([
        Directed(
          trackItemTitle(r, args.tag).text,
          tag: trackItemTitle(r, args.tag).tag,
          style: context.text.titleLarge,
        ),
        const SizedBox(height: Space.sm),
        TrackItemBody(args: args, item: r, onGraded: onFinished),
      ]),
      _ => Text(context.l10n.learnNoResults),
    };
  }

  /// A word or a sentence with its meaning. These two had no detail page
  /// before the player, because a list row already says everything the
  /// record holds; a lesson needs the same material on its own.
  Widget _paired(BuildContext context) {
    final r = record;
    final text = r.s('value') ?? r.s('text') ?? '';
    final meaning = catalog.meanings['${item.section}|${item.itemId}'];
    final caption = [
      ?r.cefr,
      ?codeLabel('topic', r.s('topic'), args.backCode),
      ?r.s('register_note'),
    ].where((v) => v.isNotEmpty).join(' · ');
    return DetailCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Directed(
                  text,
                  tag: args.tag,
                  style: item.section == 'words'
                      ? context.text.headlineMedium
                      : context.text.titleLarge,
                ),
              ),
              RecordActions(
                args: args,
                section: section,
                itemId: item.itemId,
                front: text,
                back: meaning ?? '',
              ),
            ],
          ),
          if (meaning != null) ...[
            const SizedBox(height: Space.sm),
            Directed(meaning, tag: args.backTag),
          ],
          if (caption.isNotEmpty) ...[
            const SizedBox(height: Space.xs),
            Text(caption, style: context.text.bodyMedium?.copyWith(color: context.lux.ink3)),
          ],
        ],
      ),
    );
  }

  /// A verb, once its tier is on the phone.
  ///
  /// The check is built from the loaded table, which is why this section
  /// cannot follow the others through [_check]: an exercise scheduled
  /// `present|1sg`, and only the table knows what form that is or which
  /// other forms would be honest wrong answers. A verb whose forms do not
  /// differ enough to ask about — some Chinese verbs have one form for the
  /// whole table — can only be read and marked done.
  Widget _verb(BuildContext context, WidgetRef ref) {
    final entry = VerbIndexEntry.parse(record);
    if (entry == null) return Text(context.l10n.learnNoResults);
    final table = ref.watch(
      verbTableProvider((code: args.contentCode, verbId: entry.id, tierFile: entry.tierFile)),
    );
    return AsyncValueView<Rec?>(
      value: table,
      data: (r) {
        if (r == null) return Text(context.l10n.learnNoResults);
        final check = verbCheck(r, item.facet, backCode: args.backCode, lang: args.tag);
        final view = VerbTableView(args: args, entry: entry, record: r);
        if (check == null) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              view,
              const SizedBox(height: Space.md),
              FilledButton(
                key: const Key('learnLessonVerbDone'),
                onPressed: answered
                    ? null
                    : () {
                        recordProgress(ref, args, section, item.itemId);
                        onFinished(0, 0);
                      },
                child: Text(context.l10n.actionDone),
              ),
            ],
          );
        }
        final card = ChoiceCheck(
          key: const ValueKey('lessonVerbCheck'),
          prompt: check.prompt,
          promptTag: args.tag,
          options: check.options,
          answer: check.answer,
          answerTag: args.tag,
          instruction: context.l10n.exerciseVerbForm,
          onAnswered: (ok) => _record(ref, ok, facet: check.facet),
        );
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: review
              ? [
                  card,
                  if (answered) ...[const SizedBox(height: Space.md), view],
                ]
              : [view, const SizedBox(height: Space.md), card],
        );
      },
    );
  }
}
