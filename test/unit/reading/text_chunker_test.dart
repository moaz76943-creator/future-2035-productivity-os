import 'package:flutter_test/flutter_test.dart';
import 'package:future_os/features/reading/domain/chunk_list.dart';
import 'package:future_os/features/reading/domain/language_detect.dart';
import 'package:future_os/features/reading/domain/text_chunker.dart';
import 'package:future_os/features/reading/domain/text_cleaner.dart';

List<String> parts(PreparedText p, ReadMode m, {int n = 3}) {
  final c = p.chunks(m, wordsPerChunk: n);
  return [for (var i = 0; i < c.length; i++) p.text.substring(c.start(i), c.end(i))];
}

void main() {
  test('sentences ignore abbreviations, initials and decimals', () {
    final p = PreparedText('Dr. Smith paid 3.5 dollars. J. Doe left! Is it e.g. true? Yes.');
    expect(parts(p, ReadMode.sentence), [
      'Dr. Smith paid 3.5 dollars.',
      'J. Doe left!',
      'Is it e.g. true?',
      'Yes.',
    ]);
  });

  test('sentences in other scripts', () {
    final p = PreparedText('مرحبا بك؟ أنا بخير. 今日は晴れです。明日は雨です। यह हिंदी है। ok');
    expect(parts(p, ReadMode.sentence).length, 6);
  });

  test('phrases never join two sentences and share words evenly', () {
    final p = PreparedText('One two three four five. Six seven, eight nine ten eleven.');
    expect(parts(p, ReadMode.phrase), [
      'One two three',
      'four five.',
      'Six seven,',
      'eight nine',
      'ten eleven.',
    ]);
    expect(parts(p, ReadMode.phrase, n: 2).first, 'One two');
  });

  test('word mode skips punctuation-only tokens', () {
    final p = PreparedText('Hello — world !');
    expect(parts(p, ReadMode.word), ['Hello', 'world']);
  });

  test('Chinese without spaces is cut into words (fallback and native)', () {
    final fallback = PreparedText('我喜欢学习语言，今天很好。');
    expect(fallback.wordCount, greaterThan(3));
    final native = PreparedText('我喜欢学习', nativeBreaks: [1, 3, 5]);
    expect(parts(native, ReadMode.word), ['我', '喜欢', '学习']);
  });

  test('paragraph mode and indexAt keep the position between modes', () {
    final p = PreparedText('First line here.\n\nSecond paragraph has words.');
    expect(parts(p, ReadMode.paragraph).length, 2);
    final words = p.chunks(ReadMode.word);
    final offset = words.start(5);
    final sentences = p.chunks(ReadMode.sentence);
    expect(sentences.indexAt(offset), 1);
    expect(ChunkList.empty.indexAt(3), -1);
  });

  test('cleaner removes links, joins broken lines, keeps paragraphs', () {
    const raw = 'This is a bro-\nken line that goes on\nand on.  See https://x.io/a now.\n\n\nNew   para.\nSecond.';
    expect(TextCleaner.clean(raw), 'This is a broken line that goes on and on. See now.\n\nNew para.\nSecond.');
  });

  test('language detection by script and common words', () {
    expect(detectReadingLanguage('مرحبا بالعالم'), 'ar');
    expect(detectReadingLanguage('سلام چطوری گچ'), 'fa');
    expect(detectReadingLanguage('これは日本語です'), 'ja');
    expect(detectReadingLanguage('这是中文'), 'zh');
    expect(detectReadingLanguage('Привет мир'), 'ru');
    expect(detectReadingLanguage('Der Hund ist nicht in dem Haus und die Katze'), 'de');
    expect(detectReadingLanguage('The cat is in the house and it was good'), 'en');
  });
}
