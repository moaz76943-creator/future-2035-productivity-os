import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/localization/app_format.dart';
import '../../../../core/design_system/app_theme.dart';
import '../../../../core/design_system/tokens.dart';
import '../../../../shared/widgets/dialogs.dart';
import '../../application/sounds_controller.dart';
import '../../domain/nature_sound.dart';
import 'player_bar.dart';
import 'sound_tile.dart';

/// Adds or removes [sound] from the shared mix (the Sounds screen and the Focus
/// screen use this one controller, so both always show the same mix).
Future<void> toggleNatureSound(BuildContext context, WidgetRef ref, NatureSound sound) async {
  final l10n = context.l10n;
  final ok = await ref.read(soundsControllerProvider.notifier).toggle(sound, soundLabels(l10n));
  if (!ok && context.mounted) showMessage(context, l10n.soundsMixFull(maxSoundsInMix));
}

/// One group of sound tiles in a horizontal row: compact, for pages where the
/// sounds are one section among others (the bottom of the Focus screen).
class NatureSoundsRow extends ConsumerWidget {
  const NatureSoundsRow({super.key, required this.group, this.keyPrefix = 'focusSound_'});

  final SoundGroup group;

  /// Keeps the tiles' keys apart from the Sounds screen's grid.
  final String keyPrefix;

  static const _tileWidth = 132.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mix = ref.watch(soundsControllerProvider);
    final sounds = NatureSound.values.where((s) => s.group == group).toList();
    return SizedBox(
      height: 150 + MediaQuery.textScalerOf(context).scale(44),
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: sounds.length,
        separatorBuilder: (_, _) => const SizedBox(width: Space.sm),
        itemBuilder: (context, i) => SizedBox(
          width: _tileWidth,
          child: SoundTile(
            key: Key('$keyPrefix${sounds[i].name}'),
            sound: sounds[i],
            on: mix.contains(sounds[i]),
            onTap: () => toggleNatureSound(context, ref, sounds[i]),
          ),
        ),
      ),
    );
  }
}

/// Nature sounds to pick and mix right where they are needed, with the mix's
/// controls (volumes, play/pause, sleep timer) once something is chosen.
class NatureSoundsPanel extends ConsumerWidget {
  const NatureSoundsPanel({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final silent = ref.watch(soundsControllerProvider.select((m) => m.isSilent));
    final label = context.text.labelLarge?.copyWith(color: context.lux.ink2);
    return Column(
      key: const Key('focusNatureSounds'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l10n.soundsNature, style: label),
        const SizedBox(height: Space.xs),
        const NatureSoundsRow(group: SoundGroup.nature),
        const SizedBox(height: Space.sm),
        Text(l10n.soundsNoise, style: label),
        const SizedBox(height: Space.xs),
        const NatureSoundsRow(group: SoundGroup.noise),
        if (!silent) ...[
          const SizedBox(height: Space.md),
          const Center(child: SoundPlayerBar()),
        ],
      ],
    );
  }
}
