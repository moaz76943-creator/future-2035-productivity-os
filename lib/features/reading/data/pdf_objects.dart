import 'dart:convert';
import 'dart:typed_data';

import '../../../core/files/zip_reader.dart' show inflateCapped;

class PdfName {
  const PdfName(this.value);
  final String value;
}

class PdfRef {
  const PdfRef(this.number);
  final int number;
}

/// Minimal PDF object reader: finds objects by scanning (no xref needed, so
/// damaged files still open), reads dictionaries, and unpacks Flate streams
/// and object streams. Strings are kept as Latin-1 text (one char per byte).
class PdfFile {
  /// Cap for one decoded stream. Extracted text stops at 4M characters, so
  /// an honest content/object/ToUnicode stream stays far below this.
  static const maxStreamBytes = 32 * 1024 * 1024;

  PdfFile(Uint8List bytes) : _s = latin1.decode(bytes) {
    _scan();
  }

  final String _s;
  final _starts = <int, int>{}; // object number -> offset after "obj"
  final _embedded = <int, (String, int)>{}; // object number -> (object stream text, offset)
  final _cache = <int, Object?>{};

  bool get encrypted => _s.contains('/Encrypt');
  Iterable<int> get numbers => _starts.keys.followedBy(_embedded.keys);

  void _scan() {
    for (final m in RegExp(r'(\d+)\s+\d+\s+obj\b').allMatches(_s)) {
      _starts[int.parse(m[1]!)] = m.end;
    }
    // Objects packed inside object streams (PDF 1.5+).
    for (final n in _starts.keys.toList()) {
      final d = object(n);
      if (d is Map && _name(d['Type']) == 'ObjStm') {
        final text = streamText(n);
        final count = d['N'];
        final first = d['First'];
        if (text == null || count is! int || first is! int) continue;
        final head = RegExp(r'\d+').allMatches(text.substring(0, first.clamp(0, text.length))).map((m) => int.parse(m[0]!)).toList();
        for (var i = 0; i + 1 < head.length && i < count * 2; i += 2) {
          _embedded[head[i]] = (text, first + head[i + 1]);
        }
      }
    }
  }

  /// One value of PDF syntax at [pos] in [s], and the position after it
  /// (used for the operands of content streams).
  static (Object?, int) readValue(String s, int pos) {
    final r = _Reader(s, pos);
    final v = r.value();
    return (v, r.pos);
  }

  static String? _name(Object? o) => o is PdfName ? o.value : null;

  /// The parsed object [n] (dictionary, array, number, ...), or null.
  Object? object(int n) {
    if (_cache.containsKey(n)) return _cache[n];
    Object? v;
    final at = _starts[n];
    if (at != null) {
      v = _Reader(_s, at).value();
    } else if (_embedded[n] case (final text, final off)) {
      v = _Reader(text, off).value();
    }
    return _cache[n] = v;
  }

  /// Follows a reference once.
  Object? resolve(Object? o) => o is PdfRef ? object(o.number) : o;

  /// Raw (decoded) bytes of stream object [n], or null.
  String? streamText(int n) {
    final at = _starts[n];
    final dict = object(n);
    if (at == null || dict is! Map) return null;
    final kw = _s.indexOf('stream', _skipDict(at));
    if (kw < 0) return null;
    var start = kw + 6;
    if (start < _s.length && _s.codeUnitAt(start) == 13) start++;
    if (start < _s.length && _s.codeUnitAt(start) == 10) start++;
    var end = -1;
    final len = resolve(dict['Length']);
    if (len is int && start + len <= _s.length && _s.startsWith('endstream', _skipSpaces(start + len))) {
      end = start + len;
    } else {
      end = _s.indexOf('endstream', start);
    }
    if (end < 0) return null;
    var data = latin1.encode(_s.substring(start, end));
    final filter = resolve(dict['Filter']);
    final filters = filter is List ? [for (final f in filter) _name(resolve(f))] : [_name(filter)];
    for (final f in filters.whereType<String>()) {
      switch (f) {
        case 'FlateDecode' || 'Fl':
          // Capped while inflating: a crafted stream must not expand
          // without bound (the whole book's text is capped far below this).
          final inflated = inflateCapped(data, maxStreamBytes, raw: false);
          if (inflated == null) return null;
          data = inflated;
        case 'ASCII85Decode' || 'A85':
          // 'z' expands one byte to four, so this needs the same cap.
          final decoded = _ascii85(data);
          if (decoded == null) return null;
          data = decoded;
        case 'ASCIIHexDecode' || 'AHx':
          data = _asciiHex(data);
        default:
          return null; // images, LZW, ...: no text we can read
      }
    }
    return latin1.decode(data, allowInvalid: true);
  }

  static Uint8List? _ascii85(Uint8List src) {
    final out = <int>[];
    final group = <int>[];
    void flush(int count) {
      var v = 0;
      for (var i = 0; i < 5; i++) {
        v = v * 85 + (i < group.length ? group[i] : 84);
      }
      for (var i = 0; i < count - 1; i++) {
        out.add((v >> (24 - 8 * i)) & 0xFF);
      }
    }

    for (var i = 0; i < src.length; i++) {
      if (out.length > maxStreamBytes) return null;
      final c = src[i];
      if (c == 0x7E) break; // "~>"
      if (c <= 32) continue;
      if (c == 0x7A && group.isEmpty) {
        out.addAll(const [0, 0, 0, 0]);
        continue;
      }
      group.add(c - 33);
      if (group.length == 5) {
        flush(5);
        group.clear();
      }
    }
    if (group.length > 1) flush(group.length);
    return Uint8List.fromList(out);
  }

