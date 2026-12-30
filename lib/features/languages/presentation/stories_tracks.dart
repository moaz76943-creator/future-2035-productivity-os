import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/localization/app_format.dart';
import '../../../app/routing/routes.dart';
import '../../../core/design_system/tokens.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../application/family_safe_provider.dart';
import '../application/learn_providers.dart';
import '../domain/content_manifest.dart';
import '../domain/record_access.dart';
import '../domain/story_family_safe.dart';
import '../domain/story_season_two.dart';
import 'learn_widgets.dart';
import 'reading_screens.dart';
import 'section_common.dart';
import 'story_cast.dart';
import 'track_items.dart';

/// Serialised stories, and the five goal tracks.
///
/// An episode is a text with a recap and a cliffhanger, so it is read by
/// the same page as a graded text rather than a second reader that drifts.
/// Goal tracks hold references, not copies: a module points at words,
/// sentences, combinations and dialogues that already exist, which is why
/// opening one leads into those sections instead of a private copy of them
/// that a content update would leave behind.
class StoriesScreen extends ConsumerWidget {
  const StoriesScreen({super.key, required this.contentCode, required this.backTag});

  final String contentCode;
  final String backTag;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final args = SectionArgs(contentCode, backTag);
    // Family-safe is a parent's device-wide choice, read here so the
    // list, its search and its level counts all narrow together.
    final familySafe = ref.watch(familySafeStoriesProvider).value ?? false;
    return SectionList(
      args: args,
      section: ContentSection.stories,
      title: context.l10n.secStories,
      filter: familySafe ? isFamilySafeStory : null,
      header: SwitchListTile(
        key: const Key('learnFamilySafeToggle'),
        secondary: const Icon(Icons.family_restroom_rounded),
        title: Text(context.l10n.learnFamilySafeStories),
        subtitle: Text(context.l10n.learnFamilySafeStoriesHint),
        value: familySafe,
        onChanged: (on) => unawaited(saveFamilySafeStories(ref, on)),
      ),
      searchText: (r) => r.s('title') ?? '',
      tile: (c, ref, r) => MaterialTile(
        key: Key('learnSeries_${r.s('series_id')}'),
        text: r.s('title') ?? '',
        tag: args.tag,
        caption: [
          ?r.cefr,
          c.l10n.packItemCount(r.maps('episodes').length),
        ].join(' · '),
        trailing: const [Icon(Icons.chevron_right_rounded)],
        onTap: () => openDetail(c, _SeriesPage(args: args, record: r)),
      ),
    );
  }
}

class _SeriesPage extends ConsumerWidget {
  const _SeriesPage({required this.args, required this.record});

  final SectionArgs args;
  final Rec record;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final episodes = record.maps('episodes');
    final progress =
        ref.watch(sectionProgressProvider((code: args.contentCode, section: ContentSection.stories))).value ?? const {};
    // Season two inherits season one's progress for display: a chapter
    // whose source episodes are all done is done, without any row
    // being rewritten to say so.
    final doneChapters = record.i('season') == 2
        ? seasonTwoDoneChapters(record, {
            for (final e in progress.entries)
              if (e.value.state == 'done') e.key,
          })
        : const <int>{};
    bool done(int i, Rec e) =>
        progress['${record.s('series_id')}#${e.i('episode') ?? i + 1}']?.state ==
            'done' ||
        doneChapters.contains(e.i('episode') ?? i + 1);
    // Where the learner stopped is the first unfinished episode, which is
    // a fact in the progress rows and not a guess about their habits.
    final next = episodes.indexed
        .where((entry) => !done(entry.$1, entry.$2))
        .map((entry) => entry.$1)
        .firstOrNull;
    // The longer second season of this series, when it can honestly
    // be built from the downloaded episodes; absent stays absent.
    // While family-safe mode is on it stays hidden: a chapter is two
    // or three episodes in one sitting, one band up, which is the
    // opposite of the short beginner sitting the mode promises.
    final familySafe = ref.watch(familySafeStoriesProvider).value ?? false;
    final seasonTwo = record.i('season') == 2 || familySafe
        ? null
        : storySeasonTwo(record);
    return DetailPage(
      title: record.i('season') == 2
          ? '${record.s('title') ?? ''} · ${context.l10n.learnStorySeason(2)}'
          : record.s('title') ?? '',
      children: [
        if (record.s('setting') case final s?) Directed(s, tag: args.tag),
        const SizedBox(height: Space.md),
        if (next != null && next > 0)
          Padding(
            padding: const EdgeInsets.only(bottom: Space.md),
            child: FilledButton(
              key: const Key('learnStoryContinue'),
              onPressed: () => _open(context, episodes[next], next),
              child: Text(context.l10n.learnContinueWhereLeft),
            ),
          ),
        for (final (i, e) in episodes.indexed)
          MaterialTile(
            key: Key('learnEpisode_$i'),
            text: e.s('title') ?? '',
            tag: args.tag,
            caption: [
              context.l10n.learnStoryEpisode(e.i('episode') ?? i + 1),
              context.l10n.learnQuestionsCount(e.maps('questions').length),
            ].join(' · '),
            trailing: [
              Icon(
                done(i, e)
                    ? Icons.check_circle_rounded
                    : Icons.chevron_right_rounded,
              ),
            ],
            onTap: () => _open(context, e, i),
          ),
        if (seasonTwo case final s2?) ...[
          const SizedBox(height: Space.md),
          MaterialTile(
            key: const Key('learnStorySeasonTwo'),
            text: context.l10n.learnStorySeason(2),
            tag: args.tag,
            caption: [
              ?s2.cefr,
              context.l10n.packItemCount(s2.maps('episodes').length),
            ].join(' · '),
            trailing: const [Icon(Icons.auto_stories_rounded)],
            onTap: () =>
                openDetail(context, _SeriesPage(args: args, record: s2)),
          ),
        ],
      ],
    );
  }

  /// One episode, with the way into the next one under its hook.
  ///
  /// The next episode replaces this page instead of stacking on it. A
  /// reader who follows five hooks in a sitting should find the series
  /// list behind the back button, not four episodes they have already
  /// finished, and replacement is also what keeps the questions of a
  /// finished episode from being answerable again by going back.
  void _open(BuildContext context, Rec episode, int i, {bool replace = false}) {
    final episodes = record.maps('episodes');
    final next = i + 1 < episodes.length ? episodes[i + 1] : null;
    final page = TextPage(
      args: args,
      // The cast rides with the episode: it lives on the series, and this
      // is the last place that still has the series in hand.
      record: episodeWithCast(record, episode),
      section: ContentSection.stories,
      itemId: '${record.s('series_id')}#${episode.i('episode') ?? i + 1}',
      // The series ending gets neither: its data has no cliffhanger, and
      // a disabled button would only announce that nothing follows.
      onNextEpisode: next == null
          ? null
          : (c) => _open(c, next, i + 1, replace: true),
      nextEpisodeNumber: next?.i('episode') ?? (next == null ? null : i + 2),
    );
    if (replace) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(builder: (_) => page),
      );
    } else {
      openDetail(context, page);
    }
  }
}

