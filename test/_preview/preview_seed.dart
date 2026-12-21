import 'dart:convert';
import 'dart:io';

import 'package:cryptography/cryptography.dart';
import 'package:future_os/features/flashcards/data/flashcards_repository.dart';
import 'package:future_os/features/flashcards/domain/srs_scheduler.dart';
import 'package:future_os/features/languages/data/content_srs_repository.dart';
import 'package:future_os/features/languages/data/content_store.dart';
import 'package:future_os/features/languages/data/return_repository.dart';
import 'package:future_os/features/languages/domain/content_manifest.dart';
import 'package:future_os/features/languages/domain/daily_path.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import '../helpers.dart';

/// A small learner, seeded the way the app itself writes one.
///
/// The main-tabs preview photographs an empty database on purpose, and
/// that is exactly why it could never show the two screens that changed:
/// `TodaySection` hides itself without a language, due cards or history,
/// and no tab reaches a section with level chips. This file gives the
/// preview a German learner instead, and every part of the state arrives
/// through the app's own doors rather than a provider override. The
/// content is downloaded by the real [ContentStore] from a mock client
/// (the shape `content_store_test.dart` already uses), so checksums,
/// gzip, the manifest's six levels and the pronunciation guard all run;
/// the sessions go through [ReturnRepository.recordSession]; the cards
/// are created and reviewed through [FlashcardsRepository], which is what
/// makes them honestly due three days later rather than rows with a
/// due date typed into them.
///
/// The words are the project's own records, not new language content:
/// eighteen concepts, three per level, copied with their ids from the
/// built content-v2 packs (`de`/`ar`/`en` words and `shared` concepts)
/// and from the German levels file, so a chip's count is small because
/// the fixture is small, never because a level was invented. Nobody has
/// native-reviewed those packs, and this preview claims nothing about
/// the words themselves; it exists so a person can see the screens.
typedef _Word = (
  String id,
  String de,
  String ar,
  String en,
  Map<String, dynamic> concept,
  Map<String, dynamic> level,
);

