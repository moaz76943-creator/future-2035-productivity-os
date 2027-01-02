part of '../dashboard_screen.dart';

/// Home banner "quick focus session": plant photo, Pomodoro 25 min (the whole banner is the tap target).
class _QuickFocusBanner extends StatelessWidget {
  const _QuickFocusBanner();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final subtitle = '${l10n.focusModePomodoro} · ${l10n.focusMinutesLabel(25)}';
    // The plant sits on the left of the art; mirror only the picture in LTR so
    // the text (start side) always lands on the clean teal side.
    final ltr = Directionality.of(context) == TextDirection.ltr;
    final image = Image.asset(
      DeepFocusAssets.quickFocusPlant,
      filterQuality: FilterQuality.high,
      isAntiAlias: true,
      fit: BoxFit.fill, // the card ratio equals the art ratio: never distorts
      excludeFromSemantics: true,
      errorBuilder: (_, _, _) => const SizedBox.shrink(),
    );
    // Same inset, gap and width cap as the quick-action tiles and the banners below.
    return Padding(
      padding: const EdgeInsets.fromLTRB(Space.md, Space.sm, Space.md, 0),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: Semantics(
            button: true,
            label: '${l10n.quickStartFocus}, $subtitle',
            excludeSemantics: true,
            child: _BannerFrame(
              aspectRatio: 2163 / 691,
              cornerFraction: 140 / 2163,
              onTap: () => context.push(Routes.focus),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  ltr ? Transform.flip(flipX: true, child: image) : image,
                  // Soft teal scrim on the text side only, fading out before the plant.
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: AlignmentDirectional.centerEnd,
                        end: AlignmentDirectional.centerStart,
                        colors: [Color(0x00062E30), Color(0x33062E30), Color(0x55062E30)],
                        stops: [0.0, 0.5, 1.0],
                      ),
                    ),
                  ),
                  IgnorePointer(
                    child: Padding(
                      padding: const EdgeInsetsDirectional.symmetric(horizontal: Space.md),
                      child: Row(
                        children: [
                          Expanded(
                            flex: 56,
                            // Shrinks (never clips) when a large font would not
                            // fit the fixed-ratio art, as the banners below do:
                            // at 320px with doubled Arabic text this column
                            // overflowed the 92px card by 4px.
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
                                        l10n.quickStartFocus,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: context.text.titleLarge?.copyWith(
                                          color: Colors.white,
                                        ),
                                      ),
                                      Text(
                                        subtitle,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: context.text.labelLarge?.copyWith(
                                          color: Colors.white.withValues(alpha: 0.92),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const Spacer(flex: 44),
                        ],
                      ),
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
