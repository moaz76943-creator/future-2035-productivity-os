import 'dart:ui' show CheckedState, Tristate;

import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:future_os/app/localization/app_locales.dart';
import 'package:future_os/app/routing/app_router.dart';
import 'package:future_os/app/routing/routes.dart';
import 'package:future_os/core/design_system/app_theme.dart';
import 'package:future_os/core/providers/core_providers.dart';
import 'package:future_os/core/security/secret_store.dart';
import 'package:future_os/features/flashcards/data/flashcards_repository.dart';
import 'package:future_os/features/languages/application/learn_providers.dart';
import 'package:future_os/features/languages/domain/content_manifest.dart';
import 'package:future_os/features/languages/domain/content_records.dart';
import 'package:future_os/features/languages/domain/daily_path.dart';
import 'package:future_os/features/languages/presentation/daily_path_catalog.dart';
import 'package:future_os/features/settings/application/settings_providers.dart';
import 'package:future_os/features/settings/data/settings_repository.dart';
import 'package:future_os/features/tasks/data/tasks_repository.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers.dart';
import '../widget_helpers.dart';

/// TalkBack-facing contract for the core screens, at the hardest layout the
/// product promises: a 320px phone with doubled text, in LTR and RTL.
///
/// The control inventory already taps every control at 412px in English, and
/// the responsive matrix already lays the top-level screens out at 320px with
/// normal text. Neither covers the language screens (words, sentences, verbs,
/// the daily lesson), and neither checks semantics at doubled text, where a
/// label can be clipped away or a target can shrink under its neighbour.
/// This walks each core screen a viewport at a time and fails on any tappable
/// semantics node with no label/value/tooltip/hint (TalkBack would announce
/// nothing), any fully visible target under 44px, and any layout exception
/// (overflow) on the way. Real TalkBack on a real phone stays UNKNOWN: this
/// is the semantics tree TalkBack reads, not TalkBack itself.
const _view = Size(320, 780);
const _dpr = 2.0;

List<WordItem> _words() => [
  for (var i = 0; i < 12; i++)
    WordItem(
      id: 'W$i',
      value: 'Wortnummer$i',
      meaning: 'word number $i',
      concept: Concept(
        id: 'W$i',
        branch: 'home.furniture',
        sectionMain: 'home',
        sectionSub: 'furniture',
        en: 'word$i',
        rank: i + 1,
      ),
    ),
];

List<SentenceItem> _sentences() => [
  for (var i = 0; i < 12; i++)
    SentenceItem(
      id: 'S$i',
      text: 'Dies ist ein Beispielsatz Nummer $i zum Ueben.',
      cefr: i.isEven ? 'A1' : 'A2',
      meaning: 'This is example sentence number $i for practice.',
    ),
];

List<Map<String, dynamic>> _verbIndex() => [
  for (var i = 0; i < 12; i++)
    {'verb_id': 'V$i', 'tier': 1, 'base_form': 'machen$i', 'lemma_en': 'do $i'},
];

DailyCatalog _catalog() {
  final words = _words();
  final sentences = _sentences();
  final verbs = _verbIndex();
  return DailyCatalog(
    catalog: {
      'words': [for (final w in words) CatalogItem('words', w.id, 0, 'home.furniture')],
      'sentences': [for (final s in sentences) CatalogItem('sentences', s.id, 0)],
      'verbs': [for (final v in verbs) CatalogItem('verbs', v['verb_id'] as String, 0)],
    },
    titles: {
      for (final w in words) 'words|${w.id}': w.value,
      for (final s in sentences) 'sentences|${s.id}': s.text,
      for (final v in verbs) 'verbs|${v['verb_id']}': v['base_form'] as String,
    },
    present: {
      for (final w in words) 'words|${w.id}',
      for (final s in sentences) 'sentences|${s.id}',
      for (final v in verbs) 'verbs|${v['verb_id']}',
    },
    stages: const {},
    records: {
      for (final w in words) 'words|${w.id}': {'id': w.id, 'value': w.value},
      for (final s in sentences)
        'sentences|${s.id}': {'sentence_id': s.id, 'text': s.text, 'cefr': s.cefr},
      for (final v in verbs) 'verbs|${v['verb_id']}': v,
    },
    bySection: {
      'words': [
        for (final w in words) {'id': w.id, 'value': w.value},
      ],
      'sentences': [
        for (final s in sentences) {'sentence_id': s.id, 'text': s.text, 'cefr': s.cefr},
      ],
      'verbs': verbs,
    },
    meanings: {
      for (final w in words) 'words|${w.id}': w.meaning!,
      for (final s in sentences) 'sentences|${s.id}': s.meaning!,
    },
    branches: {for (final w in words) 'words|${w.id}': 'home.furniture'},
  );
}

