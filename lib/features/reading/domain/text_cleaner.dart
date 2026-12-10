/// "Smart Text Cleaner": removes junk from pasted or imported text and keeps
/// paragraphs and punctuation. Pure Dart, no Flutter.
abstract final class TextCleaner {
  static final _url = RegExp(r'(?:https?://|www\.)\S+', caseSensitive: false);
  static final _invisible = RegExp('[­​‌‍⁠﻿]');
  static final _spaces = RegExp(r'[ \t  -  　]+');
  static final _enders = RegExp('[.!?؟।。！？‼…۔։።។။:;"”»)\\]]\$');
  static final _cjk = RegExp(
    r'[぀-ヿ㐀-鿿豈-﫿฀-໿က-႟ក-៿]',
  );

  /// Cleaned copy of [input]: no links, no stray spaces, lines of the same
  /// paragraph joined, blank lines kept as paragraph breaks.
  static String clean(String input) {
    var s = input.replaceAll('\r\n', '\n').replaceAll('\r', '\n');
    s = s.replaceAll(_invisible, '').replaceAll(_url, ' ').replaceAll(_spaces, ' ');
    final paragraphs = <String>[];
    var lines = <String>[];
    void flush() {
      if (lines.isEmpty) return;
      paragraphs.add(_join(lines));
      lines = <String>[];
    }

    for (final raw in s.split('\n')) {
      final line = raw.trim();
      if (line.isEmpty) {
        flush();
      } else {
        lines.add(line);
      }
    }
    flush();
    return paragraphs.where((p) => p.isNotEmpty).join('\n\n');
  }

  /// Lines of one paragraph: a line that does not end a sentence continues on
  /// the next one (broken PDF lines); a finished line keeps its line break.
  static String _join(List<String> lines) {
    final out = StringBuffer(lines.first);
    for (var i = 1; i < lines.length; i++) {
      final prev = lines[i - 1];
      final next = lines[i];
      if (_enders.hasMatch(prev)) {
        out.write('\n');
      } else if (prev.endsWith('-') && prev.length > 1 && _isLower(next)) {
        // "exam-\nple" -> "example"
        final text = out.toString();
        out
          ..clear()
          ..write(text.substring(0, text.length - 1));
      } else if (_cjk.hasMatch(prev[prev.length - 1]) && _cjk.hasMatch(next[0])) {
        // Scripts written without spaces: join directly.
      } else {
        out.write(' ');
      }
      out.write(next);
    }
    return out.toString();
  }

  static bool _isLower(String s) {
    final c = s[0];
    return c != c.toUpperCase() && c == c.toLowerCase();
  }
}
