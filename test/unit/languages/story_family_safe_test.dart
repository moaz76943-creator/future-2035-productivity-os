import 'package:flutter_test/flutter_test.dart';
import 'package:future_os/features/languages/domain/record_access.dart';
import 'package:future_os/features/languages/domain/story_family_safe.dart';

/// Family-safe stories narrow the downloaded series to the beginner
/// ones a parent can preview. The witnesses are shaped like the built
/// packs (series_id, cefr_level, title, cast, setting, episodes of
/// title/body/questions), and the counts are the pilot's, measured on
/// the live packs before this was written: 642 of 1,043 series and
/// 3,210 of 5,616 episodes are eligible — eight series in each of 80
/// languages, two of the three Sinhala (si) series that exist — and
/// the 401 excluded are exactly the 241 B1 and 160 B2 series, by
/// reading load. No language is left with an empty family list.
Rec series({
  String cefr = 'A1',
  bool cast = true,
  bool setting = true,
  bool holed = false,
  String? titleEn,
  List<String>? values,
}) => {
  'series_id': 'ST-XX-$cefr-01',
  'lang': 'xx',
  'cefr_level': cefr,
  'title': 'The Clock Tower',
  if (titleEn != null) 'title_en': titleEn,
  if (values != null) 'values': values,
  if (setting) 'setting': 'A small town.',
  if (cast)
    'cast': [
      {'name': 'Mara', 'role': 'clock keeper'},
      {'name': 'Tom', 'role': 'her brother'},
    ],
  'episodes': [
    for (var n = 1; n <= 5; n++)
      {
        'episode': n,
        'title': 'Part $n',
        'body': holed && n == 3 ? '  ' : 'Body of part $n.',
        'questions': [
          {
            'question': 'Question of part $n?',
            'options': ['a', 'b', 'c'],
            'answer_index': 0,
          },
        ],
      },
  ],
};

void main() {
  group('isFamilySafeStory', () {
    test('beginner series with cast, setting and bodies are offered', () {
      expect(isFamilySafeStory(series()), isTrue);
      expect(isFamilySafeStory(series(cefr: 'A2')), isTrue);
      expect(familySafeExclusion(series()), isNull);
    });

    test('B1 and B2 leave by reading load, named as such', () {
      expect(
        familySafeExclusion(series(cefr: 'B1')),
        FamilySafeExclusion.readingLoad,
      );
      expect(
        familySafeExclusion(series(cefr: 'B2')),
        FamilySafeExclusion.readingLoad,
      );
      // A level the data does not state is not one this gate invents.
      final unstated = series()..remove('cefr_level');
      expect(familySafeExclusion(unstated), FamilySafeExclusion.readingLoad);
    });

    test('a series a parent cannot preview is absent', () {
      expect(
        familySafeExclusion(series(cast: false)),
        FamilySafeExclusion.notPreviewable,
      );
      expect(
        familySafeExclusion(series(setting: false)),
        FamilySafeExclusion.notPreviewable,
      );
      final unnamed = series();
      (unnamed['cast'] as List<dynamic>)[0] = {'role': 'clock keeper'};
      expect(
        familySafeExclusion(unnamed),
        FamilySafeExclusion.notPreviewable,
      );
    });

    test('a missing episode body is incomplete, not a story', () {
      expect(
        familySafeExclusion(series(holed: true)),
        FamilySafeExclusion.incomplete,
      );
      final empty = series()..['episodes'] = <Rec>[];
      expect(familySafeExclusion(empty), FamilySafeExclusion.incomplete);
    });

    test('refused scenarios are refused by shared metadata', () {
      for (final title in [
        'A dating story',
        'Wine at the harbour',
        'The casino night',
        'A prayer before dawn',
        'The concert hall',
        'A weapon in the shed',
        'Smoking behind the school',
      ]) {
        expect(
          familySafeExclusion(series(titleEn: title)),
          FamilySafeExclusion.refusedScenario,
          reason: title,
        );
      }
      expect(
        familySafeExclusion(series(values: ['romance'])),
        FamilySafeExclusion.refusedScenario,
      );
      // Refusal outranks reading load: the named reason is the
      // safety one even on a series that would leave anyway.
      expect(
        familySafeExclusion(series(cefr: 'B2', titleEn: 'A dating story')),
        FamilySafeExclusion.refusedScenario,
      );
    });

    test('whole tokens only: a barcode is not a bar', () {
      expect(
        isFamilySafeStory(series(titleEn: 'The barcode on the crate')),
        isTrue,
      );
      expect(
        isFamilySafeStory(series(titleEn: 'The songbird at the window')),
        isTrue,
      );
    });
  });
}