  static Uint8List _asciiHex(Uint8List src) {
    final out = <int>[];
    int? hi;
    for (final c in src) {
      if (c == 0x3E) break;
      final v = int.tryParse(String.fromCharCode(c), radix: 16);
      if (v == null) continue;
      if (hi == null) {
        hi = v;
      } else {
        out.add(hi * 16 + v);
        hi = null;
      }
    }
    if (hi != null) out.add(hi * 16);
    return Uint8List.fromList(out);
  }

  int _skipSpaces(int i) {
    while (i < _s.length && _s.codeUnitAt(i) <= 32) {
      i++;
    }
    return i;
  }

  int _skipDict(int at) {
    final r = _Reader(_s, at)..value();
    return r.pos;
  }
}

/// Recursive-descent reader for PDF syntax.
class _Reader {
  _Reader(this.s, this.pos);
  final String s;
  int pos;

  bool _ws(int c) => c <= 32;
  bool _delim(int c) => '()<>[]{}/%'.contains(String.fromCharCode(c));

  void _skip() {
    while (pos < s.length) {
      final c = s.codeUnitAt(pos);
      if (_ws(c)) {
        pos++;
      } else if (c == 37) {
        while (pos < s.length && s.codeUnitAt(pos) != 10 && s.codeUnitAt(pos) != 13) {
          pos++;
        }
      } else {
        break;
      }
    }
  }

  Object? value() {
    _skip();
    if (pos >= s.length) return null;
    final c = s[pos];
    if (s.startsWith('<<', pos)) {
      pos += 2;
      final m = <String, Object?>{};
      while (true) {
        _skip();
        if (pos >= s.length || s.startsWith('>>', pos)) {
          pos += 2;
          return m;
        }
        final k = value();
        if (k is! PdfName) {
          if (pos >= s.length) return m;
          continue;
        }
        m[k.value] = value();
      }
    }
    if (c == '[') {
      pos++;
      final l = <Object?>[];
      while (true) {
        _skip();
        if (pos >= s.length) return l;
        if (s[pos] == ']') {
          pos++;
          return l;
        }
        l.add(value());
      }
    }
    if (c == '/') {
      final st = ++pos;
      while (pos < s.length && !_ws(s.codeUnitAt(pos)) && !_delim(s.codeUnitAt(pos))) {
        pos++;
      }
      return PdfName(s.substring(st, pos).replaceAllMapped(RegExp('#([0-9a-fA-F]{2})'), (m) => String.fromCharCode(int.parse(m[1]!, radix: 16))));
    }
    if (c == '(') return _literal();
    if (c == '<') return _hex();
    // number, reference "n g R", or keyword
    final st = pos;
    while (pos < s.length && !_ws(s.codeUnitAt(pos)) && !_delim(s.codeUnitAt(pos))) {
      pos++;
    }
    if (pos == st) {
      pos++; // stray delimiter
      return null;
    }
    final tok = s.substring(st, pos);
    final n = num.tryParse(tok);
    if (n == null) return tok == 'true' ? true : (tok == 'false' ? false : null);
    if (n is int) {
      final save = pos;
      final m = RegExp(r'\s+(\d+)\s+R(?![A-Za-z])').matchAsPrefix(s, pos);
      if (m != null) {
        pos = m.end;
        return PdfRef(n);
      }
      pos = save;
    }
    return n;
  }

  String _literal() {
    pos++;
    final b = StringBuffer();
    var depth = 1;
    while (pos < s.length) {
      final c = s[pos++];
      if (c == '\\' && pos < s.length) {
        final e = s[pos++];
        switch (e) {
          case 'n': b.write('\n');
          case 'r': b.write('\r');
          case 't': b.write('\t');
          case 'b': b.write('\b');
          case 'f': b.write('\f');
          case '\r': if (pos < s.length && s[pos] == '\n') pos++;
          case '\n': break;
          default:
            if (RegExp('[0-7]').hasMatch(e)) {
              var oct = e;
              while (oct.length < 3 && pos < s.length && RegExp('[0-7]').hasMatch(s[pos])) {
                oct += s[pos++];
              }
              b.writeCharCode(int.parse(oct, radix: 8) & 0xFF);
            } else {
              b.write(e);
            }
        }
      } else if (c == '(') {
        depth++;
        b.write(c);
      } else if (c == ')') {
        if (--depth == 0) break;
        b.write(c);
      } else {
        b.write(c);
      }
    }
    return b.toString();
  }

  String _hex() {
    final end = s.indexOf('>', pos);
    final raw = s.substring(pos + 1, end < 0 ? s.length : end).replaceAll(RegExp(r'\s'), '');
    pos = end < 0 ? s.length : end + 1;
    final even = raw.length.isOdd ? '${raw}0' : raw;
    final b = StringBuffer();
    for (var i = 0; i + 1 < even.length; i += 2) {
      b.writeCharCode(int.tryParse(even.substring(i, i + 2), radix: 16) ?? 0);
    }
    return b.toString();
  }
}
