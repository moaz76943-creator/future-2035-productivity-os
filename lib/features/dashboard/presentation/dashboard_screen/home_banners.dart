part of '../dashboard_screen.dart';

/// Five stacked horizontal banners under Focus: Calendar, Goals, Notes,
/// Habits, Sounds. Each opens its screen directly.
class _HomeBanners extends ConsumerWidget {
  const _HomeBanners();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final now = ref.watch(clockProvider).now();
    final agenda = ref.watch(todayAgendaProvider).value ?? const [];
    final next = agenda.where((o) => o.end.isAfter(now)).firstOrNull;
    final notes = ref.watch(recentNotesProvider).value ?? const [];
    final habits = ref.watch(todayHabitsProvider).value ?? const [];
    final habitsDone = habits.where((h) => h.stats.doneToday).length;
    final noteTitle = notes.firstOrNull?.title.trim() ?? '';

    final calendarSub = next == null
        ? l10n.myDayNoEvents
        : l10n.myDayNextEvent(next.event.title, context.fmt.time(next.start));
    final notesSub = noteTitle.isEmpty ? l10n.noteBodyHint : noteTitle;
    final habitsSub = habits.isEmpty
        ? l10n.habitsNothingToday
        : l10n.habitsTodaySummary(habitsDone, habits.length);

    Widget banner(
      String key,
      _BannerArt art,
      String title,
      String subtitle,
      String route,
    ) =>
        Padding(
          padding: const EdgeInsets.only(top: Space.sm),
          child: _HomeBanner(
            key: Key(key),
            art: art,
            title: title,
            subtitle: subtitle,
            onTap: () => context.push(route),
          ),
        );

    return Padding(
      padding: const EdgeInsets.fromLTRB(Space.md, 0, Space.md, 0),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: Column(
            children: [
              banner(
                'homeBannerCalendar',
                _BannerArt.calendar,
                l10n.calendarTitle,
                calendarSub,
                Routes.calendar,
              ),
              banner(
                'homeBannerGoals',
                _BannerArt.goals,
                l10n.goalsTitle,
                l10n.goalTitleHint,
                Routes.goals,
              ),
              banner(
                'homeBannerNotes',
                _BannerArt.notes,
                l10n.notesTitle,
                notesSub,
                Routes.notes,
              ),
              banner(
                'homeBannerHabits',
                _BannerArt.habits,
                l10n.habitsTitle,
                habitsSub,
                Routes.habits,
              ),
              banner(
                'homeBannerSounds',
                _BannerArt.sounds,
                l10n.soundsTitle,
                l10n.soundsHint,
                Routes.sounds,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Full-resolution banner art with its exact pixel size, so the card ratio
/// always equals the picture ratio (no stretch, no crop). [textFlex] is the
/// share (out of 100) of the clean area next to the artwork that holds text.
enum _BannerArt {
  calendar(DeepFocusAssets.bannerCalendar, 2078, 757, 40),
  goals(DeepFocusAssets.bannerGoals, 2149, 732, 50),
  notes(DeepFocusAssets.bannerNotes, 2172, 724, 36),
  habits(DeepFocusAssets.bannerHabits, 2172, 724, 54),
  sounds(DeepFocusAssets.bannerSounds, 2172, 724, 41);

  const _BannerArt(this.asset, this.width, this.height, this.textFlex);

  final String asset;
  final int width;
  final int height;
  final int textFlex;

  double get aspectRatio => width / height;
}

/// The 3D artwork sits on the left. In RTL the text takes the clean right
/// side as is; in LTR only the picture is mirrored so the text (at the start
/// side, from [Directionality.of]) never covers the artwork.
class _HomeBanner extends StatelessWidget {
  const _HomeBanner({
    super.key,
    required this.art,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final _BannerArt art;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final lux = context.lux;
    final ltr = Directionality.of(context) == TextDirection.ltr;
    final image = Image.asset(
      art.asset,
      filterQuality: FilterQuality.high,
      isAntiAlias: true,
      fit: BoxFit.cover,
      excludeFromSemantics: true,
      errorBuilder: (_, _, _) => ColoredBox(color: lux.surface),
    );
    return Semantics(
      button: true,
      label: '$title, $subtitle',
      excludeSemantics: true,
      child: AspectRatio(
        aspectRatio: art.aspectRatio,
        child: Stack(
          fit: StackFit.expand,
          children: [
            // The art carries its own rounded frame: no extra border here.
            ltr ? Transform.flip(flipX: true, child: image) : image,
            Positioned.fill(
              child: Material(
                type: MaterialType.transparency,
                child: InkWell(
                  borderRadius: BorderRadius.circular(Radii.lg),
                  onTap: onTap,
                  child: Padding(
                    padding: const EdgeInsetsDirectional.only(start: Space.md, end: Space.sm),
                    child: Row(
                      children: [
                        Expanded(
                          flex: art.textFlex,
                          // Shrinks (never clips) when a large font would not fit the fixed-ratio art.
                          child: LayoutBuilder(
                            builder: (context, box) => FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: AlignmentDirectional.centerStart,
                              child: SizedBox(
                                width: box.maxWidth,
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      title,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: context.text.titleMedium?.copyWith(
                                        color: DeepFocusVisuals.textDark,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      subtitle,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: context.text.bodySmall?.copyWith(
                                        color: DeepFocusVisuals.textDark.withValues(alpha: 0.82),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                        Spacer(flex: 100 - art.textFlex),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
