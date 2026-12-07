import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/localization/app_format.dart';
import '../../../core/design_system/tokens.dart';
import '../../../shared/widgets/module_scaffold.dart';
import '../../engagement/presentation/engagement_share.dart';
import '../../engagement/presentation/share_action.dart';
import '../application/sounds_controller.dart';
import 'widgets/player_bar.dart';
import 'widgets/sounds_sections.dart';

/// Nature sounds: tap scenes to build a mix that keeps playing in the
/// background (notification controls, sleep timer).
class SoundsScreen extends ConsumerWidget {
  const SoundsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final mix = ref.watch(soundsControllerProvider);

    return ModuleScaffold(
      title: l10n.soundsTitle,
      hue: ModuleHue.sounds,
      actions: const [ShareAction(message: soundsShareText)],
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: mix.isSilent ? null : const SoundPlayerBar(),
      slivers: [...soundsSections(context, ref)],
    );
  }
}
