import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/localization/app_format.dart';
import '../../../../core/design_system/components/states.dart';
import '../../../../core/design_system/tokens.dart';
import '../../../focus/presentation/focus_screen/end_tone_strip.dart';
import '../../application/sounds_controller.dart';
import '../../domain/nature_sound.dart';
import 'music_card.dart';
import 'toggle_sound.dart';
import 'presets_row.dart';
import 'sound_tile.dart';

/// Every sound control in one fixed order, used by the Sounds screen and by the
/// bottom of the Focus screen so they always look and behave the same:
/// timer-end sound, saved mixes, the person's own audio file, nature sounds,
/// then the noises. Both are vertical grids, never sideways rows.
List<Widget> soundsSections(
  BuildContext context,
  WidgetRef ref, {
  String keyPrefix = 'sound_',
  bool showHint = true,
}) {
  final l10n = context.l10n;
  final mix = ref.watch(soundsControllerProvider);

  Widget grid(SoundGroup group) => SliverPadding(
    padding: const EdgeInsets.symmetric(horizontal: Space.page),
    sliver: SliverGrid(
      gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 190,
        mainAxisExtent: 168 + MediaQuery.textScalerOf(context).scale(44),
        crossAxisSpacing: Space.sm,
        mainAxisSpacing: Space.md,
      ),
      delegate: SliverChildListDelegate([
        for (final s in NatureSound.values.where((s) => s.group == group))
          SoundTile(
            key: Key('$keyPrefix${s.name}'),
            sound: s,
            on: mix.contains(s),
            onTap: () => toggleNatureSound(context, ref, s),
          ),
      ]),
    ),
  );

  return [
    if (showHint && mix.isEmpty)
      SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(Space.page, 0, Space.page, Space.sm),
          child: Text(l10n.soundsHint, style: Theme.of(context).textTheme.bodySmall),
        ),
      ),
    const SliverPadding(
      padding: EdgeInsets.fromLTRB(Space.page, 0, Space.page, Space.md),
      sliver: SliverToBoxAdapter(child: EndToneStrip()),
    ),
    const SliverToBoxAdapter(child: SoundsExtras()),
    const SliverToBoxAdapter(child: MusicCard()),
    SliverToBoxAdapter(child: SectionHeader(title: l10n.soundsNature)),
    grid(SoundGroup.nature),
    SliverToBoxAdapter(child: SectionHeader(title: l10n.soundsNoise)),
    grid(SoundGroup.noise),
  ];
}
