import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/localization/app_format.dart';
import '../../../app/routing/routes.dart';
import '../../../core/design_system/tokens.dart';
import '../../../core/providers/core_providers.dart';
import '../../flashcards/application/flashcards_providers.dart';
import '../application/learn_providers.dart';
import '../application/return_providers.dart';
import '../domain/content_manifest.dart';
import '../domain/daily_path.dart';
import '../domain/daily_return.dart';
import '../domain/language_codes.dart';
import 'daily_path_catalog.dart';
import 'learn_widgets.dart';
import 'today_return_card.dart';

/// "Today" on the first screen: due cards, today's lesson, one optional
/// drill, and the quiet facts around them.
///
/// This is the wiring, not a second planner. The due count is the
/// flashcards repository's own, the lesson is the real `DailyPath.plan`
/// over what is downloaded — the same call the daily path screen makes,
/// minus the level suggestion, which changes no count — and
/// `ReturnState.plan` only decides how the day is presented: reviews
/// first, a comeback dose after an absence, nothing invented to fill an
/// empty queue. A learner with no language, no due cards and no history
/// sees no card at all, because a today card about nothing is noise on a
/// home screen that already has plenty to say.
class TodaySection extends ConsumerWidget {
  const TodaySection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(returnProvider).value;
    if (state == null) return const SizedBox.shrink();
    final due = ref.watch(totalDueProvider).value ?? 0;
    final pair = ref.watch(returnPairProvider).value;
    if (pair == null && due == 0 && state.days.isEmpty) return const SizedBox.shrink();
    final back = pair?.back ?? context.language.tag;
    if (pair == null) {
      return _card(context, ref, state, due: due, newItems: 0, lessonSeconds: 0, code: null, back: back);
    }
    return _WithLesson(state: state, due: due, code: pair.code, back: back);
  }
}

/// The lesson half, apart so the catalog is only read when a language is
/// actually known. While it loads, or when nothing is downloaded, the
/// lesson step simply is not there yet; the rest of the day still is.
class _WithLesson extends ConsumerWidget {
  const _WithLesson({required this.state, required this.due, required this.code, required this.back});

  final ReturnState state;
  final int due;
  final String code;
  final String back;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final catalog = ref.watch(dailyCatalogProvider((code: code, back: codesForTag(back).content))).value;
    final profile = ref.watch(pathProfileProvider(code)).value;
    final states = ref.watch(contentStatesProvider(code)).value;
    final pacing = ref.watch(contentPacingProvider(code)).value;
    var newItems = 0;
    var lessonSeconds = 0;
    if (catalog != null && catalog.present.isNotEmpty && profile != null && states != null && pacing != null) {
      final now = ref.watch(clockProvider).now();
      final here = [
        for (final s in states)
          if (catalog.present.contains('${s.ref.section}|${s.ref.itemId}')) s,
      ];
      final lesson = DailyPath.plan(
        profile,
        catalog.catalog,
        here,
        now,
        DateTime.utc(now.year, now.month, now.day).difference(DateTime.utc(now.year)).inDays,
        accuracy7d: pacing.accuracy7d,
        daysAway: pacing.daysAway,
        introducedToday: pacing.introducedToday,
      );
      newItems = lesson.newItems.length;
      lessonSeconds = lesson.seconds;
    }
    return _card(context, ref, state,
        due: due, newItems: newItems, lessonSeconds: lessonSeconds, code: code, back: back);
  }
}

Widget _card(
  BuildContext context,
  WidgetRef ref,
  ReturnState state, {
  required int due,
  required int newItems,
  required int lessonSeconds,
  required String? code,
  required String back,
}) {
  final l10n = context.l10n;
  final today = state.observe(civilOrdinal(ref.watch(clockProvider).now().toLocal()));
  final steps = [
    for (final s in state.plan(today, dueReviews: due, newItems: newItems, lessonSeconds: lessonSeconds))
      // A drill names a language section, so without a language there is
      // nowhere honest for it to go.
      if (s.kind != 'drill' || code != null) s,
  ];
  return Padding(
    padding: const EdgeInsets.fromLTRB(Space.md, Space.md, Space.md, 0),
    child: TodayReturnCard(
      key: const Key('todayReturnCard'),
      steps: steps,
      streak: state.streak(today),
      goal: state.goal(today),
      strings: TodayStrings(
        title: l10n.todayTitle,
        reviewsDue: l10n.todayReviewsDue,
        reviewsDeferred: l10n.todayReviewsDeferred,
        lesson: l10n.todayLesson,
        drillOptional: l10n.todayDrillOptional,
        goalProgress: l10n.todayGoalProgress,
        goalDone: l10n.todayGoalDone,
        streakDays: l10n.todayStreakDays,
        restToday: l10n.todayRest,
        markRest: l10n.todayMarkRest,
        comebackNote: l10n.todayComeback,
        sectionName: (id) => sectionName(l10n, ContentSection.byId(id) ?? ContentSection.exercises),
      ),
      onStep: (s) {
        // Reviewing needs a deck, and the decks screen is where the home
        // review section already sends people for exactly that reason.
        if (s.kind == 'reviews') {
          context.go(Routes.flashcards);
        } else if (s.kind == 'lesson') {
          unawaited(context.push(Routes.learnSection(code!, 'daily_path', back: back)));
        } else {
          unawaited(context.push(Routes.learnSection(code!, s.section ?? 'exercises', back: back)));
        }
      },
      onMarkRest: () => unawaited(ref.read(returnProvider.notifier).markRestToday()),
    ),
  );
}