const _words = <_Word>[
  ('W06770', 'Zeit', 'وقت', 'time',
      {'id': 'W06770', 'branch': 'study.numbers_time', 'section_main': 'study', 'section_sub': 'numbers_time', 'en': 'time', 'rank': 3, 'daily_path_stage': 0},
      {'basis': 'concept_frequency', 'confidence': 'attested_strong', 'id': 'W06770', 'level': 1, 'order': 3, 'rank': 3, 'section': 'words', 'shelf': 'core', 'source_level': 'foundation', 'unit': 1}),
  ('W07203', 'Buch', 'كتاب', 'book',
      {'id': 'W07203', 'branch': 'study.school', 'section_main': 'study', 'section_sub': 'school', 'en': 'book', 'rank': 4, 'daily_path_stage': 0},
      {'basis': 'concept_frequency', 'confidence': 'attested_strong', 'id': 'W07203', 'level': 1, 'order': 4, 'rank': 4, 'section': 'words', 'shelf': 'core', 'source_level': 'foundation', 'unit': 1}),
  ('W01558', 'Wasser', 'ماء', 'water',
      {'id': 'W01558', 'branch': 'life.daily_routine', 'section_main': 'life', 'section_sub': 'daily_routine', 'en': 'water', 'rank': 11, 'daily_path_stage': 0},
      {'basis': 'concept_frequency', 'confidence': 'attested_strong', 'id': 'W01558', 'level': 1, 'order': 11, 'rank': 11, 'section': 'words', 'shelf': 'core', 'source_level': 'foundation', 'unit': 1}),
  ('W00157', 'Gedächtnis', 'ذاكرة', 'memory',
      {'id': 'W00157', 'branch': 'common.ideas', 'section_main': 'common', 'section_sub': 'ideas', 'en': 'memory', 'rank': 756, 'daily_path_stage': 1},
      {'basis': 'concept_frequency', 'confidence': 'attested_strong', 'id': 'W00157', 'level': 2, 'order': 6, 'rank': 756, 'section': 'words', 'shelf': 'core', 'source_level': 'elementary', 'unit': 1}),
  ('W02729', 'Korb', 'سلة', 'basket',
      {'id': 'W02729', 'branch': 'life.shopping', 'section_main': 'life', 'section_sub': 'shopping', 'en': 'basket', 'rank': 757, 'daily_path_stage': 1},
      {'basis': 'concept_frequency', 'confidence': 'attested_strong', 'id': 'W02729', 'level': 2, 'order': 7, 'rank': 757, 'section': 'words', 'shelf': 'core', 'source_level': 'elementary', 'unit': 1}),
  ('W00046', 'Rat', 'نصيحة', 'advice',
      {'id': 'W00046', 'branch': 'common.ideas', 'section_main': 'common', 'section_sub': 'ideas', 'en': 'advice', 'rank': 758, 'daily_path_stage': 1},
      {'basis': 'concept_frequency', 'confidence': 'attested_strong', 'id': 'W00046', 'level': 2, 'order': 8, 'rank': 758, 'section': 'words', 'shelf': 'core', 'source_level': 'elementary', 'unit': 1}),
  ('W08595', 'Wirkung', 'تأثير', 'effect',
      {'id': 'W08595', 'branch': 'world.common_01', 'section_main': 'world', 'section_sub': 'common_01', 'en': 'effect', 'rank': 1801, 'daily_path_stage': 2},
      {'basis': 'concept_frequency', 'confidence': 'attested_strong', 'id': 'W08595', 'level': 3, 'order': 1, 'rank': 1801, 'section': 'words', 'shelf': 'core', 'source_level': 'intermediate', 'unit': 1}),
  ('W10226', 'Flur', 'ممر', 'hallway',
      {'id': 'W10226', 'branch': 'world.common_02', 'section_main': 'world', 'section_sub': 'common_02', 'en': 'hallway', 'rank': 1807, 'daily_path_stage': 2},
      {'basis': 'concept_frequency', 'confidence': 'attested_strong', 'id': 'W10226', 'level': 3, 'order': 7, 'rank': 1807, 'section': 'words', 'shelf': 'core', 'source_level': 'intermediate', 'unit': 1}),
  ('W01751', 'zuverlässig', 'جدير بالثقة', 'reliable',
      {'id': 'W01751', 'branch': 'life.family_traits', 'section_main': 'life', 'section_sub': 'family_traits', 'en': 'reliable', 'rank': 1813, 'daily_path_stage': 2},
      {'basis': 'concept_frequency', 'confidence': 'attested_strong', 'id': 'W01751', 'level': 3, 'order': 13, 'rank': 1813, 'section': 'words', 'shelf': 'core', 'source_level': 'intermediate', 'unit': 1}),
  ('W06655', 'Artikel', 'مقال', 'article',
      {'id': 'W06655', 'branch': 'study.media_news', 'section_main': 'study', 'section_sub': 'media_news', 'en': 'article', 'rank': 3502, 'daily_path_stage': 3},
      {'basis': 'concept_frequency', 'confidence': 'attested_weak', 'id': 'W06655', 'level': 4, 'order': 2, 'rank': 3502, 'section': 'words', 'shelf': 'core', 'source_level': 'upper', 'unit': 1}),
  ('W11099', 'Teilnehmer', 'مشارك', 'participant',
      {'id': 'W11099', 'branch': 'world.common_02', 'section_main': 'world', 'section_sub': 'common_02', 'en': 'participant', 'rank': 3503, 'daily_path_stage': 3},
      {'basis': 'concept_frequency', 'confidence': 'attested_strong', 'id': 'W11099', 'level': 4, 'order': 3, 'rank': 3503, 'section': 'words', 'shelf': 'core', 'source_level': 'upper', 'unit': 1}),
  ('W12845', 'Reisebüro', 'وكالة سفر', 'travel agency',
      {'id': 'W12845', 'branch': 'world.hotel_tourism', 'section_main': 'world', 'section_sub': 'hotel_tourism', 'en': 'travel agency', 'rank': 3506, 'daily_path_stage': 3},
      {'basis': 'concept_frequency', 'confidence': 'attested_weak', 'id': 'W12845', 'level': 4, 'order': 6, 'rank': 3506, 'section': 'words', 'shelf': 'core', 'source_level': 'upper', 'unit': 1}),
  ('W06305', 'folgern', 'يستنتج', 'deduce',
      {'id': 'W06305', 'branch': 'study.core_verbs', 'section_main': 'study', 'section_sub': 'core_verbs', 'en': 'deduce', 'rank': 6505, 'daily_path_stage': 3},
      {'basis': 'concept_frequency', 'confidence': 'attested_weak', 'id': 'W06305', 'level': 5, 'order': 4, 'rank': 6504, 'section': 'words', 'shelf': 'core', 'source_level': 'extended', 'unit': 1}),
  ('W00145', 'Legende', 'أسطورة', 'legend',
      {'id': 'W00145', 'branch': 'common.ideas', 'section_main': 'common', 'section_sub': 'ideas', 'en': 'legend', 'rank': 6510, 'daily_path_stage': 3},
      {'basis': 'concept_frequency', 'confidence': 'prior_only', 'id': 'W00145', 'level': 5, 'order': 9, 'rank': 6509, 'section': 'words', 'shelf': 'core', 'source_level': 'extended', 'unit': 1}),
  ('W13186', 'Rettung', 'إنقاذ', 'rescue',
      {'id': 'W13186', 'branch': 'world.safety', 'section_main': 'world', 'section_sub': 'safety', 'en': 'rescue', 'rank': 6513, 'daily_path_stage': 3},
      {'basis': 'concept_frequency', 'confidence': 'prior_only', 'id': 'W13186', 'level': 5, 'order': 12, 'rank': 6512, 'section': 'words', 'shelf': 'core', 'source_level': 'extended', 'unit': 1}),
  ('W04556', 'ähnlich', 'مشابه', 'akin',
      {'id': 'W04556', 'branch': 'study.adjectives', 'section_main': 'study', 'section_sub': 'adjectives', 'en': 'akin', 'rank': 10003, 'daily_path_stage': 3},
      {'basis': 'concept_frequency', 'confidence': 'prior_only', 'id': 'W04556', 'level': 6, 'order': 1, 'rank': 10001, 'section': 'words', 'shelf': 'library', 'source_level': 'specialist', 'unit': 1}),
  ('W05135', 'einzeln', 'منفرد', 'lone',
      {'id': 'W05135', 'branch': 'study.adjectives', 'section_main': 'study', 'section_sub': 'adjectives', 'en': 'lone', 'rank': 10012, 'daily_path_stage': 3},
      {'basis': 'concept_frequency', 'confidence': 'prior_only', 'id': 'W05135', 'level': 6, 'order': 10, 'rank': 10010, 'section': 'words', 'shelf': 'library', 'source_level': 'specialist', 'unit': 1}),
  ('W05411', 'rosig', 'وردي', 'rosy',
      {'id': 'W05411', 'branch': 'study.adjectives', 'section_main': 'study', 'section_sub': 'adjectives', 'en': 'rosy', 'rank': 10014, 'daily_path_stage': 3},
      {'basis': 'concept_frequency', 'confidence': 'prior_only', 'id': 'W05411', 'level': 6, 'order': 12, 'rank': 10012, 'section': 'words', 'shelf': 'library', 'source_level': 'specialist', 'unit': 1}),
];

