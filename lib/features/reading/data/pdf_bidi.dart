/// PDF files usually store right-to-left text in visual order (letters as
/// they look on the page, so each Arabic or Hebrew line comes out backwards).
/// This puts such lines back in reading order. It first checks which order
/// the file uses: letters that only occur at the end of a word (ة ى and the
/// Hebrew final forms) show whether words are stored forwards or backwards.
abstract final class PdfBidi {
  static final _rtl = RegExp('[֐-׿؀-ۿݐ-ݿיִ-﷿ﹰ-﻿]');
  static final _rtlRun = RegExp('[֐-׿؀-ۿݐ-ݿיִ-﷿ﹰ-﻿]+(?: +[֐-׿؀-ۿݐ-ݿיִ-﷿ﹰ-﻿]+)*');
  static const _finals = 'ةىךםןףץ';

  static String fix(String text) {
    if (!_rtl.hasMatch(text) || !_looksVisual(text)) return text;
    return text.split('\n').map(_line).join('\n');
  }

  static bool _looksVisual(String text) {
    var starts = 0;
    var ends = 0;
    for (final w in text.split(RegExp(r'\s+'))) {
      if (w.length < 2) continue;
      if (_finals.contains(w[0])) starts++;
      if (_finals.contains(w[w.length - 1])) ends++;
    }
    return starts >= ends;
  }

  static String _line(String line) {
    var rtl = 0;
    var other = 0;
    for (final r in line.runes) {
      final c = String.fromCharCode(r);
      if (_rtl.hasMatch(c)) {
        rtl++;
      } else if (c.toLowerCase() != c.toUpperCase()) {
        other++;
      }
    }
    if (rtl == 0) return line;
    if (rtl >= other) {
      // Whole line is backwards; numbers and Latin words inside stay forwards.
      final reversed = String.fromCharCodes(line.runes.toList().reversed);
      return reversed.replaceAllMapped(RegExp(r'[A-Za-z0-9]+'), (m) => String.fromCharCodes(m[0]!.runes.toList().reversed));
    }
    return line.replaceAllMapped(_rtlRun, (m) => String.fromCharCodes(m[0]!.runes.toList().reversed));
  }
}
