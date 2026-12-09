import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/localization/app_format.dart';
import '../../../core/design_system/components/app_sheet.dart';
import '../../sounds/application/sounds_controller.dart';
import '../../sounds/domain/nature_sound.dart';
import '../../sounds/presentation/widgets/sound_tile.dart' show soundLabels, soundName;
import '../application/reading_providers.dart';

Future<void> showAmbientSheet(BuildContext context) => showAppSheet<void>(
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
  builder: (_) => const _AmbientSheet(),
);

/// Nature sounds next to the reading: switch sounds on and off, set their
/// level and the voice level, and let them quiet down while words are spoken.
/// The sounds run in their own engine, so nothing here stops the voice.
class _AmbientSheet extends ConsumerWidget {
  const _AmbientSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final mix = ref.watch(soundsControllerProvider);
    final sounds = ref.read(soundsControllerProvider.notifier);
    final prefs = ref.watch(readingPrefsProvider);
    final ctl = ref.read(readingPrefsProvider.notifier);

    return ListView(
      shrinkWrap: true,
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
      children: [
        Row(
          children: [
            Expanded(child: Text(l10n.soundsChannel, style: Theme.of(context).textTheme.titleLarge)),
            IconButton.filledTonal(
              tooltip: mix.playing ? l10n.actionPause : l10n.soundsPlay,
              onPressed: mix.isSilent ? null : () => sounds.playPause(soundLabels(l10n)),
              icon: Icon(mix.playing ? Icons.pause_rounded : Icons.play_arrow_rounded),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: [
            for (final s in NatureSound.values)
              FilterChip(
                label: Text(soundName(l10n, s)),
                selected: mix.contains(s),
                onSelected: (_) => sounds.toggle(s, soundLabels(l10n)),
              ),
          ],
        ),
        const SizedBox(height: 12),
        _Level(
          label: l10n.soundsChannel,
          value: prefs.natureVolume,
          onChanged: (v) => ctl.set(prefs.copyWith(natureVolume: v)),
        ),
        _Level(
          label: l10n.speechVoice,
          value: prefs.readingVolume,
          onChanged: (v) => ctl.set(prefs.copyWith(readingVolume: v)),
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(l10n.readingDuck),
          value: prefs.duck,
          onChanged: (v) => ctl.set(prefs.copyWith(duck: v)),
        ),
      ],
    );
  }
}

class _Level extends StatelessWidget {
  const _Level({required this.label, required this.value, required this.onChanged});
  final String label;
  final double value;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      SizedBox(width: 96, child: Text(label, maxLines: 2, overflow: TextOverflow.ellipsis)),
      Expanded(child: Slider(value: value.clamp(0.0, 1.0), onChanged: onChanged)),
      SizedBox(width: 44, child: Text(context.fmt.percent(value), textAlign: TextAlign.end)),
    ],
  );
}
