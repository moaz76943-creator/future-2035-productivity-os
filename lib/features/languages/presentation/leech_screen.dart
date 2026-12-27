import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/localization/app_format.dart';
import '../../../core/design_system/app_theme.dart';
import '../../../core/design_system/tokens.dart';
import '../../../core/providers/core_providers.dart';
import '../../../shared/widgets/dialogs.dart';
import '../../../shared/widgets/module_scaffold.dart';
import '../application/learn_providers.dart';
import '../domain/content_manifest.dart';
import '../domain/content_srs.dart';
import '../domain/daily_path.dart';
import '../domain/leech_treatment.dart';
import 'daily_path_catalog.dart';
import 'learn_widgets.dart';
import 'lesson_player.dart';
import 'section_common.dart';

/// Items that need a different approach, and the approach itself.
///
/// The daily path holds these back rather than grinding them every morning,
/// which measured is what stops a struggling learner's path altogether. This
/// screen is the other half of that decision and the reason the two sit
/// behind one constant: items held back with nowhere to meet them again
/// would be abandonment with a polite name.
///
/// Nothing here shames anyone. There is no danger colour, no broken streak
/// and no counter that nags each morning; the card on the path appears while
/// something is actually being held back today and leaves when it is treated
/// or put aside. Retrievability and stability are not shown either, because
/// they are engine numbers and not a decision a learner can make.
class LeechScreen extends ConsumerWidget {
  const LeechScreen({super.key, required this.contentCode, required this.backTag});

