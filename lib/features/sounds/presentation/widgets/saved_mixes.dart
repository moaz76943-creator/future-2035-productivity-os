import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/localization/app_format.dart';
import '../../../../core/design_system/app_theme.dart';
import '../../../../core/design_system/tokens.dart';
import '../../application/sound_presets.dart';
import '../../domain/sound_preset.dart';
import 'sound_tile.dart';

/// The favourite mixes: one card each with its star, its name and what is in it with
/// every sound's percentage. Tap to play it, the bin to delete it.
class SavedMixes extends ConsumerWidget {
  const SavedMixes({super.key, required this.presets, required this.onDelete});

  final List<SoundPreset> presets;
  final ValueChanged<SoundPreset> onDelete;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final lux = context.lux;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Icon(Icons.star_rounded, size: 20, color: ModuleHue.sounds.a),
            const SizedBox(width: Space.xs),
            Expanded(
              child: Text(
                l10n.soundsSavedMixes,
                style: context.text.titleSmall?.copyWith(color: lux.ink2),
              ),
            ),
          ],
        ),
        const SizedBox(height: Space.xs),
        for (final (i, p) in presets.indexed)
          Padding(
            padding: const EdgeInsets.only(bottom: Space.xs),
            child: Material(
              color: lux.surface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(Radii.md),
                side: BorderSide(color: lux.hairline),
              ),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                key: Key('preset_$i'),
                onTap: () => ref.read(soundPresetsProvider.notifier).apply(p, soundLabels(l10n)),
                child: Padding(
                  padding: const EdgeInsetsDirectional.only(start: Space.md),
                  child: Row(
                    children: [
                      Icon(Icons.star_rounded, color: ModuleHue.sounds.a),
                      const SizedBox(width: Space.sm),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: Space.sm),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                p.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: context.text.titleSmall,
                              ),
                              Text(
                                [
                                  for (final e in p.volumes.entries)
                                    '${soundName(l10n, e.key)} ${context.fmt.percent(e.value)}',
                                ].join(' · '),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: context.text.bodySmall?.copyWith(color: lux.ink2),
                              ),
                            ],
                          ),
                        ),
                      ),
                      IconButton(
                        key: Key('presetDelete_$i'),
                        tooltip: l10n.actionDelete,
                        icon: const Icon(Icons.delete_outline_rounded),
                        onPressed: () => onDelete(p),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