/// The six levels exactly as the levels builder writes them into a
/// manifest. The chips read their names from ARB now, but the manifest
/// still has to carry all six before any chip appears.
const _levelDefinitions = [
  {'level': 1, 'key': 'foundation', 'ar': 'الأساس', 'en': 'Foundation',
   'ar_hint': 'أول الكلمات والجمل والحروف؛ من هنا تبدأ أي لغة'},
  {'level': 2, 'key': 'building', 'ar': 'البناء', 'en': 'Building',
   'ar_hint': 'مواقف يومية كاملة: سوق ومواصلات وبيت وعمل بسيط'},
  {'level': 3, 'key': 'expanding', 'ar': 'التوسّع', 'en': 'Expanding',
   'ar_hint': 'رأي وسبب وخطط؛ تتعامل مع غير المألوف لا المحفوظ فقط'},
  {'level': 4, 'key': 'mastery', 'ar': 'الإتقان', 'en': 'Mastery',
   'ar_hint': 'دقة وفروق معنى ونصوص أطول بلا ترجمة ذهنية'},
  {'level': 5, 'key': 'advanced', 'ar': 'المتقدّم', 'en': 'Advanced',
   'ar_hint': 'أدق ما كتبناه: عبارات وحروف جر وأخطاء دقيقة ومفردات واسعة'},
  {'level': 6, 'key': 'library', 'ar': 'المكتبة الموسّعة', 'en': 'Extended library',
   'ar_hint': 'كل ما زاد عن المسار، مفتوح وقابل للبحث والتصفح متى شئت'},
];

