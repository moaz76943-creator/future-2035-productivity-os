import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/localization/app_format.dart';
import '../../../core/design_system/components/app_sheet.dart';
import '../../../core/speech/tts_service.dart';
import '../../../shared/widgets/dialogs.dart';
import '../../flashcards/presentation/widgets/language_picker.dart';
import '../application/reading_player.dart';
import '../application/reading_providers.dart';
import '../domain/reading_prefs.dart';

Future<void> showPracticeSheet(BuildContext context) => showAppSheet<void>(
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
  builder: (_) => const _PracticeSheet(),
);

/// Repeat, shadowing pause, speed ramp, voice, language and display helpers.
class _PracticeSheet extends ConsumerWidget {
  const _PracticeSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final prefs = ref.watch(readingPrefsProvider);
    final state = ref.watch(readingPlayerProvider);
    final ctl = ref.read(readingPrefsProvider.notifier);
    final fmt = context.fmt;
    String gap(int ms) => ms == autoPause
        ? l10n.readingAuto
        : (ms == 0 ? l10n.soundsSleepOff : l10n.speechSeconds(fmt.number(ms ~/ 1000)));

    Widget choices<T>(List<T> values, T current, String Function(T) label, ValueChanged<T> pick) => Wrap(
      spacing: 8,
      runSpacing: 4,
      children: [
        for (final v in values)
          ChoiceChip(label: Text(label(v)), selected: v == current, onSelected: (_) => pick(v)),
      ],
    );

    return ListView(
      shrinkWrap: true,
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
      children: [
        Text(l10n.readingPracticeTitle, style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 12),
        LanguageButton(
          label: l10n.settingsLanguage,
          value: state.language,
          appLanguage: context.language.tag,
          onChanged: (tag) => unawaited(
            ref.read(readingPlayerProvider.notifier).setLanguage(tag.isEmpty ? context.language.tag : tag),
          ),
        ),
        const SizedBox(height: 12),
        _VoiceRow(language: state.language),
        const SizedBox(height: 16),
        Text(l10n.speechRepeat, style: Theme.of(context).textTheme.titleSmall),
        choices<int>(repeatChoices, prefs.repeat, (v) => '${fmt.number(v)}x', (v) => ctl.set(prefs.copyWith(repeat: v))),
        Row(
          children: [
            Expanded(
              child: Slider(
                value: prefs.repeat.clamp(1, 20).toDouble(),
                min: 1,
                max: 20,
                divisions: 19,
                label: '${prefs.repeat}x',
                onChanged: (v) => ctl.set(prefs.copyWith(repeat: v.round())),
              ),
            ),
            SizedBox(width: 40, child: Text('${fmt.number(prefs.repeat)}x', textAlign: TextAlign.center)),
          ],
        ),
        const SizedBox(height: 8),
        Text(l10n.speechPause, style: Theme.of(context).textTheme.titleSmall),
        choices<int>(pauseChoices, prefs.pauseMs, gap, (v) => ctl.set(prefs.copyWith(pauseMs: v))),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(l10n.readingRamp),
          subtitle: Text(
            speedRamp
                .map((r) => '${fmt.number((prefs.rate * r).clamp(0.4, 2.0), decimals: 2)}x')
                .join(' → '),
          ),
          value: prefs.ramp,
          onChanged: prefs.repeat > 1 ? (v) => ctl.set(prefs.copyWith(ramp: v)) : null,
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(l10n.readingAutoScroll),
          value: prefs.autoScroll,
          onChanged: (v) => ctl.set(prefs.copyWith(autoScroll: v)),
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(l10n.readingFocusDim),
          value: ref.watch(readingStyleProvider).focusDim,
          onChanged: (v) => ref.read(readingStyleProvider.notifier).set(ref.read(readingStyleProvider).copyWith(focusDim: v)),
        ),
      ],
    );
  }
}

/// Voices of the phone for the text language, with the missing-data hint.
class _VoiceRow extends ConsumerWidget {
  const _VoiceRow({required this.language});
  final String language;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final prefs = ref.watch(readingPrefsProvider);
    final voices = ref.watch(_voicesProvider(language));
    return voices.when(
      loading: () => const LinearProgressIndicator(),
      error: (_, _) => const SizedBox.shrink(),
      data: (list) {
        final current = list.any((v) => v.name == prefs.voice) ? prefs.voice : '';
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (list.isEmpty)
              Row(
                children: [
                  Expanded(child: Text(l10n.speechVoiceMissing)),
                  TextButton(
                    onPressed: () async {
                      final ok = await ref.read(ttsServiceProvider).openSettings();
                      if (!ok && context.mounted) showMessage(context, l10n.speechSettingsFailed);
                    },
                    child: Text(l10n.speechGetVoices),
                  ),
                ],
              )
            else
              DropdownButtonFormField<String>(
                initialValue: current,
                isExpanded: true,
                decoration: InputDecoration(labelText: l10n.speechVoice),
                items: [
                  DropdownMenuItem(value: '', child: Text(l10n.speechVoiceDefault)),
                  for (final v in list)
                    DropdownMenuItem(
                      value: v.name,
                      enabled: !v.notInstalled,
                      child: Text(
                        '${v.name}${v.network ? ' · ${l10n.speechVoiceOnline}' : ''}',
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                ],
                onChanged: (v) => ref.read(readingPrefsProvider.notifier).set(prefs.copyWith(voice: v ?? '')),
              ),
          ],
        );
      },
    );
  }
}

final _voicesProvider = FutureProvider.autoDispose.family<List<TtsVoice>, String>((ref, tag) async {
  final code = ReadingPlayer.languageCodeOf(tag);
  final all = await ref.read(ttsServiceProvider).voices();
  return [for (final v in all) if (v.language == code) v];
});