  final String contentCode;
  final String backTag;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final args = SectionArgs(contentCode, backTag);
    final states = ref.watch(contentStatesProvider(contentCode)).value;
    final profile = ref.watch(pathProfileProvider(contentCode)).value;
    final catalog = ref.watch(dailyCatalogProvider((code: contentCode, back: args.backCode)));
    return ModuleScaffold(
      title: l10n.learnLeechTitle,
      hue: ModuleHue.flashcards,
      slivers: [
        SliverToBoxAdapter(
          child: states == null || profile == null
              ? const Center(child: CircularProgressIndicator())
              : catalog.when(
                  loading: () => const Center(child: CircularProgressIndicator()),
                  error: (_, _) => Text(l10n.packNotDownloaded),
                  data: (c) => _list(context, ref, args, c, states, profile),
                ),
        ),
      ],
    );
  }

  Widget _list(
    BuildContext context,
    WidgetRef ref,
    SectionArgs args,
    DailyCatalog catalog,
    List<ContentState> states,
    PathProfile profile,
  ) {
    final l10n = context.l10n;
    // An item a later content version removed keeps its row and leaves this
    // list, for the same reason it leaves the queue: there is no record on
    // the phone to treat. If the id returns, so does it.
    final here = [
      for (final s in states)
        if (catalog.present.contains('${s.ref.section}|${s.ref.itemId}')) s,
    ];
    final grouped = leechesBySection(here);
    final aside = suspendedLeeches(here);
    final session = planTreatment(
      here,
      minutes: profile.minutes,
      newCostOf: (s) => DailyPath.costOf(s).$1,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l10n.learnLeechIntro, style: context.text.bodyMedium),
        const SizedBox(height: Space.md),
        if (grouped.isEmpty)
          // Plainly, and without manufactured celebration.
          Text(l10n.learnLeechEmpty)
        else ...[
          FilledButton.icon(
            key: const Key('learnLeechStart'),
            onPressed: session.isEmpty
                ? null
                : () => _play(context, ref, args, catalog, session.items),
            icon: const Icon(Icons.healing_rounded),
            label: Text(l10n.learnLeechStartSession(session.items.length)),
          ),
          const SizedBox(height: Space.sm),
          for (final entry in grouped.entries)
            if (ContentSection.byId(entry.key) case final section?) ...[
              DetailHeading(sectionName(l10n, section)),
              for (final s in entry.value) _row(context, ref, args, catalog, s, section),
            ],
        ],
        if (aside.isNotEmpty) ...[
          DetailHeading(l10n.learnLeechSuspended),
          for (final s in aside)
            if (ContentSection.byId(s.ref.section) case final section?)
              _row(context, ref, args, catalog, s, section, suspended: true),
        ],
      ],
    );
  }

  Widget _row(
    BuildContext context,
    WidgetRef ref,
    SectionArgs args,
    DailyCatalog catalog,
    ContentState state,
    ContentSection section, {
    bool suspended = false,
  }) {
    final l10n = context.l10n;
    final item = state.ref;
    final repo = ref.read(leechTreatmentRepositoryProvider);
    return MaterialTile(
      key: Key('learnLeech_${item.section}_${item.itemId}_${item.facet}'),
      // The section's own title for the record, never its id, and never a
      // raw facet: 'present|1sg' is a scheduling key, not something to decode.
      text: catalog.titles['${item.section}|${item.itemId}'] ?? sectionName(l10n, section),
      tag: args.tag,
      meaning: catalog.meanings['${item.section}|${item.itemId}'],
      meaningTag: args.backTag,
      caption: [
        sectionName(l10n, section),
        l10n.learnLeechLapses(state.card.lapses),
        if (state.card.lastReviewAt case final d?) l10n.learnLeechLastReview(context.fmt.date(d)),
      ].join(' · '),
      trailing: [
        Icon(sectionIcon(section), size: 20, color: context.lux.ink3),
        PopupMenuButton<String>(
          key: Key('learnLeechActions_${item.section}_${item.itemId}'),
          onSelected: (action) async {
            switch (action) {
              case 'treat':
                _play(context, ref, args, catalog, [state]);
              case 'return':
                await repo.returnToPath(item);
                if (context.mounted) showMessage(context, l10n.learnLeechReturned);
              case 'know':
                await repo.knowThis(item);
                if (context.mounted) showMessage(context, l10n.learnLeechKnown);
              case 'suspend':
                await repo.setSuspended(item, true);
                if (context.mounted) {
                  showUndoSnack(
                    context,
                    l10n.learnLeechSuspendedSnack,
                    onUndo: () => unawaited(repo.setSuspended(item, false)),
                  );
                }
              case 'resume':
                await repo.setSuspended(item, false);
            }
          },
          itemBuilder: (_) => suspended
              ? [PopupMenuItem(value: 'resume', child: Text(l10n.learnLeechResume))]
              : [
                  PopupMenuItem(value: 'treat', child: Text(l10n.learnLeechTreatNow)),
                  PopupMenuItem(value: 'return', child: Text(l10n.learnLeechReturn)),
                  PopupMenuItem(value: 'know', child: Text(l10n.learnLeechKnowThis)),
                  PopupMenuItem(value: 'suspend', child: Text(l10n.learnLeechSuspend)),
                ],
        ),
      ],
      onTap: suspended ? null : () => _play(context, ref, args, catalog, [state]),
    );
  }

  /// One session, played with the record whole before anything is asked.
  ///
  /// `review: false` is the whole pedagogical difference, and it is not a
  /// trick: a review asks first because it is measuring, and an item that
  /// has failed that measurement eight times needs re-learning rather than a
  /// ninth measurement. The bodies are the sections' own, shared with their
  /// pages, so a treated record looks like itself and carries no written
  /// pronunciation, which the store already stripped as it unpacked it.
  ///
  /// The graded answer is recorded by the body, once. This only logs when the
  /// item was opened and acknowledges it when the answer succeeded, using
  /// B5's own rating rules so a partial comprehension check is hard rather
  /// than a miss and an item with nothing to ask acknowledges nothing.
  void _play(
    BuildContext context,
    WidgetRef ref,
    SectionArgs args,
    DailyCatalog catalog,
    List<ContentState> items,
  ) {
    final l10n = context.l10n;
    final repo = ref.read(leechTreatmentRepositoryProvider);
    final clock = ref.read(clockProvider);
    final session = repo.newSession();
    final logs = <String, String?>{};
    final opened = <String, DateTime>{};
    int? elapsed(ContentRef item) => opened[item.key] == null
        ? null
        : clock.now().difference(opened[item.key]!).inMilliseconds;
    openDetail(
      context,
      LessonPlayer(
        args: args,
        catalog: catalog,
        title: l10n.learnLeechTitle,
        items: [for (final s in items) (item: s.ref, review: false)],
        // Record whole first is only half of treating something
        // differently; the other half is the context the packs already
        // link to it, which the ordinary lesson has no reason to show.
        treatment: true,
        onItemShown: (item) {
          opened[item.key] = clock.now();
          unawaited(repo.start(session, item).then((id) => logs[item.key] = id));
        },
        onItemFinished: (item, correct, total) {
          final rating = total <= 0
              ? null
              : total == 1
              ? ContentSrs.ratingFromAnswer(correct: correct == 1)
              : ContentSrs.ratingFromExposure(questionsTotal: total, questionsCorrect: correct);
          unawaited(repo.finish(logs[item.key], item, rating, elapsedMs: elapsed(item)));
        },
        onItemSkipped: (item) =>
            unawaited(repo.skip(logs[item.key], item, elapsedMs: elapsed(item))),
      ),
    );
  }
}

/// The quiet card on the daily path, while something is held back today.
///
/// It counts [Lesson.setAsideLeeches] rather than re-deriving a number, so
/// the card and the queue cannot disagree about what was held back. Under the
/// shipped policy that list is empty and this renders nothing at all, which
/// is why the surface and the setting-aside are one constant.
class LeechCard extends StatelessWidget {
  const LeechCard({
    super.key,
    required this.lesson,
    required this.contentCode,
    required this.backTag,
  });

  final Lesson lesson;
  final String contentCode;
  final String backTag;

  @override
  Widget build(BuildContext context) {
    if (!lesson.hasSetAsideLeeches) return const SizedBox.shrink();
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.only(bottom: Space.md),
      child: DetailCard(
        child: Row(
          children: [
            Icon(Icons.healing_rounded, color: context.lux.ink2),
            const SizedBox(width: Space.sm),
            Expanded(child: Text(l10n.learnLeechCard(lesson.setAsideLeeches.length))),
            TextButton(
              key: const Key('learnLeechCardOpen'),
              onPressed: () => openDetail(
                context,
                LeechScreen(contentCode: contentCode, backTag: backTag),
              ),
              child: Text(l10n.learnLeechTreatNow),
            ),
          ],
        ),
      ),
    );
  }
}
