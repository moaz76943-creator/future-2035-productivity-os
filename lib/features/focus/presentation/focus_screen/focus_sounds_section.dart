part of '../focus_screen.dart';

/// Bottom of the Focus screen: the timer-end sound and the nature sounds to
/// pick and mix without leaving the timer. The "Sounds" button at the top
/// still opens the full Sounds screen; both edit the same settings and mix.
class _FocusSoundsSection extends StatelessWidget {
  const _FocusSoundsSection();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.only(top: Space.sm, bottom: Space.md),
      child: Column(
        key: const Key('focusSoundsSection'),
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(Icons.graphic_eq_rounded, size: 20, color: context.lux.ink2),
              const SizedBox(width: Space.xs),
              Expanded(child: Text(l10n.soundsTitle, style: context.text.titleMedium)),
            ],
          ),
          const SizedBox(height: Space.sm),
          const EndToneStrip(),
          const SizedBox(height: Space.md),
          const NatureSoundsPanel(),
        ],
      ),
    );
  }
}
