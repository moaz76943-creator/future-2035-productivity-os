import 'dart:isolate';
import 'dart:typed_data';

import 'pdf_bidi.dart';
import 'pdf_objects.dart';

/// Extracts the text of a PDF (no OCR: scanned pages without text give an
/// empty result). The work runs in a separate isolate so the screen never
/// freezes, and page by page so memory stays small.
abstract final class PdfText {
  static const maxBytes = 60 * 1024 * 1024;
  static const _maxChars = 4000000;

  /// Null when the file is encrypted or not a readable PDF; '' when it has no text.
  static Future<String?> extract(Uint8List bytes) {
    if (bytes.length > maxBytes) return Future<String?>.value();
    return Isolate.run(() => extractSync(bytes));
  }

  static String? extractSync(Uint8List bytes) {
    final PdfFile pdf;
    try {
      pdf = PdfFile(bytes);
    } on Object {
      return null;
    }
    if (pdf.encrypted) return null;
    final out = StringBuffer();
    final fonts = <int, _Font>{};
    for (final page in _pages(pdf)) {
      if (out.length > _maxChars) break;
      try {
        out
          ..write(_pageText(pdf, page, fonts))
          ..write('\n\n');
      } on Object {
        continue; // one damaged page does not lose the others
      }
    }
    return PdfBidi.fix(out.toString()).trim();
  }

  // ------------------------------------------------------------------ pages

  static List<Map<String, Object?>> _pages(PdfFile pdf) {
    final pages = <Map<String, Object?>>[];
    final seen = <int>{};
    void walk(Object? node, Map<String, Object?> inherited) {
      final ref = node is PdfRef ? node.number : -1;
      if (ref >= 0 && !seen.add(ref)) return;
      final d = pdf.resolve(node);
      if (d is! Map<String, Object?>) return;
      final merged = {...inherited, if (d['Resources'] != null) 'Resources': d['Resources']};
      final kids = pdf.resolve(d['Kids']);
      if (kids is List) {
        for (final k in kids) {
          walk(k, merged);
        }
      } else if (d['Contents'] != null) {
        pages.add({...d, 'Resources': merged['Resources']});
      }
    }

    for (final n in pdf.numbers) {
      final d = pdf.object(n);
      if (d is Map && d['Type'] is PdfName && (d['Type']! as PdfName).value == 'Pages' && d['Parent'] == null) {
        walk(PdfRef(n), const {});
      }
    }
    if (pages.isEmpty) {
      // No usable page tree: every page object, in file order.
      final all = pdf.numbers.toList()..sort();
      for (final n in all) {
        final d = pdf.object(n);
        if (d is Map<String, Object?> && d['Type'] is PdfName && (d['Type']! as PdfName).value == 'Page') {
          pages.add(d);
        }
      }
    }
    return pages;
  }

  static String _pageText(PdfFile pdf, Map<String, Object?> page, Map<int, _Font> cache) {
    final res = pdf.resolve(page['Resources']);
    final fontDict = res is Map ? pdf.resolve(res['Font']) : null;
    final byName = <String, _Font>{};
    if (fontDict is Map) {
      for (final e in fontDict.entries) {
        final ref = e.value;
        if (ref is PdfRef) {
          byName[e.key as String] = cache.putIfAbsent(ref.number, () => _Font.load(pdf, ref));
        }
      }
    }
    final contents = pdf.resolve(page['Contents']);
    final streams = <int>[
      if (page['Contents'] is PdfRef && contents is! List) (page['Contents']! as PdfRef).number,
      if (contents is List) for (final c in contents) if (c is PdfRef) c.number,
    ];
    final b = StringBuffer();
    for (final n in streams) {
      b
        ..write(_Content(byName).run(pdf.streamText(n) ?? ''))
        ..write('\n');
    }
    return b.toString();
  }
}

class _Font {
  _Font(this.map, this.twoByte);
  final Map<int, String>? map;
  final bool twoByte;

  static _Font load(PdfFile pdf, PdfRef ref) {
    final d = pdf.resolve(ref);
    if (d is! Map) return _Font(null, false);
    final type0 = d['Subtype'] is PdfName && (d['Subtype']! as PdfName).value == 'Type0';
    final tu = d['ToUnicode'];
    Map<int, String>? map;
    if (tu is PdfRef) {
      final text = pdf.streamText(tu.number);
      if (text != null) map = _cmap(text);
    }
    return _Font(map, type0);
  }

  static String _utf16(String hex) {
    final units = <int>[];
    for (var i = 0; i + 3 < hex.length + 1 && i + 4 <= hex.length; i += 4) {
      units.add(int.parse(hex.substring(i, i + 4), radix: 16));
    }
    return String.fromCharCodes(units);
  }