ContentManifest _manifest() => ContentManifest(
  version: 1,
  minAppVersion: 1,
  nativeReviewed: false,
  concepts: null,
  languages: {
    'de': {
      for (final s in ContentSection.values)
        s: SectionEntry(section: s, records: 12, files: const {}),
    },
  },
);

Future<GoRouter> _pumpApp(WidgetTester tester, TestEnv env, String tag) async {
  late GoRouter router;
  final locale = AppLocales.byTag(tag)!.locale;
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        databaseProvider.overrideWithValue(env.db),
        clockProvider.overrideWithValue(env.clock),
        secretStoreProvider.overrideWithValue(MemorySecretStore()),
        initialSettingsProvider.overrideWithValue(
          AppSettings(onboardingDone: true, localeTag: tag),
        ),
        contentManifestProvider.overrideWith((ref) async => _manifest()),
        wordsProvider((learn: 'de', back: 'en')).overrideWith((ref) async => _words()),
        sentencesProvider(
          (learn: 'de', back: 'en'),
        ).overrideWith((ref) async => _sentences()),
        sectionRecordsProvider(
          (code: 'de', file: 'verbs_index'),
        ).overrideWith((ref) async => _verbIndex()),
        dailyCatalogProvider(
          (code: 'de', back: 'en'),
        ).overrideWith((ref) async => _catalog()),
      ],
      child: Consumer(
        builder: (context, ref, _) {
          router = ref.watch(routerProvider);
          return MaterialApp.router(
            locale: locale,
            supportedLocales: AppLocales.locales,
            localizationsDelegates: AppLocales.delegates,
            theme: AppTheme.build(brightness: Brightness.light, locale: locale),
            routerConfig: router,
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context).copyWith(textScaler: const TextScaler.linear(2)),
              child: child!,
            ),
          );
        },
      ),
    ),
  );
  await settle(tester);
  return router;
}

class _Control {
  _Control(this.label, this.rect, this.role, this.inHScroll);
  final String label;
  final Rect rect;
  final String role;
  final bool inHScroll;
}

Rect _globalRect(SemanticsNode node) {
  var rect = node.rect;
  SemanticsNode? n = node;
  while (n != null) {
    final t = n.transform;
    if (t != null) rect = MatrixUtils.transformRect(t, rect);
    n = n.parent;
  }
  return Rect.fromLTRB(rect.left / _dpr, rect.top / _dpr, rect.right / _dpr, rect.bottom / _dpr);
}

bool _inHorizontalScroll(SemanticsNode node) {
  for (var n = node.parent; n != null; n = n.parent) {
    final d = n.getSemanticsData();
    if (d.hasAction(SemanticsAction.scrollLeft) || d.hasAction(SemanticsAction.scrollRight)) {
      return true;
    }
  }
  return false;
}

