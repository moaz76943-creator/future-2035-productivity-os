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

    Widget banner(String key, _BannerArt art, String title, String subtitle, String route) =>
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
              banner('homeBannerNotes', _BannerArt.notes, l10n.notesTitle, notesSub, Routes.notes),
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

/// Full-resolution banner art with its exact pixel size (transparent rounded
/// corners are baked in), so the card ratio always equals the picture ratio
/// (no stretch, no crop). [textFlex] is the share (out of 100) of the clean
/// area next to the artwork that holds text.
enum _BannerArt {
  calendar(DeepFocusAssets.bannerCalendar, 2222, 710, 42, Color(0xFF2F86C8)),
  goals(DeepFocusAssets.bannerGoals, 2102, 672, 50, Color(0xFF15958F)),
  notes(DeepFocusAssets.bannerNotes, 2122, 678, 35, Color(0xFF6B5FD0)),
  habits(DeepFocusAssets.bannerHabits, 2094, 669, 54, Color(0xFF2CA67E)),
  sounds(DeepFocusAssets.bannerSounds, 2120, 677, 40, Color(0xFF1C8AB8));

  const _BannerArt(this.asset, this.width, this.height, this.textFlex, this.tone);

  /// Corner radius of the artwork in source pixels.
  static const double cornerPx = 150;

  final String asset;
  final int width;
  final int height;
  final int textFlex;

  /// The scrim colour behind the white text.
  final Color tone;
}

/// Shared card frame for every picture banner: exact art ratio, corner radius
/// scaled from the source pixels, a soft teal shadow and the tap ripple.
class _BannerFrame extends StatelessWidget {
  const _BannerFrame({
    required this.aspectRatio,
    required this.cornerFraction,
    required this.onTap,
    required this.child,
  });

  final double aspectRatio;

  /// Corner radius as a fraction of the card width.
  final double cornerFraction;
  final VoidCallback onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: aspectRatio,
      child: LayoutBuilder(
        builder: (context, box) {
          final radius = BorderRadius.circular(box.maxWidth * cornerFraction);
          return DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: radius,
              boxShadow: const [
                BoxShadow(color: Color(0x240D7A7E), blurRadius: 16, offset: Offset(0, 6)),
              ],
            ),
            child: ClipRRect(
              borderRadius: radius,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  child,
                  Material(
                    type: MaterialType.transparency,
                    child: InkWell(borderRadius: radius, onTap: onTap),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

const _textShadow = [Shadow(color: Color(0x40000000), blurRadius: 3, offset: Offset(0, 1))];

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
    final ltr = Directionality.of(context) == TextDirection.ltr;
    final image = Image.asset(
      art.asset,
      filterQuality: FilterQuality.high,
      isAntiAlias: true,
      fit: BoxFit.fill, // the card ratio equals the art ratio: never distorts
      excludeFromSemantics: true,
      errorBuilder: (_, _, _) => const SizedBox.shrink(),
    );
    return Semantics(
      button: true,
      label: '$title, $subtitle',
      excludeSemantics: true,
      child: _BannerFrame(
        aspectRatio: art.width / art.height,
        cornerFraction: _BannerArt.cornerPx / art.width,
        onTap: onTap,
        child: Stack(
          fit: StackFit.expand,
          children: [
            ltr ? Transform.flip(flipX: true, child: image) : image,
            // Soft tone scrim on the text side only, fading out before the art.
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: AlignmentDirectional.centerStart,
                  end: AlignmentDirectional.centerEnd,
                  colors: [
                    art.tone.withValues(alpha: 0.88),
                    art.tone.withValues(alpha: 0.6),
                    art.tone.withValues(alpha: 0),
                  ],
                  stops: [0, (art.textFlex + 4) / 100, (art.textFlex + 16) / 100],
                ),
              ),
            ),
            IgnorePointer(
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
                                    color: Colors.white,
                                    fontWeight: FontWeight.w700,
                                    shadows: _textShadow,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  subtitle,
                                  maxLines: 3,
                                  overflow: TextOverflow.ellipsis,
                                  style: context.text.bodySmall?.copyWith(
                                    color: Colors.white.withValues(alpha: 0.95),
                                    shadows: _textShadow,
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
          ],
        ),
      ),
    );
  }
}
