import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/localization/app_format.dart';
import '../../../app/shell/global_banner.dart';
import '../../../core/design_system/app_theme.dart';
import '../../../core/design_system/tokens.dart';
import '../../../shared/widgets/module_scaffold.dart';
import '../application/behaviour_providers.dart';
import '../application/return_providers.dart';
import '../data/return_repository.dart';
import '../domain/content_manifest.dart';
import '../domain/content_srs.dart';
import '../domain/lesson_check.dart';
import '../domain/local_behaviour.dart';
import '../domain/record_access.dart';
import '../domain/who_said_it.dart';
import 'daily_path_catalog.dart';
import 'learn_widgets.dart';
import 'lesson_step.dart';
import 'section_common.dart';

/// One step of today: the record, and whether it is coming back.
typedef LessonItem = ({ContentRef item, bool review});

/// Today's lesson, played in the order the plan made it.
///
/// A row in the daily path used to open its section, which left the learner
/// to find the record again in a list of thousands and meant most of a
/// lesson never reached the SRS at all: only exercises, dictation and text
/// questions were graded anywhere. This plays the plan as B1 ordered it —
/// reviews first, most forgotten first, then new material with the long
/// exposure item closing — opening each record itself and recording every
/// graded answer where it happens.
///
/// The sequence is a snapshot. Answering changes the states the plan was
/// built from, so a player that re-planned after each answer would reshuffle
/// the rest of the day under the learner and could hand back an item it had
/// just scheduled. Leaving early is fine and needs no saved position: the
/// answers are already in the SRS, today's new dose is counted from the
/// review log, and reopening the path therefore plans what is actually left
/// rather than a second dose.
class LessonPlayer extends ConsumerStatefulWidget {
  const LessonPlayer({
    super.key,
    required this.args,
    required this.catalog,
    required this.items,
    this.initialIndex = 0,
    this.title,
    this.onItemShown,
    this.onItemFinished,
    this.onItemSkipped,
    this.treatment = false,
    this.treatmentItems = const {},
  });

  final SectionArgs args;
  final DailyCatalog catalog;
  final List<LessonItem> items;

  /// Where a tapped row starts. The rest of the day follows it in order,
  /// and what came before stays in the plan for when the learner wants it.
  final int initialIndex;

  /// Today's plan by default. A treatment session is not today's plan and
  /// should not say it is.
  final String? title;

  /// For a session that has to account for each item beside the review the
  /// record's own body already recorded — treatment logs when an item was
  /// opened and acknowledges it when the answer succeeded. Both are null for
  /// the daily path, which needs neither, and neither may schedule anything:
  /// one graded answer is one review, whoever is listening.
  final void Function(ContentRef item)? onItemShown;
  final void Function(ContentRef item, int correct, int total)? onItemFinished;
  final void Function(ContentRef item)? onItemSkipped;

  /// A treatment session, which reorders what surrounds a record without
  /// touching what grades it. The leech screen sets this for a whole
  /// manual session.
  final bool treatment;

  /// Individual items inside an ordinary lesson that are treatment: the
  /// automatic remedial dose at the head of today's path. Keyed by
  /// [ContentRef.key], because the same record could in principle also
  /// stand later in the day as itself. Only these steps reorder what
  /// surrounds the record and carry the treatment heading; the rest of
  /// the lesson is untouched, and the callbacks above account for these
  /// items alone.
  final Set<String> treatmentItems;

  @override
  ConsumerState<LessonPlayer> createState() => _LessonPlayerState();
}

class _LessonPlayerState extends ConsumerState<LessonPlayer> {
  late var _index = widget.initialIndex.clamp(0, widget.items.length);
  var _answered = false;
  var _done = 0;
  var _reviewsDone = 0;
  var _correct = 0;
  var _graded = 0;

  /// Minted when the session starts, recorded when it ends. The id is what
  /// makes the recording idempotent: a crash between finishing and saving,
  /// or leaving twice, cannot count one lesson twice.
  late final _return = ref.read(returnProvider.notifier);
  late final _behaviour = ref.read(behaviourRepositoryProvider);
  late final _eventId = ref.read(returnRepositoryProvider).mintEventId('lesson');
  final _session = Stopwatch()..start();

