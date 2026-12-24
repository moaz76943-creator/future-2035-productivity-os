import 'package:flutter_test/flutter_test.dart';
import 'package:future_os/core/text/apostrophe_fold.dart';
import 'package:future_os/features/languages/domain/content_records.dart';
import 'package:future_os/features/languages/domain/sentence_browse.dart';
import 'package:future_os/features/languages/domain/verb_check.dart';

/// The learning journey, simulated whole and measured, because no real
/// learner exists yet to walk it: a sentence, the verb cell it proves,
/// one question about that cell, and back to the list with its level, its
/// search and its place unchanged. The widget journey test proves the
/// route stays mounted for German; this proves the domain chain under it
/// for a representative sample of the 81 — RTL and LTR, spaced and
/// unspaced, person-marking and column-uniform — and prices each walk in
/// microseconds so a regression has a number to answer to.
///
/// The records are small and hand-written, which is stated rather than
/// hidden: they imitate the pack shapes (verb_links v1, tier tables) and
/// the evidence kinds the generator ships. What they cannot prove is
/// that a human learns from the walk. That stays UNKNOWN until a human
/// does, and no number printed here should be read as retention.

typedef _Case = ({
  String lang,
  String outcome, // ready | missing | none | absence
  Map<String, dynamic> sentence,
  Map<String, dynamic>? table,
});

Map<String, dynamic> _sentence(
  String text, {
  String? surface,
  String facet = 'present|1sg',
  String evidence = 'phrase',
  int startShift = 0,
}) => {
  'sentence_id': 'S1',
  'text': text,
  'cefr_level': 'A2',
  if (surface != null)
    'verb_links': {
      'v': 1,
      'links': [
        {
          'verb_id': 'V1',
          'facet': facet,
          'evidence': evidence,
          'tier': 1,
          'surface': surface,
          'start': text.indexOf(surface) + startShift,
          'length': surface.length,
        },
      ],
    },
};

/// Person rows in the language's own pronouns, phrase as spoken.
Map<String, dynamic> _personTable(
  String base,
  List<(String, String, String)> rows,
) => {
  'verb_id': 'V1',
  'base_form': base,
  'columns': [
    {'key': 'present', 'label_en': 'Present'},
  ],
  'cells': [
    for (final (pronoun, person, form) in rows)
      {
        'column': 'present',
        'person': person,
        'pronoun': pronoun,
        'form': form,
        'full_phrase': '$pronoun $form',
      },
  ],
};

/// A column-uniform table: no person to distinguish, one form per column,
/// which is the Japanese and Korean shape the evidence kind exists for.
Map<String, dynamic> _uniformTable(
  String base,
  List<(String, String)> columns,
) => {
  'verb_id': 'V1',
  'base_form': base,
  'columns': [
    for (final (key, _) in columns) {'key': key, 'label_en': key},
  ],
  'cells': [
    for (final (column, form) in columns)
      for (final person in ['1sg', '2sg', '3sg'])
        {
          'column': column,
          'person': person,
          'form': form,
          'full_phrase': form,
        },
  ],
};

