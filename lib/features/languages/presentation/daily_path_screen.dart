import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/localization/app_format.dart';
import '../../../core/design_system/app_theme.dart';
import '../../../core/design_system/tokens.dart';
import '../../../core/providers/core_providers.dart';
import '../../../shared/widgets/module_scaffold.dart';
import '../application/learn_providers.dart';
import '../domain/content_manifest.dart';
import '../domain/daily_path.dart';
import 'daily_path_catalog.dart';
import 'learn_widgets.dart';
import 'leech_screen.dart';
import 'lesson_player.dart';
import 'section_common.dart';
import 'stories_tracks.dart';
import 'treatment_play.dart';

export 'daily_path_catalog.dart' show stageOf;

/// Today's plan, from a level and a goal the learner chose (B1).
///
/// There is no placement test — Omran cancelled it — so the chosen level
/// only sets an entry point into each section's own order, and material
/// below it stays reachable as gaps. The planning itself is B1's
/// `DailyPath.plan`, unchanged; this screen builds its catalog from what is
/// downloaded and shows the result.
///
/// Reviews come from the SRS tables B5 specified, and only a graded answer
/// puts anything there: an exercise schedules the sentence or verb cell it
/// was built from, dictation its sentence, a text or episode itself through
/// its questions. Opening something schedules nothing, so the first day
/// really has no reviews and the second day has the ones the learner earned.
/// Accuracy, days away and today's new dose come from the review log, which
/// is why reopening the app cannot grant a second dose of new words.
///
/// Starting the lesson, or tapping any row in it, opens the record itself
/// in today's sequence. A row used to open its section and leave the
/// learner to find the record again in a list of thousands, which also
/// meant most of a lesson was never graded anywhere; the player presents
/// each record, checks what the data can honestly check, and records every
/// graded answer in the SRS as it happens.
class DailyPathScreen extends ConsumerStatefulWidget {
  const DailyPathScreen({super.key, required this.contentCode, required this.backTag});

  final String contentCode;
  final String backTag;

  @override
  ConsumerState<DailyPathScreen> createState() => _DailyPathScreenState();
}

class _DailyPathScreenState extends ConsumerState<DailyPathScreen> {
  /// Null until the saved choice arrives, and after that the learner's taps.
  /// The choice is kept per language, because the same person is B2 in one
  /// and A1 in another.
  PathProfile? _chosen;

  /// A suggestion dismissed in this visit, so the card leaves at once
  /// rather than waiting for the stored value to come back round.
  String? _dismissed;

  PathProfile _profile(PathProfile saved) => _chosen ?? saved;

