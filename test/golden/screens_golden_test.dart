@Tags(['golden'])
library;

import 'dart:async';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:future_os/app/localization/app_locales.dart';
import 'package:future_os/app/routing/app_router.dart';
import 'package:future_os/app/routing/routes.dart';
import 'package:future_os/core/design_system/app_theme.dart';
import 'package:future_os/core/providers/core_providers.dart';
import 'package:future_os/core/security/secret_store.dart';
import 'package:future_os/features/flashcards/data/flashcards_repository.dart';
import 'package:future_os/features/flashcards/domain/card_extras.dart';
import 'package:future_os/features/flashcards/domain/card_game.dart';
import 'package:future_os/features/flashcards/presentation/card_game_screen.dart';
import 'package:future_os/features/settings/application/settings_providers.dart';
import 'package:future_os/features/settings/data/settings_repository.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers.dart';
import '../widget/widget_helpers.dart';
import 'tolerant_comparator.dart';

/// Screenshot (golden) tests of the main tabs. Off by default (pixel output depends on the
/// platform): run with `--dart-define=GOLDEN=1 --dart-define=TAG=ar`; add `--update-goldens`
/// to (re)create the reference images. CI does both through `.github/workflows/df-goldens.yml`.
void main() {
  final base = goldenFileComparator;
  if (base is LocalFileComparator) {
    goldenFileComparator = TolerantComparator(base.basedir.resolve('screens_golden_test.dart'));
  }
  testWidgets('golden main tabs', skip: !const bool.fromEnvironment('GOLDEN'), timeout: const Timeout(Duration(minutes: 5)), (
    tester,
  ) async {
    await tester.runAsync(() async {
      Future<void> family(String n, String a) async =>
          (FontLoader(n)..addFont(rootBundle.load(a))).load();
      await family('Manrope', 'assets/fonts/Manrope.ttf');
      await family('ReadexPro', 'assets/fonts/ReadexPro.ttf');
      // The Flutter SDK's icon font, wherever the SDK lives (here or on CI).
      final exe = Platform.resolvedExecutable;
      final cache = exe.substring(0, exe.indexOf('bin/cache') + 'bin/cache'.length);
      final icons = File('$cache/artifacts/material_fonts/MaterialIcons-Regular.otf');
      await (FontLoader(
        'MaterialIcons',
      )..addFont(Future.value(ByteData.sublistView(icons.readAsBytesSync())))).load();
    });
    await initializeDateFormatting();
    const tag = String.fromEnvironment('TAG', defaultValue: 'ar');
    final env = TestEnv();
    await tester.runAsync(() => env.db.writeValue('whatsNew.seen', '999'));
    // The deck of the game screens is written BEFORE the app starts: writing while the
    // app's live queries run under fake time could hang this test.
    late String deck;
    await tester.runAsync(() async {
      final repo = FlashcardsRepository(env.db, env.clock);
      deck = await repo.createDeck('Words', color: 0xFF6C4CFF);
      for (final (w, m, ex) in [
        ('water', 'ماء', 'I drink water every day.'),
        ('bread', 'خبز', 'We bake bread at home.'),
        ('milk', 'حليب', 'She likes cold milk.'),
        ('tea', 'شاي', 'He makes hot tea.'),
      ]) {
        await repo.addCard(
          deck,
          w,
          m,
          extras: const CardExtras().copyWith(CardField.example, ex),
        );
      }
    });
    tester.view.physicalSize = const Size(412, 915) * 2;
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    final locale = AppLocales.byTag(tag)!.locale;
    late GoRouter router;
    final key = GlobalKey();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(env.db),
          // Seeded shuffles: the game screens look the same on every run.
          gameRandomProvider.overrideWithValue(math.Random(7)),
          clockProvider.overrideWithValue(env.clock),
          secretStoreProvider.overrideWithValue(MemorySecretStore()),
          initialSettingsProvider.overrideWithValue(
            const AppSettings(onboardingDone: true, localeTag: tag),
          ),
        ],
        child: RepaintBoundary(
          key: key,
          child: Consumer(
            builder: (context, ref, _) {
              router = ref.watch(routerProvider);
              return MaterialApp.router(
                debugShowCheckedModeBanner: false,
                locale: locale,
                supportedLocales: AppLocales.locales,
                localizationsDelegates: AppLocales.delegates,
                theme: AppTheme.build(brightness: Brightness.light, locale: locale),
                routerConfig: router,
              );
            },
          ),
        ),
      ),
    );
    await settle(tester);
    for (final (name, path) in [
      ('home', Routes.home),
      ('tasks', Routes.tasks),
      ('focus', Routes.focus),
      ('calendar', Routes.calendar),
      ('spaces', Routes.spaces),
    ]) {
      // ignore: avoid_print
      print('golden step: tab $name');
      router.go(path);
      for (var i = 0; i < 3; i++) {
        await settle(tester);
      }
      await expectLater(find.byKey(key), matchesGoldenFile('goldens/$tag/$name.png'));
      // ignore: avoid_print
      print('golden step: tab $name saved');
    }
    for (final kind in [GameKind.match, GameKind.drill, GameKind.type, GameKind.sentence]) {
      // ignore: avoid_print
      print('golden step: game ${kind.name}');
      unawaited(router.push(Routes.cardGame(deck, kind.name)));
      for (var i = 0; i < 3; i++) {
        await settle(tester);
      }
      await expectLater(find.byKey(key), matchesGoldenFile('goldens/$tag/game_${kind.name}.png'));
      router.pop();
      await settle(tester);
    }
    // ignore: avoid_print
    print('golden step: done');
    await closeEnv(tester, env);
  });
}
