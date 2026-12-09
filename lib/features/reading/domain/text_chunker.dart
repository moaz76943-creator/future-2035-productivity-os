import 'dart:typed_data';

import 'chunk_list.dart';
import 'sentence_splitter.dart';
import 'word_scanner.dart';

/// How the text is cut into read-aloud units.
enum ReadMode { word, phrase, sentence, paragraph }

/// A text prepared for reading: every unit list is built once from the same
/// text, so switching the mode keeps the position (an offset in [text]).
class PreparedText {
  PreparedText(this.text, {List<int>? nativeBreaks})
    : words = WordScanner.scan(text, nativeBreaks: nativeBreaks),
      sentences = SentenceSplitter.split(text);

  final String text;
  final Int32List words;
  final Int32List sentences;
  final _cache = <(ReadMode, int), ChunkList>{};

  int get wordCount => words.length ~/ 2;

  /// The word (as written, with its punctuation trimmed) and the sentence
  /// around [offset], for the long-press menu.
  ({String word, String sentence}) around(int offset) {
    String pick(Int32List list) {
      final c = ChunkList(list);
      if (c.isEmpty) return '';
      final i = c.indexAt(offset);
      return text.substring(c.start(i), c.end(i));
    }

    final word = pick(words).replaceAll(RegExp(r'^[\p{P}\p{S}]+|[\p{P}\p{S}]+$', unicode: true), '');
    return (word: word, sentence: pick(sentences).trim());
  }

  /// Units for [mode]; [wordsPerChunk] only matters for [ReadMode.phrase].
  ChunkList chunks(ReadMode mode, {int wordsPerChunk = 3}) {
    final n = mode == ReadMode.phrase ? wordsPerChunk.clamp(1, 50) : 0;
    return _cache.putIfAbsent((mode, n), () => _build(mode, n));
  }

  ChunkList _build(ReadMode mode, int n) {
    switch (mode) {
      case ReadMode.word:
        final out = <int>[];
        for (var i = 0; i < words.length; i += 2) {
          if (WordScanner.hasLetter(text.substring(words[i], words[i + 1]))) {
            out..add(words[i])..add(words[i + 1]);
          }
        }
        return ChunkList(Int32List.fromList(out));
      case ReadMode.sentence:
        return ChunkList(sentences);
      case ReadMode.phrase:
        return ChunkList(_phrases(n));
      case ReadMode.paragraph:
        return ChunkList(_paragraphs());
    }
  }

  static const _clauseEnd = ',;:،؛、，；：—–';

  /// Groups of about [n] words that never cross a sentence end and prefer to
  /// stop at commas; the words of each clause are shared out evenly so no
  /// group is left with a lone word.
  Int32List _phrases(int n) {
    final out = <int>[];
    var w = 0; // index into words (pairs)
    final total = words.length ~/ 2;
    for (var s = 0; s < sentences.length; s += 2) {
      final sEnd = sentences[s + 1];
      final clause = <int>[]; // word pair indexes of the current clause
      void flush() {
        if (clause.isEmpty) return;
        final groups = (clause.length / n).ceil();
        final base = clause.length ~/ groups;
        final extra = clause.length % groups;
        var at = 0;
        for (var g = 0; g < groups; g++) {
          final size = base + (g < extra ? 1 : 0);
          out..add(words[2 * clause[at]])..add(words[2 * clause[at + size - 1] + 1]);
          at += size;
        }
        clause.clear();
      }

      while (w < total && words[2 * w] < sentences[s]) {
        w++;
      }
      while (w < total && words[2 * w] < sEnd) {
        final a = words[2 * w];
        final b = words[2 * w + 1];
        if (WordScanner.hasLetter(text.substring(a, b))) {
          clause.add(w);
          if (_clauseEnd.contains(text[b - 1])) flush();
        }
        w++;
      }
      flush();
    }
    return Int32List.fromList(out);
  }

  static const _maxParagraph = 1500;

  /// Paragraphs (blank-line separated, or line by line when the text has no
  /// blank lines); very long ones are cut at sentence ends.
  Int32List _paragraphs() {
    final out = <int>[];
    final byBlank = text.contains('\n\n');
    final sep = RegExp(byBlank ? r'\n\s*\n' : r'\n');
    var from = 0;
    void add(int a, int b) {
      while (a < b && WordScanner.isSpace(text.codeUnitAt(a))) {
        a++;
      }
      while (b > a && WordScanner.isSpace(text.codeUnitAt(b - 1))) {
        b--;
      }
      if (b <= a || !WordScanner.hasLetter(text.substring(a, b))) return;
      if (b - a <= _maxParagraph) {
        out..add(a)..add(b);
        return;
      }
      var cutFrom = a;
      for (var s = 0; s < sentences.length; s += 2) {
        if (sentences[s] < a || sentences[s + 1] > b) continue;
        if (sentences[s + 1] - cutFrom >= _maxParagraph) {
          if (sentences[s] > cutFrom) {
            out..add(cutFrom)..add(sentences[s]);
            cutFrom = sentences[s];
          }
        }
      }
      out..add(cutFrom)..add(b);
    }

    for (final m in sep.allMatches(text)) {
      add(from, m.start);
      from = m.end;
    }
    add(from, text.length);
    return Int32List.fromList(out);
  }
}
