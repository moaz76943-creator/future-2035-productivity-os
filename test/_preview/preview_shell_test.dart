import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:future_os/app/localization/app_locales.dart';
import 'package:future_os/app/routing/app_router.dart';
import 'package:future_os/app/routing/routes.dart';
import 'package:future_os/core/design_system/app_theme.dart';
import 'package:future_os/core/providers/core_providers.dart';
import 'package:future_os/core/security/secret_store.dart';
import 'package:future_os/features/languages/application/learn_providers.dart';
import 'package:future_os/features/languages/data/content_store.dart';
import 'package:future_os/features/settings/application/settings_providers.dart';
import 'package:future_os/features/settings/data/settings_repository.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers.dart';
import '../widget/widget_helpers.dart';
import 'preview_seed.dart';

/// Writes `build/preview_<screen>.png` for design review (not a gate on
/// pixels, though an overflow still fails the job, which is the point).
///
/// Two states, because one of them cannot show the other. The main tabs
/// run on an empty database, which is what a new install looks like.
/// The seeded learner in `preview_seed.dart` covers the screens that
/// only exist once somebody is learning something: the today card on
/// the first screen, and a section with its six level chips. Both tests
/// live in this file because the screens job in `df-muse-ci.yml` names
/// this file, and a preview CI never runs is a preview nobody sees.
const _tag = String.fromEnvironment('TAG', defaultValue: 'ar');

Future<void> _fonts(WidgetTester tester) async {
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
}

/// Pumps the real app at phone size and hands back its router.
Future<GoRouter> _app(
  WidgetTester tester,
  TestEnv env,
  GlobalKey key, {
  List<Override> extra = const [],
}) async {
  await tester.runAsync(() => env.db.writeValue('whatsNew.seen', '999'));
  tester.view.physicalSize = const Size(412, 915) * 2;
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  final locale = AppLocales.byTag(_tag)!.locale;
  late GoRouter router;
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        databaseProvider.overrideWithValue(env.db),
        clockProvider.overrideWithValue(env.clock),
        secretStoreProvider.overrideWithValue(MemorySecretStore()),
        initialSettingsProvider.overrideWithValue(
          const AppSettings(onboardingDone: true, localeTag: _tag),
        ),
        ...extra,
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
  return router;
}

/// Real disk and isolate work (a content download, a gzip unpack) does
/// not finish inside fake time, so the seeded screens wait for the
/// widget they are about rather than for a guessed number of pumps.
Future<void> _until(WidgetTester tester, Finder target, {int count = 1}) async {
  for (var i = 0; i < 300 && target.evaluate().length < count; i++) {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
    await tester.pump(const Duration(milliseconds: 50));
  }
  for (var i = 0; i < 3; i++) {
    await settle(tester);
  }
}

Future<void> _shot(WidgetTester tester, GlobalKey key, String name) async {
  final ro = key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  await tester.runAsync(() async {
    final img = await ro.toImage(pixelRatio: 1.5);
    final bytes = await img.toByteData(format: ui.ImageByteFormat.png);
    File('build/preview_$name.png').writeAsBytesSync(bytes!.buffer.asUint8List());
  });
}