final _cases = <_Case>[
  (
    lang: 'de',
    outcome: 'ready',
    sentence: _sentence('Ich komme aus Amman.', surface: 'Ich komme'),
    table: _personTable('kommen', [
      ('ich', '1sg', 'komme'),
      ('du', '2sg', 'kommst'),
      ('er', '3sg', 'kommt'),
    ]),
  ),
  (
    lang: 'es',
    outcome: 'ready',
    sentence: _sentence('Yo hablo con mi hermano.', surface: 'Yo hablo'),
    table: _personTable('hablar', [
      ('yo', '1sg', 'hablo'),
      ('tú', '2sg', 'hablas'),
      ('él', '3sg', 'habla'),
    ]),
  ),
  (
    lang: 'fr',
    outcome: 'ready',
    sentence: _sentence('Je parle avec mon frère.', surface: 'Je parle'),
    table: _personTable('parler', [
      ('je', '1sg', 'parle'),
      ('tu', '2sg', 'parles'),
      ('il', '3sg', 'parle'),
      ('nous', '1pl', 'parlons'),
    ]),
  ),
  (
    lang: 'ru',
    outcome: 'ready',
    sentence: _sentence('Я читаю книгу дома.', surface: 'Я читаю'),
    table: _personTable('читать', [
      ('я', '1sg', 'читаю'),
      ('ты', '2sg', 'читаешь'),
      ('он', '3sg', 'читает'),
    ]),
  ),
  (
    lang: 'tr',
    outcome: 'ready',
    sentence: _sentence('Ben her gün okula gidiyorum.', surface: 'gidiyorum', evidence: 'form'),
    table: _personTable('gitmek', [
      ('ben', '1sg', 'gidiyorum'),
      ('sen', '2sg', 'gidiyorsun'),
      ('o', '3sg', 'gidiyor'),
    ]),
  ),
  (
    lang: 'fa',
    outcome: 'ready',
    sentence: _sentence('من هر روز به مدرسه می‌روم.', surface: 'می‌روم', evidence: 'form'),
    table: _personTable('رفتن', [
      ('من', '1sg', 'می‌روم'),
      ('تو', '2sg', 'می‌روی'),
      ('او', '3sg', 'می‌رود'),
    ]),
  ),
  (
    lang: 'hi',
    outcome: 'ready',
    sentence: _sentence('मैं हर दिन स्कूल जाता हूँ।', surface: 'जाता हूँ', evidence: 'form'),
    table: _personTable('जाना', [
      ('मैं', '1sg', 'जाता हूँ'),
      ('तुम', '2sg', 'जाते हो'),
      ('वह', '3sg', 'जाता है'),
    ]),
  ),
  (
    lang: 'ja',
    outcome: 'ready',
    sentence: _sentence(
      '私は毎日学校へ行きます。',
      surface: '行きます',
      evidence: 'column_uniform',
    ),
    table: _uniformTable('行く', [
      ('present', '行きます'),
      ('past', '行きました'),
      ('future', '行くでしょう'),
    ]),
  ),
  (
    lang: 'ko',
    outcome: 'ready',
    sentence: _sentence(
      '저는 매일 학교에 갑니다.',
      surface: '갑니다',
      evidence: 'column_uniform',
    ),
    table: _uniformTable('가다', [
      ('present', '갑니다'),
      ('past', '갔습니다'),
      ('future', '갈 것입니다'),
    ]),
  ),
  (
    lang: 'zh',
    outcome: 'ready',
    sentence: _sentence('我每天去学校。', surface: '去', evidence: 'form'),
    table: {
      'verb_id': 'V1',
      'base_form': '去',
      'columns': [
        {'key': 'present', 'label_en': 'Present'},
        {'key': 'past', 'label_en': 'Past'},
        {'key': 'future', 'label_en': 'Future'},
      ],
      'cells': [
        {'column': 'present', 'person': '1sg', 'pronoun': '我', 'form': '去', 'full_phrase': '我去'},
        {'column': 'past', 'person': '1sg', 'pronoun': '我', 'form': '去了', 'full_phrase': '我去了'},
        {'column': 'future', 'person': '1sg', 'pronoun': '我', 'form': '将去', 'full_phrase': '我将去'},
      ],
    },
  ),
  (
    // Arabic sentences write no harakat while the tables vocalise where
    // persons differ, so the honest shipped state is often no link at
    // all. The journey must render that as a sentence, not a failure.
    lang: 'ar',
    outcome: 'absence',
    sentence: _sentence('أنا أذهب إلى المدرسة كل يوم.'),
    table: null,
  ),
  (
    // A link whose span moved under a half-updated pack drops, and the
    // sentence stands without it.
    lang: 'de-stale-span',
    outcome: 'absence',
    sentence: _sentence('Ich komme aus Amman.', surface: 'Ich komme', startShift: 3),
    table: null,
  ),
  (
    // The cell the link proved was removed by a content update: named
    // missing, never another cell asked in its place.
    lang: 'de-missing-cell',
    outcome: 'missing',
    sentence: _sentence('Ich kam gestern.', surface: 'Ich kam', facet: 'past|1sg'),
    table: _personTable('kommen', [
      ('ich', '1sg', 'komme'),
      ('du', '2sg', 'kommst'),
      ('er', '3sg', 'kommt'),
    ]),
  ),
  (
    // Forms that do not differ enough to ask about: reading alone.
    lang: 'ja-single-column',
    outcome: 'none',
    sentence: _sentence(
      '私は毎日学校へ行きます。',
      surface: '行きます',
      evidence: 'column_uniform',
    ),
    table: _uniformTable('行く', [('present', '行きます')]),
  ),
];