/// Downloads the small German pack into [dir] and returns the store that
/// holds it, ready to override `contentStoreProvider` with.
///
/// Both meaning languages come down with it, because a word list pairs
/// concepts across two files and a pair with one side missing is empty
/// on purpose. The levels file is deliberately left for the section
/// screen to fetch itself: that download is the behaviour under review.
Future<ContentStore> seedPreviewContent(Directory dir) async {
  List<int> jsonl(Iterable<Map<String, dynamic>> rows) =>
      gzip.encode(utf8.encode('${rows.map(jsonEncode).join('\n')}\n'));
  final files = <String, List<int>>{
    'de/words': jsonl([for (final w in _words) {'id': w.$1, 'value': w.$2}]),
    'ar/words': jsonl([for (final w in _words) {'id': w.$1, 'value': w.$3}]),
    'en/words': jsonl([for (final w in _words) {'id': w.$1, 'value': w.$4}]),
    'de/levels': jsonl([for (final w in _words) w.$6]),
    'shared/concepts': jsonl([for (final w in _words) w.$5]),
  };
  Future<Map<String, dynamic>> entry(String name) async {
    final gz = files[name]!;
    return {
      'records': _words.length,
      'bytes': gz.length,
      'raw_bytes': gzip.decode(gz).length,
      'sha256': (await Sha256().hash(gz)).bytes
          .map((b) => b.toRadixString(16).padLeft(2, '0'))
          .join(),
    };
  }

  final manifest = {
    'schema': 'content-v2',
    'version': 1,
    'min_app_version': 1,
    'native_reviewed': false,
    'explanation_langs': {'words': <String>[]},
    'levels': {'placement_test': null, 'levels': _levelDefinitions},
    'shared': {'concepts': await entry('shared/concepts')},
    'languages': {
      'de': {'words': await entry('de/words'), 'levels': await entry('de/levels')},
      'ar': {'words': await entry('ar/words')},
      'en': {'words': await entry('en/words')},
    },
  };
  final store = ContentStore(
    storage: () async => dir,
    freeBytes: () async => -1,
    client: MockClient.streaming((request, _) async {
      final path = request.url.path;
      final List<int>? body = path.endsWith('manifest.json')
          ? utf8.encode(jsonEncode(manifest))
          : files.entries
                .where((e) => path.endsWith('${e.key}.jsonl.gz'))
                .map((e) => e.value)
                .firstOrNull;
      if (body == null) {
        return http.StreamedResponse(const Stream.empty(), 404);
      }
      return http.StreamedResponse(Stream.value(body), 200, contentLength: body.length);
    }),
  );
  final m = await store.manifest();
  await store.downloadConcepts(m);
  for (final code in ['de', 'ar', 'en']) {
    await store.download(code, m.of(code)[ContentSection.words]!);
  }
  return store;
}

/// Four study days ending today, six cards reviewed three days ago, and
/// German remembered as the language being learned.
///
/// The clock walks the days rather than the rows being back-dated, so the
/// streak, the goal minutes and the FSRS due dates are all numbers the
/// app computed. [backTag] is the meaning language the learner chose,
/// which follows the interface in this preview.
/// Which morning the preview is photographing. The card has three
/// faces and one picture cannot hold them: an ordinary study day, a
/// declared rest day (rest reads as rest, never as failure), and the
/// first morning back after ten days away, where the reviews arrive as
/// a comeback dose with its note instead of the whole backlog at once.
enum PreviewDay { ordinary, rest, comeback }

Future<void> seedPreviewLearner(TestEnv env, String backTag,
    {PreviewDay day = PreviewDay.ordinary}) async {
  final today = env.clock.current;
  final cards = FlashcardsRepository(env.db, env.clock);
  final study = ReturnRepository(env.db, env.clock);
  await study.rememberPair('de', backTag);
  await ContentSrsRepository(env.db, env.clock).saveProfile(
    // The learner's own choices, saved rather than defaulted into: A1,
    // general, fifteen minutes.
    const PathProfile(lang: 'de'),
  );

  final cardsDaysAgo = day == PreviewDay.comeback ? 12 : 3;
  env.clock.current = today.subtract(Duration(days: cardsDaysAgo));
  final deck = await cards.createDeck('Deutsch', color: 0xFF2E7D6B);
  for (final w in _words.take(6)) {
    final id = await cards.addCard(deck, w.$2, backTag == 'ar' ? w.$3 : w.$4);
    await cards.recordReview(id, ReviewRating.good);
  }
  // Sessions on the three days before today, then a short one this
  // morning: a four-day streak and a goal part way there, which is the
  // ordinary state the card was designed for.
  final sessions = switch (day) {
    PreviewDay.ordinary => [(3, 14, 16), (2, 11, 13), (1, 12, 15), (0, 5, 6)],
    // Three study days, then rest declared this morning below: the run
    // is paused, and the card says so instead of asking for work.
    PreviewDay.rest => [(3, 14, 16), (2, 11, 13), (1, 12, 15)],
    // A real run that ended ten days ago. The cards were reviewed then,
    // so they are honestly due, and the dose cap is the app's own.
    PreviewDay.comeback => [(12, 14, 16), (11, 11, 13), (10, 12, 15)],
  };
  for (final (daysAgo, items, minutes) in sessions) {
    env.clock.current = today.subtract(Duration(days: daysAgo));
    await study.recordSession(
      study.mintEventId('preview-lesson'),
      items: items,
      minutes: minutes,
      reviews: daysAgo == cardsDaysAgo ? 6 : 0,
    );
  }
  env.clock.current = today;
  if (day == PreviewDay.rest) await study.declareRest();
}
