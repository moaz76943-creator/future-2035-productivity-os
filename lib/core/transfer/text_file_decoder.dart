import 'dart:convert';
import 'dart:typed_data';

/// Turns the bytes of a text file into a string whatever program saved it:
/// UTF-8 (with or without a BOM), UTF-16 (Excel's "Unicode text"), and the old
/// Windows code pages that Arabic and Western Excel still write for CSV.
abstract final class TextFileDecoder {
  static String decode(Uint8List b) {
    if (b.length >= 3 && b[0] == 0xEF && b[1] == 0xBB && b[2] == 0xBF) {
      return const Utf8Decoder(allowMalformed: true).convert(b, 3);
    }
    if (b.length >= 2 && b[0] == 0xFF && b[1] == 0xFE) return _utf16(b, 2, little: true);
    if (b.length >= 2 && b[0] == 0xFE && b[1] == 0xFF) return _utf16(b, 2, little: false);
    try {
      return const Utf8Decoder().convert(b);
    } on FormatException {
      return _windows(b);
    }
  }

  static String _utf16(Uint8List b, int start, {required bool little}) {
    final units = <int>[];
    for (var i = start; i + 1 < b.length; i += 2) {
      units.add(little ? b[i] | (b[i + 1] << 8) : (b[i] << 8) | b[i + 1]);
    }
    return String.fromCharCodes(units);
  }

  /// Not UTF-8: Windows-1256 when the high bytes are mostly Arabic letters
  /// (0xC1-0xED), otherwise Windows-1252 / Latin-1.
  static String _windows(Uint8List b) {
    var high = 0, arabic = 0;
    for (final x in b) {
      if (x >= 0x80) {
        high++;
        if (x >= 0xC1 && x <= 0xED) arabic++;
      }
    }
    final useArabic = high > 0 && arabic * 10 >= high * 3;
    final out = StringBuffer();
    for (final x in b) {
      out.write(x < 0x80 ? String.fromCharCode(x) : (useArabic ? _cp1256[x - 0x80] : _cp1252(x)));
    }
    return out.toString();
  }

  static String _cp1252(int x) => x >= 0x80 && x <= 0x9F
      ? (_cp1252High[x - 0x80] == 0 ? '\u{FFFD}' : String.fromCharCode(_cp1252High[x - 0x80]))
      : String.fromCharCode(x);

  static const _cp1252High = [
    0x20AC,
    0,
    0x201A,
    0x0192,
    0x201E,
    0x2026,
    0x2020,
    0x2021,
    0x02C6,
    0x2030,
    0x0160,
    0x2039,
    0x0152,
    0,
    0x017D,
    0,
    0,
    0x2018,
    0x2019,
    0x201C,
    0x201D,
    0x2022,
    0x2013,
    0x2014,
    0x02DC,
    0x2122,
    0x0161,
    0x203A,
    0x0153,
    0,
    0x017E,
    0x0178,
  ];

  /// Characters of bytes 0x80-0xFF in Windows-1256, as a list of 128 strings.
  static final List<String> _cp1256 = [for (final c in _cp1256Text.runes) String.fromCharCode(c)];

  static const _cp1256Text =
      '\u{20AC}\u{67E}\u{201A}\u{192}\u{201E}\u{2026}\u{2020}\u{2021}'
      '\u{2C6}\u{2030}\u{679}\u{2039}\u{152}\u{686}\u{698}\u{688}'
      '\u{6AF}\u{2018}\u{2019}\u{201C}\u{201D}\u{2022}\u{2013}\u{2014}'
      '\u{6A9}\u{2122}\u{691}\u{203A}\u{153}\u{200C}\u{200D}\u{6BA}'
      '\u{A0}\u{60C}\u{A2}\u{A3}\u{A4}\u{A5}\u{A6}\u{A7}'
      '\u{A8}\u{A9}\u{6BE}\u{AB}\u{AC}\u{AD}\u{AE}\u{AF}'
      '\u{B0}\u{B1}\u{B2}\u{B3}\u{B4}\u{B5}\u{B6}\u{B7}'
      '\u{B8}\u{B9}\u{61B}\u{BB}\u{BC}\u{BD}\u{BE}\u{61F}'
      '\u{6C1}\u{621}\u{622}\u{623}\u{624}\u{625}\u{626}\u{627}'
      '\u{628}\u{629}\u{62A}\u{62B}\u{62C}\u{62D}\u{62E}\u{62F}'
      '\u{630}\u{631}\u{632}\u{633}\u{634}\u{635}\u{636}\u{D7}'
      '\u{637}\u{638}\u{639}\u{63A}\u{640}\u{641}\u{642}\u{643}'
      '\u{E0}\u{644}\u{E2}\u{645}\u{646}\u{647}\u{648}\u{E7}'
      '\u{E8}\u{E9}\u{EA}\u{EB}\u{649}\u{64A}\u{EE}\u{EF}'
      '\u{64B}\u{64C}\u{64D}\u{64E}\u{F4}\u{64F}\u{650}\u{F7}'
      '\u{651}\u{F9}\u{652}\u{FB}\u{FC}\u{200E}\u{200F}\u{6D2}';
}
