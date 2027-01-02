import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:future_os/core/providers/core_providers.dart';
import 'package:future_os/features/focus/application/focus_controller.dart';
import 'package:future_os/features/focus/domain/focus_timer_state.dart';
import 'package:future_os/features/notifications/application/notification_providers.dart';
import 'package:future_os/features/settings/application/settings_providers.dart';
import 'package:future_os/features/settings/data/settings_repository.dart';
import 'package:future_os/features/sounds/application/focus_sounds_link.dart';
import 'package:future_os/features/sounds/application/sound_presets.dart';
import 'package:future_os/features/sounds/application/sounds_controller.dart';
import 'package:future_os/features/sounds/data/soundscape_platform.dart';
import 'package:future_os/features/sounds/domain/nature_sound.dart';
import 'package:future_os/features/sounds/domain/sound_preset.dart';

import '../../helpers.dart';
import '../notifications/fake_notification_service.dart';

void main() {
  late TestEnv env;
  late MemorySoundscape engine;

  setUp(() {
    env = TestEnv();
    engine = MemorySoundscape();
  });
  tearDown(() async {
    await engine.close();
    await env.dispose();
  });

  Future<ProviderContainer> launch({bool focusSounds = true}) async {
    final c = ProviderContainer(
      overrides: [
        databaseProvider.overrideWithValue(env.db),
        clockProvider.overrideWithValue(env.clock),
        notificationServiceProvider.overrideWithValue(FakeNotificationService()),
        initialSettingsProvider.overrideWithValue(AppSettings(focusSounds: focusSounds)),
        soundscapePlatformProvider.overrideWithValue(engine),
      ],
    );
    c.read(focusSoundsLinkProvider);
    c.read(soundsControllerProvider);
    await c.read(focusControllerProvider.notifier).restored;
    await Future<void>.delayed(Duration.zero);
    return c;
  }

  test('the mix plays with a focus session and pauses when it stops', () async {
    final c = await launch();
    await engine.setVolume(NatureSound.rain, 0.6);
    await Future<void>.delayed(Duration.zero);
    await c.read(focusControllerProvider.notifier).start(mode: FocusMode.pomodoro);
    await Future<void>.delayed(const Duration(milliseconds: 10));
    expect((await engine.state()).playing, isTrue);
    await c.read(focusControllerProvider.notifier).pause();
    await Future<void>.delayed(const Duration(milliseconds: 10));
    expect((await engine.state()).playing, isFalse);
    c.dispose();
  });

  test('off by default; sounds the user started are never paused by the link', () async {
    final c = await launch(focusSounds: false);
    await engine.setVolume(NatureSound.ocean, 0.6);
    await c.read(focusControllerProvider.notifier).start(mode: FocusMode.pomodoro);
    await Future<void>.delayed(const Duration(milliseconds: 10));
    expect((await engine.state()).playing, isFalse, reason: 'switch is off');

    await c.read(settingsProvider.notifier).update((s) => s.copyWith(focusSounds: true));
    await engine.play(const {}); // the user plays it themselves
    await c.read(focusControllerProvider.notifier).pause();
    await Future<void>.delayed(const Duration(milliseconds: 10));
    expect((await engine.state()).playing, isTrue);
    c.dispose();
  });

  test('saved mixes: save, apply replaces the mix, delete', () async {
    final c = await launch(focusSounds: false);
    final sounds = c.read(soundsControllerProvider.notifier);
    await sounds.toggle(NatureSound.rain, const {});
    await sounds.toggle(NatureSound.fire, const {});
    final presets = c.read(soundPresetsProvider.notifier);
    expect(await presets.saveCurrent('Cozy'), isTrue);
    await sounds.stop();
    await sounds.toggle(NatureSound.night, const {});
    await presets.apply(c.read(soundPresetsProvider).single, const {});
    expect((await engine.state()).volumes.keys.toSet(), {NatureSound.rain, NatureSound.fire});
    await presets.delete(c.read(soundPresetsProvider).single);
    expect(c.read(soundPresetsProvider), isEmpty);
    c.dispose();
  });

  test('undo puts a deleted mix back in place, duplicates and cap guarded', () async {
    final c = await launch(focusSounds: false);
    final sounds = c.read(soundsControllerProvider.notifier);
    final presets = c.read(soundPresetsProvider.notifier);
    await sounds.toggle(NatureSound.rain, const {});
    expect(await presets.saveCurrent('Rain'), isTrue);
    await sounds.toggle(NatureSound.fire, const {});
    expect(await presets.saveCurrent('RainFire'), isTrue);
    // Newest first: [RainFire, Rain].
    final rain = c.read(soundPresetsProvider).last;
    await presets.delete(rain);
    expect([for (final p in c.read(soundPresetsProvider)) p.name], ['RainFire']);

    await presets.restore(rain, index: 1);
    expect([for (final p in c.read(soundPresetsProvider)) p.name], ['RainFire', 'Rain']);

    // Restoring a mix that exists again changes nothing, and a stale index
    // is clamped instead of throwing.
    await presets.restore(rain, index: 9);
    await presets.delete(c.read(soundPresetsProvider).first);
    await presets.restore(const SoundPreset('RainFire', {NatureSound.fire: 0.5}), index: 9);
    expect([for (final p in c.read(soundPresetsProvider)) p.name], ['Rain', 'RainFire']);
    c.dispose();
  });

  test('restore past the cap is a no-op, negative index clamps to front', () async {
    final c = await launch(focusSounds: false);
    final presets = c.read(soundPresetsProvider.notifier);
    for (var i = 0; i < SoundPreset.maxPresets; i++) {
      await presets.restore(SoundPreset('Mix$i', const {NatureSound.rain: 0.5}), index: i);
    }
    expect(c.read(soundPresetsProvider), hasLength(SoundPreset.maxPresets));

    // A ninth, brand-new name cannot be restored past the cap: it would
    // silently vanish on the next load, so restore must refuse it.
    await presets.restore(const SoundPreset('Ninth', {NatureSound.fire: 0.5}), index: 0);
    expect(c.read(soundPresetsProvider), hasLength(SoundPreset.maxPresets));
    expect(c.read(soundPresetsProvider).any((p) => p.name == 'Ninth'), isFalse);

    await presets.delete(c.read(soundPresetsProvider).first);
    await presets.restore(const SoundPreset('Ninth', {NatureSound.fire: 0.5}), index: -1);
    expect(c.read(soundPresetsProvider).first.name, 'Ninth');
    c.dispose();
  });
}
