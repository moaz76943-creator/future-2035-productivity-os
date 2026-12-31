import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/localization/app_format.dart';
import '../../../../core/design_system/tokens.dart';
import '../../../../shared/widgets/dialogs.dart';
import '../../../settings/application/settings_providers.dart';
import '../../application/sound_presets.dart';
import '../../application/sounds_controller.dart';
import '../../domain/sound_preset.dart';
import 'saved_mixes.dart';

/// "Play with focus" switch, a star button to save the current mix, and the saved
/// favourite mixes (tap to play, bin to delete).
class SoundsExtras extends ConsumerWidget {
  const SoundsExtras({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final presets = ref.watch(soundPresetsProvider);
    final mix = ref.watch(soundsControllerProvider);
    final withFocus = ref.watch(settingsProvider.select((s) => s.focusSounds));
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: Space.page),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SwitchListTile(
            key: const Key('soundsWithFocus'),
            contentPadding: EdgeInsets.zero,
            secondary: const Icon(Icons.timer_outlined),
            title: Text(l10n.soundsWithFocus),
            subtitle: Text(l10n.soundsWithFocusHint),
            value: withFocus,
            onChanged: (v) =>
                ref.read(settingsProvider.notifier).update((s) => s.copyWith(focusSounds: v)),
          ),
          if (!mix.isEmpty)
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton.icon(
                key: const Key('soundsSaveFavourite'),
                onPressed: () => saveMixDialog(context, ref),
                icon: const Icon(Icons.star_outline_rounded),
                label: Text(l10n.soundsSaveMix),
              ),
            ),
          if (presets.isNotEmpty) ...[
            SavedMixes(presets: presets, onDelete: (p) => _delete(context, ref, p)),
            const SizedBox(height: Space.sm),
          ],
        ],
      ),
    );
  }

  Future<void> _delete(BuildContext context, WidgetRef ref, SoundPreset p) async {
    final l10n = context.l10n;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        content: Text(l10n.soundsDeleteMix(p.name)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l10n.actionCancel)),
          FilledButton(
            key: const Key('presetDeleteConfirm'),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l10n.actionDelete),
          ),
        ],
      ),
    );
    if (ok != true) return;
    // Confirmed, but a named mix is still the user's work: offer undo in
    // place, like a deleted focus plan or reading text.
    final index = ref.read(soundPresetsProvider).indexWhere((e) => e.name == p.name);
    final notifier = ref.read(soundPresetsProvider.notifier);
    await notifier.delete(p);
    if (context.mounted) {
      showUndoSnack(
        context,
        p.name,
        onUndo: () => unawaited(notifier.restore(p, index: index)),
      );
    }
  }
}

/// Asks for a name and saves the current mix.
Future<void> saveMixDialog(BuildContext context, WidgetRef ref) async {
  final name = await showDialog<String>(context: context, builder: (_) => const _SaveMixDialog());
  if (name != null && name.trim().isNotEmpty) {
    await ref.read(soundPresetsProvider.notifier).saveCurrent(name);
  }
}

/// Owns its text controller, so closing the dialog never disposes it while the
/// exit animation is still reading it.
class _SaveMixDialog extends StatefulWidget {
  const _SaveMixDialog();

  @override
  State<_SaveMixDialog> createState() => _SaveMixDialogState();
}

class _SaveMixDialogState extends State<_SaveMixDialog> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AlertDialog(
      title: Text(l10n.soundsSaveMix),
      content: TextField(
        key: const Key('presetName'),
        controller: _controller,
        autofocus: true,
        maxLength: SoundPreset.maxName,
        decoration: InputDecoration(hintText: l10n.soundsMixNameHint),
        onSubmitted: (v) => Navigator.pop(context, v),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(l10n.actionCancel)),
        FilledButton(
          key: const Key('presetSave'),
          onPressed: () => Navigator.pop(context, _controller.text),
          child: Text(l10n.actionSave),
        ),
      ],
    );
  }
}
