import 'package:flutter_test/flutter_test.dart';
import 'package:future_os/features/languages/domain/listening_deep.dart';
import 'package:future_os/features/languages/domain/record_access.dart';

/// Deeper listening: the pool is every sentence, the ladder tightens
/// with the level, and the documented voice status only ever names an
/// absence. Measured on the shipped packs, derivation excludes nothing
/// in any of the 81 languages (docs/LISTENING_DEEP.md).
void main() {
  Rec sentence(String id, String level, String text) => {
    'sentence_id': id,
    'cefr_level': level,
    'topic': 'home',
    'text': text,
  };

  Rec dictation(String id, String sentenceId, {bool gap = false}) => {
    'item_id': id,
    'mode': 'dictation_full',
    'level': 'A1',
    'speak_text': 'old',
    'gap_variant': gap ? {'shown': 'a ____ b', 'answer': 'x'} : null,
    'replays': 3,
    'tts_status': 'DEVICE_PLUS_OPEN',
    'srs_ref': {'section': 'sentences', 'item_id': sentenceId},
  };

  test('every sentence becomes dictation, pack items keep their id', () {
    final pool = deriveListeningPool(
      contentCode: 'en',
      sentences: [
        sentence('S0002', 'B2', 'Hard one.'),
        sentence('S0001', 'A1', 'Easy one.'),
        sentence('S0003', 'A2', 'Middle one.'),
      ],
      listening: [dictation('dict_en_S0001', 'S0001', gap: true)],
    );
    expect(pool.map((r) => r.s('item_id')), [
      'dict_en_S0001',
      'dict_en_S0003',
      'dict_en_S0002',
    ]);
    expect(pool.first.nested('gap_variant')?.s('answer'), 'x');
    expect(pool[1]['gap_variant'], isNull);
    expect(pool[1].s('speak_text'), 'Middle one.');
    expect(dictationLevelCounts(pool), {'A1': 1, 'A2': 1, 'B1': 0, 'B2': 1});
  });

  test('without the sentences pack the pool is the pack, unchanged', () {
    final listening = [
      dictation('dict_en_S0001', 'S0001'),
      {'item_id': 'dlg1', 'mode': 'dialogue_listening', 'title': 'At home'},
    ];
    final pool = deriveListeningPool(
      contentCode: 'en',
      sentences: const [],
      listening: listening,
    );
    expect(pool.map((r) => r.s('item_id')), ['dict_en_S0001', 'dlg1']);
  });

  test('dialogue items survive derivation, after the dictation', () {
    final pool = deriveListeningPool(
      contentCode: 'ar',
      sentences: [sentence('S0001', 'A1', 'بيت كبير.')],
      listening: [
        {'item_id': 'dlg1', 'mode': 'dialogue_listening', 'title': 'في البيت'},
      ],
    );
    expect(pool.map((r) => r.s('mode')), ['dictation_full', 'dialogue_listening']);
  });

  test('a sentence with no level or no text is left out, not guessed', () {
    final pool = deriveListeningPool(
      contentCode: 'en',
      sentences: [
        sentence('S0001', 'C1', 'Too far.'),
        {'sentence_id': 'S0002', 'cefr_level': 'A1', 'text': '  '},
        sentence('S0003', 'A1', 'Kept.'),
      ],
      listening: const [],
    );
    expect(pool.map((r) => r.s('item_id')), ['dict_en_S0003']);
  });

  test('the replay ladder only tightens as the level rises', () {
    final budgets = [for (final l in dictationLevels) dictationReplayBudget[l]!];
    expect(budgets, [5, 4, 3, 2]);
    expect(dictationStartsWithGap('A1'), isTrue);
    expect(dictationStartsWithGap('A2'), isTrue);
    expect(dictationStartsWithGap('B1'), isFalse);
    expect(dictationStartsWithGap('B2'), isFalse);
    expect(dictationStartsWithGap(null), isFalse);
  });

  test('documented voice status names the four and the five', () {
    expect(documentedVoice('NO_FREE_VOICE_FOUND'), DocumentedVoice.noFreeVoice);
    expect(
      documentedVoice('ACCENT_MISMATCH_ONLY'),
      DocumentedVoice.accentMismatchOnly,
    );
    expect(documentedVoice('DEVICE_PLUS_OPEN'), DocumentedVoice.device);
    expect(documentedVoice('DEVICE_NO_OPEN_NEURAL'), DocumentedVoice.device);
    expect(documentedVoice(null), DocumentedVoice.unknown);
  });

  test('words are marked by the grading key, not by position', () {
    final words = dictationWords(
      'I live in a small house.',
      'house small a in live I',
      lang: 'en',
    );
    expect(words.every((w) => w.caught), isTrue);
    final missed = dictationWords(
      'I live in a small house.',
      'I live in a house',
      lang: 'en',
    );
    expect(
      missed.where((w) => !w.caught).map((w) => w.word),
      ['small'],
    );
  });

  test('Arabic vowel marks the key forgives are not shown missed', () {
    final words = dictationWords('أتمنى لك يوما سعيدا.', 'أتمنى لك يومًا سعيدا', lang: 'ar');
    expect(words.every((w) => w.caught), isTrue);
  });

  test('no-space scripts diff by character, spaces forgiven', () {
    final words = dictationWords('私は学生です。', '私は 学生 です', lang: 'ja');
    expect(words.map((w) => w.word), ['私', 'は', '学', '生', 'で', 'す']);
    expect(words.every((w) => w.caught), isTrue);
  });
}
