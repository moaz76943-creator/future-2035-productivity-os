part of '../focus_screen.dart';

/// Solid colours offered behind the timer: calm mid tones (never dark). Each one keeps a contrast
/// of at least 4.5 : 1 with the white clock, so the timer stays crisp on every colour.
const focusBgColors = <int>[
  0xFF2A845E, // green
  0xFF237E85, // teal
  0xFF3477B2, // sky
  0xFF5B6DC8, // indigo
  0xFF8B60C3, // violet
  0xFFBF4A7D, // rose
  0xFFC64D2F, // coral
  0xFF9C691C, // honey
  0xFF508137, // moss
  0xFF447A8D, // mist
];

/// Nature sounds whose photo may be the timer background. Thunder (storm) is left out on purpose.
const focusBgScenes = [
  NatureSound.night,
  NatureSound.rain,
  NatureSound.forest,
  NatureSound.ocean,
  NatureSound.river,
  NatureSound.fire,
  NatureSound.forestrain,
];

/// What 'timerBg' stands for; anything unknown (an older or newer version) falls back to the
/// default picture, so a saved choice can never leave the timer empty.
sealed class FocusBg {
  const FocusBg();

  static FocusBg parse(String raw) {
    if (raw.length > 1 && raw.startsWith('c')) {
      final v = int.tryParse(raw.substring(1), radix: 16);
      if (v != null && focusBgColors.contains(v)) return ColorBg(Color(v));
    }
    if (raw.length > 1 && raw.startsWith('s')) {
      final s = NatureSound.byName(raw.substring(1));
      if (s != null && focusBgScenes.contains(s)) return SceneBg(s);
    }
    return const DefaultBg();
  }

  static String colorKey(int argb) => 'c${argb.toRadixString(16).toUpperCase()}';
  static String sceneKey(NatureSound s) => 's${s.name}';
}

class DefaultBg extends FocusBg {
  const DefaultBg();
}

class ColorBg extends FocusBg {
  const ColorBg(this.color);
  final Color color;
}

class SceneBg extends FocusBg {
  const SceneBg(this.sound);
  final NatureSound sound;
}

/// The picture or colour under the timer card, chosen in the picker.
class _TimerBackdrop extends ConsumerWidget {
  const _TimerBackdrop();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final raw = ref.watch(focusPrefsProvider.select((p) => p.value?.timerBg ?? 'default'));
    return switch (FocusBg.parse(raw)) {
      ColorBg(:final color) => DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: AlignmentDirectional.topStart,
            end: AlignmentDirectional.bottomEnd,
            colors: [Color.lerp(color, Colors.white, 0.08)!, color],
          ),
        ),
      ),
      SceneBg(:final sound) => SoundArt(sound: sound),
      DefaultBg() => Image.asset(
        DeepFocusAssets.focusFullscreenBg,
        filterQuality: FilterQuality.high,
        isAntiAlias: true,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) =>
            const CustomPaint(painter: LandscapePainter(mood: LandscapeMood.deep)),
      ),
    };
  }
}

/// Sheet to pick the timer background: the default picture, a solid colour or a nature photo.
class _TimerBgSheet extends ConsumerWidget {
  const _TimerBgSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final current = ref.watch(focusPrefsProvider.select((p) => p.value?.timerBg ?? 'default'));
    void pick(String key) => unawaited(
      ref.read(focusPrefsProvider.notifier).change((p) => p.copyWith(timerBg: key)),
    );
    Widget frame({
      required Key key,
      required String label,
      required bool selected,
      required VoidCallback onTap,
      required Widget child,
      bool round = false,
    }) {
      final shape = round ? BorderRadius.circular(Radii.pill) : BorderRadius.circular(Radii.md);
      return Semantics(
        button: true,
        selected: selected,
        label: label,
        child: InkWell(
          key: key,
          borderRadius: shape,
          onTap: onTap,
          child: Container(
            width: round ? 48 : 76,
            height: round ? 48 : 52,
            decoration: BoxDecoration(
              borderRadius: shape,
              border: Border.all(
                width: selected ? 3 : 1,
                color: selected ? ModuleHue.focus.a : context.lux.hairline,
              ),
            ),
            clipBehavior: Clip.antiAlias,
            child: ExcludeSemantics(child: child),
          ),
        ),
      );
    }

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsetsDirectional.fromSTEB(Space.page, 0, Space.page, Space.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.focusBackground, style: context.text.titleMedium),
            const SizedBox(height: Space.sm),
            Wrap(
              spacing: Space.xs,
              runSpacing: Space.xs,
              children: [
                frame(
                  key: const Key('timerBg_default'),
                  label: l10n.focusBgDefault,
                  selected: FocusBg.parse(current) is DefaultBg,
                  onTap: () => pick('default'),
                  child: Image.asset(DeepFocusAssets.focusFullscreenBg, fit: BoxFit.cover),
                ),
              ],
            ),
            const SizedBox(height: Space.md),
            Text(l10n.focusBgColors, style: context.text.labelLarge),
            const SizedBox(height: Space.xs),
            Wrap(
              spacing: Space.xs,
              runSpacing: Space.xs,
              children: [
                for (final c in focusBgColors)
                  frame(
                    key: Key('timerBg_color_${c.toRadixString(16)}'),
                    label: l10n.focusBgColors,
                    selected: current == FocusBg.colorKey(c),
                    onTap: () => pick(FocusBg.colorKey(c)),
                    round: true,
                    child: ColoredBox(color: Color(c)),
                  ),
              ],
            ),
            const SizedBox(height: Space.md),
            Text(l10n.soundsNature, style: context.text.labelLarge),
            const SizedBox(height: Space.xs),
            Wrap(
              spacing: Space.xs,
              runSpacing: Space.xs,
              children: [
                for (final s in focusBgScenes)
                  frame(
                    key: Key('timerBg_scene_${s.name}'),
                    label: l10n.soundsNature,
                    selected: current == FocusBg.sceneKey(s),
                    onTap: () => pick(FocusBg.sceneKey(s)),
                    child: SoundArt(sound: s),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