List<_Control> _controls(WidgetTester tester) {
  final out = <_Control>[];
  final root = tester.binding.renderViews.first.owner!.semanticsOwner!.rootSemanticsNode!;
  void visit(SemanticsNode node) {
    final d = node.getSemanticsData();
    final f = d.flagsCollection;
    final tappable = d.hasAction(SemanticsAction.tap) || f.isTextField;
    if (tappable && !node.isInvisible && !node.isMergedIntoParent && !f.isHidden) {
      final r = _globalRect(node);
      final onScreen =
          r.width > 0 &&
          r.height > 0 &&
          r.center.dx > 0 &&
          r.center.dy > 0 &&
          r.center.dx < _view.width &&
          r.center.dy < _view.height;
      if (onScreen) {
        final label = [
          d.label,
          d.value,
          d.tooltip,
          d.hint,
        ].where((t) => t.isNotEmpty).join(' | ').replaceAll('\n', ' ');
        final role = f.isTextField
            ? 'textField'
            : f.isToggled != Tristate.none
            ? 'switch'
            : f.isChecked != CheckedState.none
            ? 'checkbox'
            : f.isSlider
            ? 'slider'
            : f.isLink
            ? 'link'
            : f.isButton
            ? 'button'
            : 'tappable';
        out.add(_Control(label, r, role, _inHorizontalScroll(node)));
      }
    }
    node.visitChildren((c) {
      visit(c);
      return true;
    });
  }

  visit(root);
  return out;
}

ScrollPosition? _mainScroll(WidgetTester tester) {
  ScrollPosition? best;
  var bestArea = 0.0;
  for (final st in tester.stateList<ScrollableState>(find.byType(Scrollable))) {
    if (st.axisDirection != AxisDirection.down || !st.position.hasContentDimensions) continue;
    final box = st.context.findRenderObject();
    if (box is! RenderBox || !box.hasSize) continue;
    final area = box.size.width * box.size.height;
    if (area > bestArea) {
      bestArea = area;
      best = st.position;
    }
  }
  return best;
}

Future<void> _checkScreen(
  WidgetTester tester,
  GoRouter router,
  String path,
  List<String> problems,
  Map<String, int> counts,
) async {
  // takeException() keeps only the summary; capture the full diagnostics
  // (which widget, which creator chain) as the framework reports them.
  final previousOnError = FlutterError.onError;
  FlutterError.onError = (details) {
    // ignore: avoid_print
    print(
      'A11Y_EXCEPTION_DIAG $path library=${details.library} '
      'context=${details.context?.toStringDeep()} '
      'exception=${details.exception} info=${details.informationCollector?.call().map((d) => d.toStringDeep()).join(' | ')}',
    );
    previousOnError?.call(details);
  };
  // Directly to the screen: passing through home first would attribute a
  // home layout exception to whichever screen came next.
  router.go(path);
  await tester.pump(const Duration(seconds: 1));
  await settle(tester);
  if (router.routerDelegate.currentConfiguration.isError) {
    problems.add('$path: not a registered route');
    FlutterError.onError = previousOnError;
    return;
  }
  final seen = <String>{};
  final reported = <String>{};
  for (var offset = 0.0; ; offset += _view.height * 0.6) {
    final pos = _mainScroll(tester);
    if (pos != null && offset > 0) {
      pos.jumpTo(offset.clamp(0, pos.maxScrollExtent));
      await tester.pump();
      await settle(tester);
    }
    final error = tester.takeException();
    if (error != null) {
      problems.add('$path @${offset.round()}: layout exception: $error');
      // ignore: avoid_print
      print('A11Y_EXCEPTION_DETAILS $path ${error.runtimeType} $error');
      if (error is FlutterErrorDetails) {
        // ignore: avoid_print
        print('A11Y_EXCEPTION_DIAG $path ${error.toDiagnosticsNode().toStringDeep()}');
      }
      if (error is FlutterError) {
        for (final d in error.diagnostics) {
          // ignore: avoid_print
          print('A11Y_EXCEPTION_DIAG $path ${d.toStringDeep()}');
        }
      }
    }
    for (final c in _controls(tester)) {
      if (!seen.add('${c.role}|${c.label}|${c.rect.width.round()}x${c.rect.height.round()}')) {
        continue;
      }
      if (reported.add('${c.role}|${c.label}')) counts[path] = (counts[path] ?? 0) + 1;
      if (c.label.isEmpty && reported.add('unlabeled|${c.role}|${c.rect.center}')) {
        problems.add('$path: unlabeled ${c.role} at ${c.rect}');
      }
      // Well inside the viewport only: the semantics rect of a control partly
      // under the pinned header or the floating bottom bar is its clipped
      // visible slice (a 48px icon button reported 7.5px tall), and a
      // horizontal row clips its edge items. A genuinely small target is
      // still caught once scrolling brings it into the middle band.
      final fullyVisible =
          c.rect.top > 110 &&
          c.rect.bottom < _view.height - 110 &&
          c.rect.left > 1 &&
          c.rect.right < _view.width - 1 &&
          !c.inHScroll;
      if (fullyVisible &&
          c.role != 'textField' &&
          (c.rect.width < 44 || c.rect.height < 44) &&
          reported.add('small|${c.role}|${c.label}')) {
        problems.add('$path: "${c.label}" touch target ${c.rect.size}');
      }
    }
    if (pos == null || offset >= pos.maxScrollExtent) break;
  }
  FlutterError.onError = previousOnError;
}

