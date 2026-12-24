/// Writing-system helpers for the reading studio.
enum TextScript { latin, arabic, cyrillic, cjk, thai, other }

abstract final class TextScripts {
  /// Languages (ISO 639-1/3 code) whose text carries no spaces between words.
  static const unspaced = {'zh', 'ja', 'th', 'lo', 'km', 'my'};

  static bool isUnspacedRune(int r) =>
      r >= 0x3040 && r <= 0x30FF || // kana
      r >= 0x3400 && r <= 0x9FFF || // han
      r >= 0xF900 && r <= 0xFAFF ||
      r >= 0x0E00 && r <= 0x0EFF || // thai, lao
      r >= 0x1000 && r <= 0x109F || // myanmar
      r >= 0x1780 && r <= 0x17FF; // khmer

  static bool isCjkRune(int r) =>
      r >= 0x3040 && r <= 0x30FF || r >= 0x3400 && r <= 0x9FFF || r >= 0xF900 && r <= 0xFAFF;

  static TextScript of(String text) {
    var latin = 0, arabic = 0, cyr = 0, cjk = 0, thai = 0, other = 0;
    var seen = 0;
    for (final r in text.runes) {
      if (seen > 600) break;
      if (r >= 0x41 && r <= 0x24F) {
        latin++;
      } else if (r >= 0x0600 && r <= 0x06FF || r >= 0x0750 && r <= 0x077F || r >= 0xFB50 && r <= 0xFDFF) {
        arabic++;
      } else if (r >= 0x0400 && r <= 0x04FF) {
        cyr++;
      } else if (isCjkRune(r)) {
        cjk++;
      } else if (r >= 0x0E00 && r <= 0x0EFF) {
        thai++;
      } else if (r > 0x2FF) {
        other++;
      } else {
        continue;
      }
      seen++;
    }
    final best = [
      (latin, TextScript.latin),
      (arabic, TextScript.arabic),
      (cyr, TextScript.cyrillic),
      (cjk, TextScript.cjk),
      (thai, TextScript.thai),
      (other, TextScript.other),
    ].reduce((a, b) => a.$1 >= b.$1 ? a : b);
    return best.$1 == 0 ? TextScript.latin : best.$2;
  }

  /// True when the text of language [tag] flows right to left.
  ///
  /// [rtlKeys] holds direction keys (`languageCode[-scriptCode]`), because
  /// a bare code cannot answer for Punjabi: `pa` is Gurmukhi, `pa-Arab-PK`
  /// is Shahmukhi. The script of the text itself still has the last word,
  /// so a text pasted without a language, or under the wrong one, is not
  /// laid out backwards.
  static bool isRtlText(String text, Set<String> rtlKeys, String tag) {
    final parts = tag.split(RegExp('[-_]'));
    final language = parts.first.toLowerCase();
    final script = parts.skip(1).where((p) => p.length == 4).firstOrNull;
    if (script != null) {
      final key = '$language-${script[0].toUpperCase()}${script.substring(1).toLowerCase()}';
      if (rtlKeys.contains(key)) return true;
      if (of(text) != TextScript.arabic) return false;
    } else if (rtlKeys.contains(language)) {
      return true;
    }
    return of(text) == TextScript.arabic;
  }
}