  static Map<int, String> _cmap(String text) {
    final map = <int, String>{};
    for (final m in RegExp(r'beginbfchar([\s\S]*?)endbfchar').allMatches(text)) {
      for (final p in RegExp(r'<([0-9a-fA-F]+)>\s*<([0-9a-fA-F]+)>').allMatches(m[1]!)) {
        map[int.parse(p[1]!, radix: 16)] = _utf16(p[2]!);
      }
    }
    for (final m in RegExp(r'beginbfrange([\s\S]*?)endbfrange').allMatches(text)) {
      for (final p in RegExp(r'<([0-9a-fA-F]+)>\s*<([0-9a-fA-F]+)>\s*(<[0-9a-fA-F]+>|\[[^\]]*\])').allMatches(m[1]!)) {
        final lo = int.parse(p[1]!, radix: 16);
        final hi = int.parse(p[2]!, radix: 16);
        if (hi - lo > 0xFFFF) continue;
        final dst = p[3]!;
        if (dst.startsWith('[')) {
          final items = RegExp(r'<([0-9a-fA-F]+)>').allMatches(dst).toList();
          for (var c = lo; c <= hi && c - lo < items.length; c++) {
            map[c] = _utf16(items[c - lo][1]!);
          }
        } else {
          final base = _utf16(dst.substring(1, dst.length - 1));
          if (base.isEmpty) continue;
          for (var c = lo; c <= hi; c++) {
            map[c] = base.substring(0, base.length - 1) + String.fromCharCode(base.codeUnitAt(base.length - 1) + (c - lo));
          }
        }
      }
    }
    return map;
  }

  String decode(String s) {
    final m = map;
    final b = StringBuffer();
    if (twoByte) {
      for (var i = 0; i + 1 < s.length; i += 2) {
        final code = (s.codeUnitAt(i) << 8) | s.codeUnitAt(i + 1);
        final t = m?[code];
        if (t != null) b.write(t);
      }
    } else {
      for (var i = 0; i < s.length; i++) {
        final code = s.codeUnitAt(i);
        b.write(m?[code] ?? (code >= 32 ? String.fromCharCode(code) : ''));
      }
    }
    return b.toString();
  }
}

/// Reads one content stream: text operators only.
class _Content {
  _Content(this.fonts);
  final Map<String, _Font> fonts;
  _Font _font = _Font(null, false);
  final _out = StringBuffer();
  double _y = 0;

  String run(String src) {
    final operands = <Object?>[];
    final r = _Tokens(src);
    while (true) {
      final t = r.next();
      if (t == null) break;
      if (t is _Op) {
        _apply(t.name, operands);
        operands.clear();
      } else {
        operands.add(t);
        if (operands.length > 64) operands.removeAt(0);
      }
    }
    return _out.toString();
  }

  void _newline() {
    if (_out.isNotEmpty && !_out.toString().endsWith('\n')) _out.write('\n');
  }

  void _show(Object? s) {
    if (s is String) _out.write(_font.decode(s));
  }

  void _apply(String op, List<Object?> a) {
    switch (op) {
      case 'Tf':
        if (a.isNotEmpty && a.first is PdfName) _font = fonts[(a.first! as PdfName).value] ?? _Font(null, false);
      case 'Tj':
        if (a.isNotEmpty) _show(a.last);
      case "'":
      case '"':
        _newline();
        if (a.isNotEmpty) _show(a.last);
      case 'TJ':
        if (a.isNotEmpty && a.last is List) {
          for (final e in a.last! as List) {
            if (e is String) {
              _show(e);
            } else if (e is num && e < -180) {
              _out.write(' ');
            }
          }
        }
      case 'Td':
      case 'TD':
        if (a.length >= 2 && a[1] is num) {
          if ((a[1]! as num).abs() > 0.5) {
            _newline();
          } else if (a[0] is num && (a[0]! as num) > 1) {
            _out.write(' ');
          }
        }
      case 'T*':
        _newline();
      case 'Tm':
        if (a.length >= 6 && a[5] is num) {
          final y = (a[5]! as num).toDouble();
          if ((y - _y).abs() > 1) _newline();
          _y = y;
        }
      case 'ET':
        _newline();
    }
  }
}

class _Op {
  const _Op(this.name);
  final String name;
}

/// Tokens of a content stream: operands (numbers, names, strings, arrays) and operators.
class _Tokens {
  _Tokens(this.s);
  final String s;
  int p = 0;

  Object? next() {
    while (p < s.length && s.codeUnitAt(p) <= 32) {
      p++;
    }
    if (p >= s.length) return null;
    final c = s[p];
    if (c == '%') {
      while (p < s.length && s[p] != '\n' && s[p] != '\r') {
        p++;
      }
      return next();
    }
    if (c == '[') {
      p++;
      final l = <Object?>[];
      while (true) {
        while (p < s.length && s.codeUnitAt(p) <= 32) {
          p++;
        }
        if (p >= s.length) return l;
        if (s[p] == ']') {
          p++;
          return l;
        }
        final t = next();
        if (t is _Op) continue;
        l.add(t);
      }
    }
    if (c == '(' || c == '<' && !s.startsWith('<<', p) || c == '/' || c == '<') {
      final obj = _Mini(s, p);
      final v = obj.read();
      p = obj.pos;
      return v;
    }
    final st = p;
    while (p < s.length && s.codeUnitAt(p) > 32 && !'()<>[]/%'.contains(s[p])) {
      p++;
    }
    if (p == st) {
      p++;
      return next();
    }
    final tok = s.substring(st, p);
    return num.tryParse(tok) ?? _Op(tok);
  }
}

/// Reads one name, string or dictionary token of a content stream.
class _Mini {
  _Mini(this.s, this.pos);
  final String s;
  int pos;

  Object? read() {
    final f = PdfFile.readValue(s, pos);
    pos = f.$2;
    return f.$1;
  }
}
