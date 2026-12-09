import 'dart:typed_data';

import 'text_script.dart';

/// Finds the words of a text. Words are runs without spaces, punctuation stays
/// attached (the voice needs it for intonation). Scripts written without
/// spaces (Chinese, Japanese, Thai, Lao, Khmer, Myanmar) are cut at the
/// boundaries given by the phone's own segmenter ([nativeBreaks], ICU), or by
/// a simple script-based rule when none are available.
abstract final class WordScanner {
  static bool isSpace(int c) =>
      c <= 0x20 || c == 0xA0 || c == 0x85 || c >= 0x2000 && c <= 0x200A ||
      c == 0x2028 || c == 0x2029 || c == 0x202F || c == 0x3000;

  static bool _isCjkPunct(int c) =>
      c == 0x3001 || c == 0x3002 || c == 0xFF0C || c == 0xFF01 || c == 0xFF1F ||
      c == 0xFF1B || c == 0xFF1A || c == 0x17D4 || c == 0x17D5 || c == 0x104A || c == 0x104B;

  static bool _isHan(int c) => c >= 0x3400 && c <= 0x9FFF || c >= 0xF900 && c <= 0xFAFF;
  static bool _isKana(int c) => c >= 0x3040 && c <= 0x30FF;

  static final _letter = RegExp(r'[\p{L}\p{N}]', unicode: true);

  /// True when [s] holds at least one letter or digit (not just punctuation).
  static bool hasLetter(String s) => _letter.hasMatch(s);

  /// Flat `[start, end, ...]` offsets of the words in [text].
  static Int32List scan(String text, {List<int>? nativeBreaks}) {
    final out = <int>[];
    final n = text.length;
    var i = 0;
    var bp = 0;
    while (i < n) {
      while (i < n && isSpace(text.codeUnitAt(i))) {
        i++;
      }
      if (i >= n) break;
      final ts = i;
      var unspaced = false;
      while (i < n && !isSpace(text.codeUnitAt(i))) {
        if (!unspaced && TextScripts.isUnspacedRune(text.codeUnitAt(i))) unspaced = true;
        i++;
      }
      final te = i;
      if (!unspaced) {
        out..add(ts)..add(te);
        continue;
      }
      final cuts = <int>{};
      if (nativeBreaks != null) {
        while (bp < nativeBreaks.length && nativeBreaks[bp] <= ts) {
          bp++;
        }
        while (bp < nativeBreaks.length && nativeBreaks[bp] < te) {
          cuts.add(nativeBreaks[bp++]);
        }
      } else {
        for (var k = ts; k < te - 1; k++) {
          final a = text.codeUnitAt(k);
          final b = text.codeUnitAt(k + 1);
          if (_isHan(a) || _isHan(b) && !_isHan(a) || _isKana(a) != _isKana(b) || (k - ts + 1) % 6 == 0) {
            cuts.add(k + 1);
          }
        }
      }
      for (var k = ts; k < te; k++) {
        if (_isCjkPunct(text.codeUnitAt(k))) cuts.add(k + 1);
      }
      final sorted = cuts.where((c) => c > ts && c < te).toList()..sort();
      var from = ts;
      for (final c in sorted) {
        out..add(from)..add(c);
        from = c;
      }
      out..add(from)..add(te);
    }
    return Int32List.fromList(out);
  }
}
