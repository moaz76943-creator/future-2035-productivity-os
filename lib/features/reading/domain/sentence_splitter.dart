import 'dart:typed_data';

import 'word_scanner.dart';

/// Splits text into sentences for every writing system the phone can speak.
abstract final class SentenceSplitter {
  /// Terminators that need no space after them (scripts without spaces).
  static const _open = '。！？‼⁇。։።។။';

  /// Terminators that end a sentence when followed by a space or the end.
  static const _spaced = '.!?؟।…۔．';

  static const _closers = '"\'”’»)]」』›）';

  /// Common abbreviations (lower case, without the dot) that do not end a sentence.
  static const abbreviations = {
    'mr', 'mrs', 'ms', 'dr', 'prof', 'sr', 'jr', 'st', 'vs', 'etc', 'no', 'inc', 'ltd', 'co',
    'corp', 'approx', 'fig', 'mt', 'gen', 'col', 'lt', 'sgt', 'capt', 'rev', 'hon', 'dept',
    'est', 'vol', 'ed', 'cf', 'al', 'ca', 'sra', 'sres', 'srta', 'dna', 'dott', 'sig', 'mme',
    'mlle', 'bld', 'ave', 'blvd', 'jan', 'feb', 'mar', 'apr', 'jun', 'jul', 'aug', 'sep',
    'sept', 'oct', 'nov', 'dec',
  };

  static bool _isLetter(String ch) => ch != ch.toUpperCase() || ch != ch.toLowerCase();
  static bool _isUpper(String ch) => ch != ch.toLowerCase();
  static bool _isLower(String ch) => ch != ch.toUpperCase();

  /// Flat `[start, end, ...]` offsets of the sentences in [text].
  static Int32List split(String text) {
    final out = <int>[];
    final n = text.length;
    var start = 0;

    void emit(int from, int to) {
      var a = from;
      var b = to;
      while (a < b && WordScanner.isSpace(text.codeUnitAt(a))) {
        a++;
      }
      while (b > a && WordScanner.isSpace(text.codeUnitAt(b - 1))) {
        b--;
      }
      if (b > a && WordScanner.hasLetter(text.substring(a, b))) out..add(a)..add(b);
    }

    var i = 0;
    while (i < n) {
      final ch = text[i];
      if (ch == '\n') {
        emit(start, i);
        start = i + 1;
        i++;
        continue;
      }
      final open = _open.contains(ch);
      if (!open && !_spaced.contains(ch)) {
        i++;
        continue;
      }
      var j = i + 1;
      while (j < n && (_spaced.contains(text[j]) || _open.contains(text[j]) || _closers.contains(text[j]))) {
        j++;
      }
      final atEnd = j >= n || WordScanner.isSpace(text.codeUnitAt(j));
      if (open) {
        emit(start, j);
        start = j;
      } else if (atEnd && !_continues(text, i, j)) {
        emit(start, j);
        start = j;
      }
      i = j;
    }
    emit(start, n);
    return Int32List.fromList(out);
  }

  /// True when the dot at [i] does not end the sentence (abbreviation,
  /// initial, "e.g.", or the next sentence starts in lower case).
  static bool _continues(String text, int i, int j) {
    final ch = text[i];
    if (ch != '.' && ch != '．') return false;
    if (j - i > 1 && text.substring(i, j).replaceAll('.', '').isNotEmpty) return false;
    var k = i - 1;
    while (k >= 0 && _isLetter(text[k])) {
      k--;
    }
    final word = text.substring(k + 1, i);
    if (word.isEmpty) return false;
    if (abbreviations.contains(word.toLowerCase())) return true;
    final dotted = k >= 0 && text[k] == '.';
    if (word.length == 1 && (dotted || _isUpper(word))) return true; // "e.g.", "J. Smith"
    var m = j;
    while (m < text.length && WordScanner.isSpace(text.codeUnitAt(m)) && text[m] != '\n') {
      m++;
    }
    if (m < text.length && text[m] != '\n' && _isLower(text[m]) && _isLetter(text[m])) return true;
    return false;
  }
}
