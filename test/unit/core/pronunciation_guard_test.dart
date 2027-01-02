import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:future_os/core/text/pronunciation_guard.dart';

/// A pack from another source is the case this file exists for.
///
/// Our builder and the independent .gz audit refuse `pinyin` and its
/// sisters before anything ships, but until 2026-12-19 this guard knew
/// only the nine generic names, so an old pack carrying script
/// pronunciation would have reached the screen through whichever loader
/// fetched it. The refusals below matter as much as the strippings:
/// `pronoun` and `reading` are teaching fields, and `on`/`kun` belong to
/// the kanji checker in its own place.
void main() {
  test('all fourteen keys leave a record, at any depth and in any case', () {
    final verb = recordWithoutPronunciation({
      'verb_id': 'V0123',
      'pron': 'x',
      'cells': [
        {'pronoun': '我', 'form': '写', 'pinyin': 'xie', 'zhuyin': 'ㄒㄧㄝ'},
        {
          'pronoun': '你',
          'alternatives': [
            {'form': '寫', 'Pinyin': 'xie', 'Sound_Like': 'shyeh', 'IPA': 'x'},
          ],
        },
      ],
      'letters': [
        {
          'grapheme': '書',
          'romaji': 'sho',
          'furigana': 'しょ',
          'on': 'ショ',
          'kun': 'か',
        },
      ],
    });
    final cell0 = (verb['cells'] as List)[0] as Map;
    final alt =
        (((verb['cells'] as List)[1] as Map)['alternatives'] as List)[0] as Map;
    final letter = (verb['letters'] as List)[0] as Map;
    expect(verb.containsKey('pron'), isFalse);
    expect(cell0, {'pronoun': '我', 'form': '写'});
    expect(alt, {'form': '寫'});
    expect(letter, {'grapheme': '書', 'on': 'ショ', 'kun': 'か'});
  });

  test('compound names leave too, because another source writes those', () {
    final record = recordWithoutPronunciation({
      'id': 'W9',
      'word_transliteration': 'xie',
      'pinyin_text': 'xie',
      'ipa-en': 'x',
      'word_sound_like': 'shyeh',
      'sound_file': 'en/S0001.mp3',
      'digital_reading': '12',
    });
    expect(record, {
      'id': 'W9',
      'sound_file': 'en/S0001.mp3',
      'digital_reading': '12',
    });
  });

  test('teaching fields and mere mentions stay', () {
    final record = recordWithoutPronunciation({
      'id': 'NT-1',
      'pronoun_set': ['أنا'],
      'reading': 'اثنا عشر',
      'note': 'pinyin is a word in a value',
    });
    expect(record.length, 4);
    expect(record['reading'], 'اثنا عشر');
  });

  test('a clean body is byte for byte, a dirty one loses the script keys', () {
    const clean = '{"id": "W1",  "reading": "r", "n": 1.50}';
    expect(bodyWithoutPronunciation(clean), clean);
    final dirty = jsonDecode(
      bodyWithoutPronunciation(
        '{"id":"W1","pinyin":"xie","cells":[{"furigana":"x","form":"書"}]}',
      ),
    ) as Map<String, dynamic>;
    expect(dirty.containsKey('pinyin'), isFalse);
    expect((dirty['cells'] as List)[0], {'form': '書'});
    expect(bodyWithoutPronunciation('{nope'), '{nope');
  });
}