  void _choose(PathProfile p) {
    setState(() => _chosen = p);
    unawaited(ref.read(contentSrsRepositoryProvider).saveProfile(p));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final args = SectionArgs(widget.contentCode, widget.backTag);
    final catalog = ref.watch(
      dailyCatalogProvider((code: widget.contentCode, back: args.backCode)),
    );
    final dismissed =
        _dismissed ?? ref.watch(dismissedSuggestionProvider(widget.contentCode)).value;
    final saved = ref.watch(pathProfileProvider(widget.contentCode)).value;
    final states = ref.watch(contentStatesProvider(widget.contentCode)).value;
    final pacing = ref.watch(contentPacingProvider(widget.contentCode)).value;
    // Loading is not empty. Planning with default profile, no states and a
    // zero dose let a fast tap start a lesson that knew nothing about
    // today, and a fast chip tap could overwrite a saved profile with
    // defaults for the fields the learner did not touch.
    if (saved == null || states == null || pacing == null) {
      return ModuleScaffold(
        title: l10n.learnDailyPath,
        hue: ModuleHue.flashcards,
        slivers: const [
          SliverToBoxAdapter(child: Center(child: CircularProgressIndicator())),
        ],
      );
    }
    final profile = _profile(saved);
    return ModuleScaffold(
      title: l10n.learnDailyPath,
      hue: ModuleHue.flashcards,
      slivers: [
        SliverToBoxAdapter(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Wrap(
                spacing: Space.xs,
                children: [
                  for (final level in DailyPath.levels)
                    ChoiceChip(
                      key: Key('learnPathLevel_$level'),
                      label: Text(l10n.learnLevel(level)),
                      selected: profile.level == level,
                      onSelected: (_) => _choose(
                      PathProfile(
                        lang: profile.lang,
                        level: level,
                        goal: profile.goal,
                        minutes: profile.minutes,
                      ),
                    ),
                    ),
                ],
              ),
              const SizedBox(height: Space.sm),
              Wrap(
                spacing: Space.xs,
                runSpacing: Space.xs,
                children: [
                  for (final m in DailyPath.minuteChoices)
                    ChoiceChip(
                      key: Key('learnPathMinutes_$m'),
                      label: Text(l10n.learnPathMinutesPerDay(m)),
                      selected: profile.minutes == m,
                      onSelected: (_) => _choose(
                      PathProfile(
                        lang: profile.lang,
                        level: profile.level,
                        goal: profile.goal,
                        minutes: m,
                      ),
                    ),
                    ),
                ],
              ),
              const SizedBox(height: Space.sm),
              Wrap(
                spacing: Space.xs,
                runSpacing: Space.xs,
                children: [
                  for (final g in DailyPath.goals.keys)
                    ChoiceChip(
                      key: Key('learnPathGoal_$g'),
                      label: Text(
                        switch (g) {
                          'general' => l10n.settingsGeneral,
                          // A goal of the path, not one of the five goal
                          // tracks, so it has its own key rather than
                          // borrowing a track's name.
                          'daily_life' => l10n.learnGoalDailyLife,
                          _ => trackName(l10n, g),
                        },
                      ),
                      selected: profile.goal == g,
                      onSelected: (_) => _choose(
                      PathProfile(
                        lang: profile.lang,
                        level: profile.level,
                        goal: g,
                        minutes: profile.minutes,
                      ),
                    ),
                    ),
                ],
              ),
              const SizedBox(height: Space.lg),
              Text(l10n.learnPathToday, style: context.text.titleMedium),
              const SizedBox(height: Space.sm),
              catalog.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (_, _) => Text(l10n.packNotDownloaded),
                data: (c) {
                  if (c.present.isEmpty) {
                    return Text(l10n.packNotDownloaded);
                  }
                  final now = ref.watch(clockProvider).now();
                  // An item a later content version removed keeps its row
                  // and leaves the queue, because the queue is built from
                  // what is on the phone. If the id returns, so does it.
                  final here = [
                    for (final s in states)
                      if (c.present.contains('${s.ref.section}|${s.ref.itemId}')) s,
                  ];
                  final atStage = c.stages.values.where((s) => s == profile.stage).length;
                  final lesson = DailyPath.plan(
                    profile,
                    c.catalog,
                    here,
                    now,
                    // Calendar fields, not a local duration: around a DST
                    // change the early hours used to repeat or skip a
                    // rotation day.
                    DateTime.utc(now.year, now.month, now.day)
                        .difference(DateTime.utc(now.year))
                        .inDays,
                    accuracy7d: pacing.accuracy7d,
                    daysAway: pacing.daysAway,
                    introducedToday: pacing.introducedToday,
                    stageIntroducedRatio: atStage == 0
                        ? 0
                        : {
                                  // Items, not facets: several cells of one
                                  // verb used to inflate the ratio past the
                                  // suggestion threshold on their own.
                                  for (final s in here)
                                    if (!s.isNew &&
                                        c.stages['${s.ref.section}|${s.ref.itemId}'] ==
                                            profile.stage)
                                      '${s.ref.section}|${s.ref.itemId}',
                                }.length /
                              atStage,
                  );
                  // The automatic remedial dose heads the lesson: due
                  // leech words, record whole first, same accounting as
                  // a manual session, under their own heading below.
                  final remedial = [for (final item in lesson.remedial)
                    if (ContentSection.byId(item.section) != null) item];
                  final items = <LessonItem>[
                    for (final item in remedial) (item: item, review: false),
                    for (final item in lesson.reviews)
                      if (ContentSection.byId(item.section) != null)
                        (item: item, review: true),
                    for (final item in lesson.newItems)
                      if (ContentSection.byId(item.section) != null)
                        (item: item, review: false),
                  ];
                  final reviewCount = items.where((i) => i.review).length;
                  void play(int from) {
                    final treatment = TreatmentCallbacks(ref);
                    openDetail(context, LessonPlayer(
                      args: args, catalog: c, items: items, initialIndex: from,
                      treatmentItems: {for (final item in remedial) item.key},
                      onItemShown: treatment.onShown,
                      onItemFinished: treatment.onFinished,
                      onItemSkipped: treatment.onSkipped,
                    ));
                  }
                  Widget row(int index) {
                    final item = items[index].item;
                    final review = items[index].review;
                    return MaterialTile(
                    key: Key(
                      'learnPath${review ? 'Review' : 'Item'}_${item.section}_${item.itemId}',
                    ),
                    // A missing title shows the section, never the item id.
                    text: c.titles['${item.section}|${item.itemId}'] ??
                        sectionName(l10n, ContentSection.byId(item.section)!),
                    tag: args.tag,
                    caption: [
                      sectionName(
                        l10n,
                        ContentSection.byId(item.section)!,
                      ),
                      // No raw facet: 'present|1sg' is a scheduling key,
                      // not something a learner should have to decode.
                    ].join(' · '),
                    trailing: [
                      Icon(review ? Icons.replay_rounded : Icons.chevron_right_rounded),
                    ],
                    // The record itself, with the rest of the day after it
                    // in order. Nothing here routes to a section list.
                    onTap: () => play(index),
                    );
                  }
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (lesson.suggestion case final s? when s != dismissed)
                        _suggestion(context, profile, s),
                      // Nothing at all under the shipped policy, because
                      // nothing is held back then.
                      LeechCard(
                        lesson: lesson,
                        contentCode: widget.contentCode,
                        backTag: widget.backTag,
                      ),
                      // Today's introduced count, not a permanent zero.
                      Text(l10n.learnProgressCount(pacing.introducedToday, items.length)),
                      if (items.isNotEmpty) ...[
                        const SizedBox(height: Space.sm),
                        FilledButton.icon(
                          key: const Key('learnPathStart'),
                          onPressed: () => play(0),
                          icon: const Icon(Icons.play_arrow_rounded),
                          label: Text(l10n.actionStart),
                        ),
                      ],
                      if (remedial.isNotEmpty) ...[
                        DetailHeading(l10n.learnLeechTitle),
                        for (var i = 0; i < remedial.length; i++) row(i),
                      ],
                      // Reviews first, most forgotten first, then new
                      // material: the order B1 simulated, not a preference.
                      if (reviewCount > 0) ...[
                        DetailHeading(l10n.dashReview),
                        for (var i = remedial.length; i < remedial.length + reviewCount; i++) row(i),
                      ],
                      if (items.length > remedial.length + reviewCount) ...[
                        DetailHeading(l10n.deckNewCards),
                        for (var i = remedial.length + reviewCount; i < items.length; i++) row(i),
                      ],
                      // Sections with nothing at this stage say so, because a
                      // plan that silently drops grammar looks like a plan
                      // that never had it.
                      for (final s in lesson.skippedSections.keys
                          .where((s) => ContentSection.byId(s) != null))
                        Padding(
                          padding: const EdgeInsets.only(top: Space.xxs),
                          child: Text(
                            '${sectionName(l10n, ContentSection.byId(s)!)}'
                            ' · ${l10n.learnNoResults}',
                            style: context.text.bodyMedium?.copyWith(color: context.lux.ink3),
                          ),
                        ),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ],
    );
  }

  /// What measured accuracy suggests, offered once and never applied.
  ///
  /// B1 computes this from the review log: most of the stage introduced at
  /// good accuracy suggests the next level, and accuracy under 55% suggests
  /// the one below. There is no placement test, so the learner's chosen
  /// level stands until they change it themselves — the button here is that
  /// change, made by them, and dismissing the card stores the suggestion so
  /// it does not return every morning.
  Widget _suggestion(BuildContext context, PathProfile profile, String suggestion) {
    final l10n = context.l10n;
    final level = suggestion.split('_').last;
    if (!DailyPath.levels.contains(level) || level == profile.level) {
      return const SizedBox.shrink();
    }
    return Padding(
      padding: const EdgeInsets.only(bottom: Space.md),
      child: DetailCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              suggestion.startsWith('ready_for')
                  ? l10n.learnPathReadyForLevel(level)
                  : l10n.learnPathConsiderLevel(level),
            ),
            const SizedBox(height: Space.sm),
            Row(
              children: [
                FilledButton(
                  key: Key('learnPathSuggestion_$level'),
                  onPressed: () => _choose(
                    PathProfile(
                      lang: profile.lang,
                      level: level,
                      goal: profile.goal,
                      minutes: profile.minutes,
                    ),
                  ),
                  child: Text(l10n.learnLevel(level)),
                ),
                const SizedBox(width: Space.xs),
                TextButton(
                  key: const Key('learnPathSuggestionDismiss'),
                  onPressed: () {
                    setState(() => _dismissed = suggestion);
                    unawaited(
                      ref
                          .read(contentSrsRepositoryProvider)
                          .dismissSuggestion(widget.contentCode, suggestion),
                    );
                  },
                  child: Text(l10n.actionClose),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

