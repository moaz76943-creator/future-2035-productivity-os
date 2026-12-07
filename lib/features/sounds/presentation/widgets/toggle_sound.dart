import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/localization/app_format.dart';
import '../../../../shared/widgets/dialogs.dart';
import '../../application/sounds_controller.dart';
import '../../domain/nature_sound.dart';
import 'sound_tile.dart';

/// Adds or removes [sound] from the shared mix (the Sounds screen and the Focus
/// screen use this one controller, so both always show the same mix).
Future<void> toggleNatureSound(BuildContext context, WidgetRef ref, NatureSound sound) async {
  final l10n = context.l10n;
  final ok = await ref.read(soundsControllerProvider.notifier).toggle(sound, soundLabels(l10n));
  if (!ok && context.mounted) showMessage(context, l10n.soundsMixFull(maxSoundsInMix));
}
