import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/localization/app_format.dart';
import '../../../app/routing/routes.dart';
import '../../../core/design_system/tokens.dart';
import '../../../core/theme/deep_focus_visuals.dart';
import '../../calendar/data/events_repository.dart';
import '../../goals/application/goals_providers.dart';
import '../../goals/data/goals_repository.dart';
import '../../notes/application/notes_providers.dart';
import '../../notes/data/notes_repository.dart';
import '../application/dashboard_providers.dart';

/// Image files for the home banners. Drop the artwork in; until then the
/// emerald gradient with an icon is shown.
abstract final class HomeBannerAssets {
  static const String _dir = 'assets/images/home_banners';
  static const String calendar = '$_dir/calendar.png';
  static const String goals = '$_dir/goals.png';
  static const String notes = '$_dir/notes.png';
  static const String habits = '$_dir/habits.png';
  static const String sounds = '$_dir/sounds.png';
}

/// Five bright horizontal banners under the focus banner:
/// calendar, goals, notes, habits and sounds.
class HomeFeatureBanners extends ConsumerWidget {
  const HomeFeatureBanners({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final fmt = context.fmt;

    final agenda = ref.watch(todayAgendaProvider).value;
    final EventOccurrence? next = (agenda == null || agenda.isEmpty) ? null : agenda.first;
    final calendarSub = agenda == null
        ? null
        : next == null
        ? l10n.myDayNoEvents
        : l10n.myDayNextEvent(
            next.event.title.isEmpty ? l10n.untitled : next.event.title,
            fmt.time(next.start),
          );

    final goals = ref.watch(goalsListProvider(GoalStatus.active)).value;
    final goalsSub = goals == null ? null : l10n.homeBannerGoals(goals.length);

    final notes = ref
        .watch(notesListProvider((view: NotesView.all, notebookId: null, tag: null)))
        .value;
    final notesSub = notes == null ? null : l10n.homeBannerNotes(notes.length);

    final habits = ref.watch(todayHabitsProvider).value;
    final habitsSub = habits == null || habits.isEmpty
        ? null
        : l10n.habitsTodaySummary(habits.where((h) => h.stats.doneToday).length, habits.length);

    final items = <_Banner>[
      _Banner('homeBannerCalendar', l10n.navCalendar, calendarSub, Icons.calendar_month_rounded,
          HomeBannerAssets.calendar, Routes.calendar),
      _Banner('homeBannerGoals', l10n.moduleGoals, goalsSub, Icons.flag_rounded,
          HomeBannerAssets.goals, Routes.goals),
      _Banner('homeBannerNotes', l10n.moduleNotes, notesSub, Icons.sticky_note_2_rounded,
          HomeBannerAssets.notes, Routes.notes),
      _Banner('homeBannerHabits', l10n.moduleHabits, habitsSub, Icons.event_repeat_rounded,
          HomeBannerAssets.habits, Routes.habits),
      _Banner('homeBannerSounds', l10n.soundsTitle, l10n.homeBannerSounds,
          Icons.graphic_eq_rounded, HomeBannerAssets.sounds, Routes.sounds),
    ];
    return Padding(
      padding: const EdgeInsets.fromLTRB(Space.sm, Space.sm, Space.sm, 0),
      child: Column(
        children: [
          for (final b in items)
            Padding(
              padding: const EdgeInsets.only(bottom: Space.xs),
              child: _BannerTile(banner: b),
            ),
        ],
      ),
    );
  }
}

class _Banner {
  const _Banner(this.id, this.title, this.subtitle, this.icon, this.asset, this.route);
  final String id;
  final String title;
  final String? subtitle;
  final IconData icon;
  final String asset;
  final String route;
}

class _BannerTile extends StatelessWidget {
  const _BannerTile({required this.banner});
  final _Banner banner;

  @override
  Widget build(BuildContext context) {
    final sub = banner.subtitle;
    return Semantics(
      button: true,
      label: sub == null ? banner.title : '${banner.title}, $sub',
      excludeSemantics: true,
      child: ClipRRect(
        key: Key(banner.id),
        borderRadius: BorderRadius.circular(DeepFocusVisuals.cardRadius),
        child: Material(
          color: DeepFocusVisuals.tealPrimary,
          child: InkWell(
            onTap: () => context.push(banner.route),
            child: SizedBox(
              height: 84,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  // Fallback first: shown while the artwork is missing or still loading.
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: AlignmentDirectional.centerStart,
                        end: AlignmentDirectional.centerEnd,
                        colors: [Color(0xFF0D7A7E), Color(0xFF14B8A6), Color(0xFF7AD9C8)],
                      ),
                    ),
                  ),
                  Image.asset(
                    banner.asset,
                    fit: BoxFit.cover,
                    excludeFromSemantics: true,
                    errorBuilder: (_, _, _) => const SizedBox.shrink(),
                  ),
                  // Scrim on the text side (start) keeps the white text readable in RTL and LTR.
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: AlignmentDirectional.centerStart,
                        end: AlignmentDirectional.centerEnd,
                        colors: [Color(0xB8062E30), Color(0x55062E30), Color(0x00062E30)],
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsetsDirectional.symmetric(horizontal: Space.md),
                    child: Row(
                      children: [
                        Icon(banner.icon, color: Colors.white, size: 28),
                        const SizedBox(width: Space.sm),
                        Expanded(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                banner.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: context.text.titleMedium?.copyWith(color: Colors.white),
                              ),
                              if (sub != null)
                                Text(
                                  sub,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: context.text.labelLarge?.copyWith(
                                    color: Colors.white.withValues(alpha: 0.94),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