  /// Wrong options come from the whole section, and building that pool for
  /// fifteen thousand words once per lesson is enough.
  final _pools = <String, List<LessonPair>>{};

  bool get _finished => _index >= widget.items.length;

  @override
  void initState() {
    super.initState();
    _return;
    _behaviour;
    _eventId;
    // Started is counted at the start, on the device only, so a lesson
    // left early is visible as exactly that and not as nothing. The
    // completed half is recorded in dispose, beside the return session.
    if (!_finished) {
      unawaited(
        _behaviour
            .record('$_eventId-start', BehaviourKind.lessonStarted)
            .catchError((Object _) {}),
      );
    }
    if (!_finished) _shown(widget.items[_index].item);
  }

  @override
  void dispose() {
    _session.stop();
    // Leaving early still counts what was really done; an empty session
    // earns nothing, and the model refuses it even if this forgot to.
    if (_finished && widget.items.isNotEmpty) {
      unawaited(
        _behaviour
            .record('$_eventId-done', BehaviourKind.lessonCompleted)
            .catchError((Object _) {}),
      );
    }
    if (_done > 0) {
      unawaited(
        _return
            .recordSession(
              _eventId,
              items: _done,
              minutes: ReturnRepository.minutesOf(_session.elapsed),
              reviews: _reviewsDone,
              pair: (code: widget.args.contentCode, back: widget.args.backTag),
            )
            .catchError((Object _) {}),
      );
    }
    super.dispose();
  }

  List<LessonPair> _pool(String section) => _pools.putIfAbsent(section, () {
    final args = widget.args;
    return [
      for (final r in widget.catalog.bySection[section] ?? const <Rec>[])
        if (recordId(section, r) case final id when id.isNotEmpty)
          ?lessonPair(
            section,
            id,
            r,
            tag: args.tag,
            backTag: args.backTag,
            backCode: args.backCode,
            meaning: widget.catalog.meanings['$section|$id'],
            branch: widget.catalog.branches[id],
          ),
    ];
  });

  LessonChoice? _choice(ContentRef item, Rec record) {
    final args = widget.args;
    final pair = lessonPair(
      item.section,
      item.itemId,
      record,
      tag: args.tag,
      backTag: args.backTag,
      backCode: args.backCode,
      meaning: widget.catalog.meanings['${item.section}|${item.itemId}'],
      branch: widget.catalog.branches[item.itemId],
    );
    return pair == null ? null : lessonChoice(pair, _pool(item.section));
  }

  /// Whether something in this step will grade an answer.
  ///
  /// A verb counts as graded before its tier arrives, because the player
  /// cannot know until then whether its forms differ enough to ask about;
  /// the step offers its own way out if they do not.
  bool _hasCheck(ContentRef item, Rec record, LessonChoice? choice) {
    if (choice != null) return true;
    return switch (item.section) {
      'verbs' || 'exercises' => true,
      'common_errors' => record.s('wrong_form') != null && record.s('correct_form') != null,
      // A dialogue grades only where the builder found a fair turn and
      // the pack still holds it; the rest is listening, marked done.
      'listening' =>
        record.s('mode') != 'dialogue_listening' || whoSaidIt(record) != null,
      'graded_texts' || 'stories' || 'goal_tracks' => record.maps('questions').isNotEmpty,
      _ => false,
    };
  }

  void _onFinished(int correct, int total) {
    if (_answered) return;
    if (_isTreatment(widget.items[_index].item)) {
      widget.onItemFinished?.call(widget.items[_index].item, correct, total);
    }
    setState(() {
      _answered = true;
      _done++;
      if (widget.items[_index].review) _reviewsDone++;
      _correct += correct;
      _graded += total;
    });
  }

  void _next() {
    setState(() {
      _index++;
      _answered = false;
    });
    if (!_finished) _shown(widget.items[_index].item);
  }

  /// Treatment accounting hears only treatment items. In a manual
  /// session that is every item; in today's lesson it is the remedial
  /// dose alone, and an ordinary review must never acknowledge a leech
  /// it merely happened to grade.
  bool _isTreatment(ContentRef item) =>
      widget.treatment || widget.treatmentItems.contains(item.key);