void main() {
  testWidgets('preview main tabs', (tester) async {
    await _fonts(tester);
    final env = TestEnv();
    final key = GlobalKey();
    final router = await _app(tester, env, key);
    for (final (name, path) in [
      ('home', Routes.home),
      ('tasks', Routes.tasks),
      ('focus', Routes.focus),
      ('calendar', Routes.calendar),
      ('spaces', Routes.spaces),
    ]) {
      router.go(path);
      for (var i = 0; i < 3; i++) {
        await settle(tester);
      }
      await _shot(tester, key, name);
    }
    await closeEnv(tester, env);
  });

  // Arabic and English: the learner is studying German with meanings in
  // the interface language, so a German interface would pair German
  // with itself and the word list would be empty on purpose. German and
  // Hindi keep their main-tab pictures above.
  testWidgets('preview today card and level chips', (tester) async {
    if (_tag != 'ar' && _tag != 'en') return;
    await _fonts(tester);
    final env = TestEnv();
    final dir = Directory.systemTemp.createTempSync('fos_preview_content');
    addTearDown(() => dir.deleteSync(recursive: true));
    late final ContentStore store;
    await tester.runAsync(() async {
      store = await seedPreviewContent(dir);
      await seedPreviewLearner(env, _tag);
    });
    final key = GlobalKey();
    final router = await _app(
      tester,
      env,
      key,
      extra: [contentStoreProvider.overrideWithValue(store)],
    );

    // The first screen, where the today card now sits under the header.
    router.go(Routes.home);
    final card = find.byKey(const Key('todayReturnCard'));
    await _until(tester, card);
    expect(card, findsOneWidget);
    // The card arrives before its lesson does, because the catalog is
    // still unpacking. Reviews, the lesson and the optional drill are
    // three steps, so the picture waits for all three.
    final steps = find.descendant(
      of: card,
      matching: find.byWidgetPredicate((w) => w is FilledButton || w is OutlinedButton),
    );
    await _until(tester, steps, count: 3);
    expect(steps, findsNWidgets(3), reason: 'due reviews, a lesson and a drill');
    await _shot(tester, key, 'home_today');

    // German words. The screen fetches the levels file itself, and
    // "all levels" is what the learner lands on.
    router.go(Routes.learnSection('de', 'words', back: _tag));
    await _until(tester, find.byKey(const Key('learnLevelsAll_words')));
    expect(find.byKey(const Key('learnLevelsAll_words')), findsOneWidget);
    for (var level = 1; level <= 6; level++) {
      expect(
        find.byKey(Key('learnLevels_words_$level')),
        findsOneWidget,
        reason: 'level $level has words on the phone, so it has a chip',
      );
    }
    await _shot(tester, key, 'words_levels');

    // The chips scroll sideways, so one picture cannot hold all seven at
    // phone width. The second one opens the library, which also shows
    // the hint line and the library's own words.
    await tester.ensureVisible(find.byKey(const Key('learnLevels_words_6')));
    await settle(tester);
    await tester.tap(find.byKey(const Key('learnLevels_words_6')));
    await _until(tester, find.byKey(const Key('learnWord_W04556')));
    expect(
      tester.widget<ChoiceChip>(find.byKey(const Key('learnLevels_words_6'))).selected,
      isTrue,
    );
    await _shot(tester, key, 'words_library');
    await closeEnv(tester, env);
  });
  // The card's other two faces. They existed in the widget from the
  // start — a rest day that reads as rest, a comeback dose with its
  // note — but no seeded state ever reached them, so no screenshot
  // ever showed whether they actually look kind.
  for (final (day, name, note) in [
    (PreviewDay.rest, 'home_rest', 'todayRestNote'),
    (PreviewDay.comeback, 'home_comeback', 'todayComebackNote'),
  ]) {
    testWidgets('preview $name', (tester) async {
      if (_tag != 'ar' && _tag != 'en') return;
      await _fonts(tester);
      final env = TestEnv();
      final dir = Directory.systemTemp.createTempSync('fos_preview_$name');
      addTearDown(() => dir.deleteSync(recursive: true));
      late final ContentStore store;
      await tester.runAsync(() async {
        store = await seedPreviewContent(dir);
        await seedPreviewLearner(env, _tag, day: day);
      });
      final key = GlobalKey();
      final router = await _app(
        tester,
        env,
        key,
        extra: [contentStoreProvider.overrideWithValue(store)],
      );
      router.go(Routes.home);
      final card = find.byKey(const Key('todayReturnCard'));
      await _until(tester, card);
      expect(card, findsOneWidget);
      await _until(tester, find.byKey(Key(note)));
      expect(find.byKey(Key(note)), findsOneWidget,
          reason: 'the $name state is the point of this picture');
      if (day == PreviewDay.rest) {
        expect(
          find.descendant(
            of: card,
            matching: find.byWidgetPredicate((w) => w is FilledButton || w is OutlinedButton),
          ),
          findsNothing,
          reason: 'a rest day asks for no work',
        );
      }
      await _shot(tester, key, name);
      await closeEnv(tester, env);
    });
  }
}