void main() {
  for (final tag in ['en', 'ar']) {
    testWidgets('core screens are labeled and tappable at 320px, text x2, $tag', (
      tester,
    ) async {
      await initializeDateFormatting();
      final semantics = tester.ensureSemantics();
      tester.view.physicalSize = _view * _dpr;
      tester.view.devicePixelRatio = _dpr;
      addTearDown(tester.view.reset);
      final env = TestEnv();
      await tester.runAsync(() async {
        if (await env.db.readValue('whatsNew.seen') == null) {
          await env.db.writeValue('whatsNew.seen', '999');
        }
      });
      final deck = await tester.runAsync(() async {
        final tasks = TasksRepository(env.db, env.clock);
        await tasks.create(
          TaskDraft(title: 'Write chapter 2', dueAt: env.clock.now(), priority: 2),
        );
        await tasks.create(const TaskDraft(title: 'Outline the introduction'));
        final cards = FlashcardsRepository(env.db, env.clock);
        final id = await cards.createDeck('Spanish', color: 0xFF2EC4B6);
        await cards.addCard(id, 'hola', 'hello');
        await cards.addCard(id, 'gracias', 'thank you');
        return id;
      });
      // The first screen lays out during _pumpApp, before any _checkScreen
      // handler exists, so capture diagnostics from the start.
      final previousOnError = FlutterError.onError;
      FlutterError.onError = (details) {
        // ignore: avoid_print
        print(
          'A11Y_EXCEPTION_DIAG library=${details.library} '
          'context=${details.context?.toStringDeep()} '
          'exception=${details.exception} info=${details.informationCollector?.call().map((d) => d.toStringDeep()).join(' | ')}',
        );
        previousOnError?.call(details);
      };
      addTearDown(() => FlutterError.onError = previousOnError);
      final router = await _pumpApp(tester, env, tag);
      final problems = <String>[];
      final counts = <String, int>{};
      final screens = <String>[
        Routes.home,
        Routes.tasks,
        Routes.focus,
        Routes.learn,
        Routes.learnLanguage('de', back: 'en'),
        Routes.learnSection('de', 'words', back: 'en'),
        Routes.learnSection('de', 'sentences', back: 'en'),
        Routes.learnSection('de', 'verbs', back: 'en'),
        Routes.learnSection('de', 'daily_path', back: 'en'),
        Routes.review(deck!),
      ];
      for (final path in screens) {
        await _checkScreen(tester, router, path, problems, counts);
      }
      // ignore: avoid_print
      print('A11Y_CONTROLS $tag $counts');
      // ignore: avoid_print
      print('A11Y_PROBLEMS $tag ${problems.length}');
      for (final p in problems) {
        // ignore: avoid_print
        print('A11Y_PROBLEM $p');
      }
      semantics.dispose();
      await closeEnv(tester, env);
      expect(problems, isEmpty, reason: problems.join('\n'));
    }, timeout: const Timeout(Duration(minutes: 10)));
  }
}