  void _shown(ContentRef item) {
    if (_isTreatment(item)) widget.onItemShown?.call(item);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    // A lesson is the learner's work: the ad banner steps aside for it.
    return BannerSuppressed(
      child: ModuleScaffold(
        title: widget.title ?? l10n.learnPathToday,
        hue: ModuleHue.flashcards,
        slivers: [
          SliverToBoxAdapter(child: _finished ? _summary(context) : _step(context)),
        ],
      ),
    );
  }

  Widget _step(BuildContext context) {
    final l10n = context.l10n;
    final step = widget.items[_index];
    final item = step.item;
    final record = widget.catalog.record(item.section, item.itemId);
    final section = ContentSection.byId(item.section) ?? ContentSection.words;
    final choice = record == null ? null : _choice(item, record);
    final graded = record != null && _hasCheck(item, record, choice);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Icon(sectionIcon(section), size: 20, color: context.lux.ink2),
            const SizedBox(width: Space.xs),
            Expanded(
              child: Text(
                [
                  sectionName(l10n, section),
                  _isTreatment(item)
                      ? l10n.learnLeechTitle
                      : step.review
                      ? l10n.dashReview
                      : l10n.deckNewCards,
                ].join(' · '),
                style: context.text.titleSmall,
              ),
            ),
            Text(
              l10n.reviewProgress(_index + 1, widget.items.length),
              style: context.text.bodyMedium?.copyWith(color: context.lux.ink3),
            ),
          ],
        ),
        const SizedBox(height: Space.xs),
        LinearProgressIndicator(
          value: widget.items.isEmpty ? 1 : _index / widget.items.length,
        ),
        const SizedBox(height: Space.md),
        if (record == null)
          // The plan is built from what is on the phone, so this is a pack
          // removed mid-lesson rather than a normal state. Say so and let
          // the learner move on instead of stranding them here.
          Text(l10n.packNotDownloaded)
        else
          LessonStep(
            // A new step is a new widget, so no check can carry the last
            // item's picked answer into this one.
            key: ValueKey('lessonStep_${_index}_${item.key}'),
            args: widget.args,
            catalog: widget.catalog,
            item: item,
            record: record,
            review: step.review,
            answered: _answered,
            choice: choice,
            onFinished: _onFinished,
            treatment: _isTreatment(item),
          ),
        const SizedBox(height: Space.lg),
        Row(
          children: [
            if (!_answered)
              TextButton(
                key: const Key('learnLessonSkip'),
                // Skipping records no review at all. A skipped review stays
                // due and skipped new material stays new, which is the
                // honest result of not having done it. A session log may
                // still note that the item was passed over, because that is
                // not the same fact as walking away mid-session.
                onPressed: () {
                  if (_isTreatment(item)) widget.onItemSkipped?.call(item);
                  _next();
                },
                child: Text(l10n.actionSkip),
              ),
            const Spacer(),
            if (_answered)
              FilledButton(
                key: const Key('learnLessonNext'),
                onPressed: _next,
                child: Text(
                  _index + 1 >= widget.items.length ? l10n.actionDone : l10n.actionContinue,
                ),
              )
            else if (record != null && !graded)
              FilledButton(
                key: const Key('learnLessonDone'),
                onPressed: () {
                  // No check the data can support, so this is progress and
                  // not a review. `recordProgress` already holds that rule.
                  recordProgress(ref, widget.args, section, item.itemId);
                  _onFinished(0, 0);
                  _next();
                },
                child: Text(l10n.actionDone),
              ),
          ],
        ),
      ],
    );
  }

  Widget _summary(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l10n.reviewFinishedTitle, style: context.text.titleLarge),
        const SizedBox(height: Space.sm),
        Text(l10n.learnProgressCount(_done, widget.items.length)),
        if (_graded > 0) ...[
          const SizedBox(height: Space.xxs),
          Text(l10n.learnScore(_correct, _graded)),
        ],
        const SizedBox(height: Space.lg),
        FilledButton(
          key: const Key('learnLessonClose'),
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.actionDone),
        ),
      ],
    );
  }
}