String trackName(AppLocalizations l10n, String? id) => switch (id) {
  'travel' => l10n.trackTravel,
  'work' => l10n.trackWork,
  'tech' => l10n.trackTech,
  'study' => l10n.trackStudy,
  'exam' => l10n.trackExam,
  // An unknown track id is an internal code, not a name to show.
  _ => l10n.learnGoalTracks,
};

/// Reference kinds in the track data, and the section each one lives in.
const trackRefSections = {
  'words': ContentSection.words,
  'sent': ContentSection.sentences,
  'coll': ContentSection.collocations,
  'conv': ContentSection.conversations,
};

class GoalTracksScreen extends ConsumerWidget {
  const GoalTracksScreen({super.key, required this.contentCode, required this.backTag});

  final String contentCode;
  final String backTag;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final args = SectionArgs(contentCode, backTag);
    return SectionList(
      args: args,
      section: ContentSection.goalTracks,
      title: context.l10n.learnGoalTracks,
      levelOf: (_) => null,
      searchText: (r) => r.s('track_id') ?? '',
      tile: (c, ref, r) => MaterialTile(
        key: Key('learnTrack_${r.s('track_id')}'),
        text: trackName(c.l10n, r.s('track_id')),
        tag: args.backTag,
        caption: c.l10n.packItemCount(
          r.maps('modules').fold(0, (a, m) => a + m.maps('refs').length),
        ),
        trailing: const [Icon(Icons.chevron_right_rounded)],
        onTap: () => openDetail(c, _TrackPage(args: args, record: r)),
      ),
    );
  }
}

class _TrackPage extends ConsumerWidget {
  const _TrackPage({required this.args, required this.record});

  final SectionArgs args;
  final Rec record;

  @override
  Widget build(BuildContext context, WidgetRef ref) => DetailPage(
    title: trackName(context.l10n, record.s('track_id')),
    children: [
      for (final m in record.maps('modules'))
        DetailCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Explanation(m.explained('title', args.backCode)),
              if (m.s('cefr') case final l?) Text(context.l10n.learnLevel(l)),
              const SizedBox(height: Space.xs),
              // What was written for this module and exists nowhere else,
              // before the references into sections the learner may not have
              // downloaded yet.
              for (final item in m.maps('items'))
                MaterialTile(
                  key: Key('learnTrackItem_${item.s('id')}'),
                  text: trackItemTitle(item, args.tag).text,
                  tag: trackItemTitle(item, args.tag).tag,
                  caption: [
                    ?item.s('cefr'),
                    if (item.maps('questions').isNotEmpty)
                      context.l10n.learnQuestionsCount(item.maps('questions').length),
                  ].join(' · '),
                  trailing: const [Icon(Icons.chevron_right_rounded)],
                  onTap: () =>
                      openDetail(context, TrackItemPage(args: args, item: item)),
                ),
              // Counts per section, then the section itself. Resolving every
              // reference to a title here would unpack four packs to draw a
              // list of links.
              for (final e in _counts(m).entries)
                ListTile(
                  dense: true,
                  leading: Icon(sectionIcon(e.key)),
                  title: Text(sectionName(context.l10n, e.key)),
                  trailing: Text(context.l10n.packItemCount(e.value)),
                  onTap: () => context.push(
                    Routes.learnSection(args.contentCode, e.key.id, back: args.backTag),
                  ),
                ),
            ],
          ),
        ),
    ],
  );

  Map<ContentSection, int> _counts(Rec module) {
    final out = <ContentSection, int>{};
    for (final r in module.maps('refs')) {
      final section = trackRefSections[r.s('kind')];
      if (section != null) out[section] = (out[section] ?? 0) + 1;
    }
    return out;
  }
}
