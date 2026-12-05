part of '../tasks_screen.dart';

/// Page backdrop: the tall light landscape (cover-fitted, anchored to the top,
/// never stretched). The dark theme keeps the plain aurora wash.
class _TasksScene extends StatelessWidget {
  const _TasksScene({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (context.lux.isDark) {
      return AuroraBackground(hue: ModuleHue.tasks, intensity: 0.6, child: child);
    }
    return Stack(
      fit: StackFit.expand,
      children: [
        const ColoredBox(color: DeepFocusVisuals.pearl),
        Image.asset(
          GlassArt.tasksBg.asset,
          fit: BoxFit.cover,
          alignment: Alignment.topCenter,
          filterQuality: FilterQuality.high,
          isAntiAlias: true,
          excludeFromSemantics: true,
          errorBuilder: (_, _, _) => const ColoredBox(color: DeepFocusVisuals.pearl),
        ),
        child,
      ],
    );
  }
}

/// White jasmine branch hanging from the top corner at the reading END (left in
/// Arabic, right in LTR). The picture has its branch on the left, so it is
/// flipped in LTR. Decorative: no touches, hidden from screen readers.
class _JasmineBranch extends StatelessWidget {
  const _JasmineBranch();

  @override
  Widget build(BuildContext context) {
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final width = math.min(MediaQuery.sizeOf(context).width * 0.56, 380.0);
    return IgnorePointer(
      child: ExcludeSemantics(
        child: Transform.flip(
          flipX: !rtl,
          child: GlassArtImage(GlassArt.tasksJasmine, width: width),
        ),
      ),
    );
  }
}