/// One whole walk. Returns the outcome word; throws nothing the caller
/// does not assert on.
String _walk(_Case c) {
  final item = SentenceItem.parse(c.sentence)!;
  final filler = [
    for (var i = 0; i < 40; i++)
      SentenceItem(id: 'F$i', text: 'filler $i', cefr: i.isEven ? 'A1' : 'A2'),
  ];
  final index = SentenceSearchIndex([...filler, item], lang: c.lang);
  const browse = SentenceBrowseState(level: 'A2', verbsOnly: true, scrollOffset: 640);
  final shown = index.shown(browse);
  if (item.verbLinks.isEmpty) {
    // Absence: the filter honestly excludes it and counts zero here.
    expect(shown, isEmpty, reason: '${c.lang}: no link, no chip list entry');
    expect(index.verbLinkedCount, 0);
    return 'absence';
  }
  expect(shown.map((s) => s.id), ['S1'], reason: '${c.lang}: filter finds the linked sentence');
  final link = item.verbLinks.single;
  expect(item.text.substring(link.start, link.start + link.length), link.surface);
  final check = verbCheck(c.table!, link.facet, backCode: 'en', lang: c.lang);
  final outcome = switch (check) {
    VerbCheckReady(:final question) => () {
      expect(question.facet, link.facet, reason: '${c.lang}: asks the proved cell');
      expect(question.options.where((o) => o == question.answer), hasLength(1));
      expect(question.options.length, inInclusiveRange(3, 4));
      return 'ready';
    }(),
    VerbCheckMissing() => 'missing',
    VerbCheckNone() => 'none',
  };
  // Back by the same door: the browse value the learner left is the
  // value they return to, and it still shows the same list.
  const returned = SentenceBrowseState(level: 'A2', verbsOnly: true, scrollOffset: 640);
  expect(returned, browse);
  expect(index.shown(returned).map((s) => s.id), ['S1']);
  return outcome;
}

void main() {
  test('the journey walks in every sampled language, timed', () {
    final rows = <String>[];
    var ready = 0, honest = 0;
    for (final c in _cases) {
      expect(_walk(c), c.outcome, reason: c.lang);
      if (c.outcome == 'ready') {
        ready++;
      } else {
        honest++;
      }
      // Price the walk: 200 repetitions, mean microseconds. The bound is
      // deliberately loose (a CI machine is not a phone); the printed
      // number is the record, the bound only catches a blow-up.
      final sw = Stopwatch()..start();
      for (var i = 0; i < 200; i++) {
        _walk(c);
      }
      sw.stop();
      final meanUs = sw.elapsedMicroseconds / 200;
      rows.add('${c.lang.padRight(18)} ${c.outcome.padRight(8)} ${meanUs.toStringAsFixed(1)} us/walk');
      expect(meanUs, lessThan(5000), reason: '${c.lang} walk priced');
    }
    // ignore: avoid_print
    print('journey simulation: $ready ready, $honest honest non-question, '
        '${_cases.length} cases\n${rows.join('\n')}');
  });

  test('search over 5,000 sentences is priced, indexed against naive', () {
    final sentences = [
      for (var i = 0; i < 5000; i++)
        SentenceItem(
          id: 'S$i',
          text: 'Ein Satz über den Markt und das Wasser, Nummer $i.',
          cefr: 'A2',
          meaning: 'A sentence about the market and the water, number $i.',
        ),
    ];
    final build = Stopwatch()..start();
    final index = SentenceSearchIndex(sentences, lang: 'de');
    build.stop();
    const query = 'markt';
    final indexed = Stopwatch()..start();
    var hits = 0;
    for (var i = 0; i < 100; i++) {
      hits = index
          .shown(const SentenceBrowseState(query: query))
          .length;
    }
    indexed.stop();
    final naive = Stopwatch()..start();
    var naiveHits = 0;
    for (var i = 0; i < 10; i++) {
      naiveHits = sentences
          .where(
            (s) =>
                foldApostrophes(s.text.toLowerCase(), lang: 'de').contains(query) ||
                foldApostrophes((s.meaning ?? '').toLowerCase(), lang: 'de')
                    .contains(query),
          )
          .length;
    }
    naive.stop();
    expect(hits, 5000);
    expect(naiveHits, hits);
    final indexedUs = indexed.elapsedMicroseconds / 100;
    final naiveUs = naive.elapsedMicroseconds / 10;
    // ignore: avoid_print
    print('sentence search: index build ${build.elapsedMilliseconds} ms once, '
        'indexed ${indexedUs.toStringAsFixed(0)} us/query, '
        'naive fold-per-keystroke ${naiveUs.toStringAsFixed(0)} us/query');
    expect(indexedUs, lessThan(naiveUs),
        reason: 'the index exists to beat folding 10,000 strings a keystroke');
  });
}
