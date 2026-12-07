import 'package:flutter_test/flutter_test.dart';
import 'package:future_os/features/focus/presentation/focus_screen.dart';
import 'package:future_os/features/notifications/application/notification_providers.dart';
import 'package:future_os/features/sounds/application/sounds_controller.dart';
import 'package:future_os/features/sounds/data/soundscape_platform.dart';
import 'package:future_os/features/sounds/domain/nature_sound.dart';
import 'package:future_os/features/sounds/presentation/sounds_screen.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers.dart';
import '../../unit/notifications/fake_notification_service.dart';
import '../widget_helpers.dart';

void main() {
  test('the thunderstorm closes the nature sounds', () {
    final nature = NatureSound.values.where((s) => s.group == SoundGroup.nature).toList();
    expect(nature.last, NatureSound.storm);
    expect(nature.first, NatureSound.rain);
  });

  testWidgets('the mixer shows every sound\'s percentage; a saved mix lists them', (tester) async {
    final env = TestEnv();
    final engine = MemorySoundscape();
    addTearDown(engine.close);
    await pumpScreen(
      tester,
      const SoundsScreen(),
      env: env,
      overrides: [soundscapePlatformProvider.overrideWithValue(engine)],
    );
    await settle(tester);
    await tester.tap(find.byKey(const Key('sound_rain')));
    await settle(tester);

    // Star button next to the switch saves the current mix as a favourite.
    await tester.ensureVisible(find.byKey(const Key('soundsSaveFavourite')));
    await tester.tap(find.byKey(const Key('soundsSaveFavourite')));
    await settle(tester);
    await tester.enterText(find.byKey(const Key('presetName')), 'Study');
    await tester.tap(find.byKey(const Key('presetSave')));
    await settle(tester);
    expect(find.byKey(const Key('preset_0')), findsOneWidget);
    expect(find.text('Study'), findsOneWidget);
    expect(find.text('Rain 70%'), findsOneWidget);

    await tester.tap(find.byKey(const Key('soundsMixer')));
    await settle(tester);
    expect(tester.widget<Text>(find.byKey(const Key('soundPercent_rain'))).data, '70%');
    await closeEnv(tester, env);
  });

  testWidgets('the Focus screen offers the same sections: own audio file and vertical sounds', (
    tester,
  ) async {
    final env = TestEnv();
    final engine = MemorySoundscape();
    addTearDown(engine.close);
    await pumpScreen(
      tester,
      const FocusScreen(),
      env: env,
      overrides: [
        soundscapePlatformProvider.overrideWithValue(engine),
        notificationServiceProvider.overrideWithValue(FakeNotificationService()),
      ],
    );
    await settle(tester);
    await tester.scrollUntilVisible(find.byKey(const Key('soundsMusicPick')), 300);
    expect(find.byKey(const Key('soundsMusicPick')), findsOneWidget);
    await tester.scrollUntilVisible(find.byKey(const Key('focusSound_storm')), 300);
    expect(find.byKey(const Key('focusSound_storm')), findsOneWidget);
    // No sideways list of sounds any more.
    expect(
      find.byWidgetPredicate((w) => w is ListView && w.scrollDirection == Axis.horizontal),
      findsNothing,
    );
    await closeEnv(tester, env);
  });
}
