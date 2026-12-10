import 'dart:typed_data';

import '../../../core/files/zip_reader.dart';
import 'text_formats.dart';

/// One chapter of a book.
class EpubChapter {
  const EpubChapter(this.title, this.text);
  final String title;
  final String text;
}

/// Reads the chapters of an .epub in reading order (spine).
abstract final class EpubText {
  static List<EpubChapter> chapters(Uint8List bytes) {
    final zip = ZipReader.open(bytes);
    if (zip == null) return const [];
    final container = zip.readText('META-INF/container.xml') ?? '';
    final opfPath = RegExp(r'full-path="([^"]+)"').firstMatch(container)?.group(1);
    if (opfPath == null) return const [];
    final opf = zip.readText(opfPath);
    if (opf == null) return const [];
    final base = opfPath.contains('/') ? opfPath.substring(0, opfPath.lastIndexOf('/') + 1) : '';

    final manifest = <String, String>{};
    for (final m in RegExp(r'<item\b[^>]*>').allMatches(opf)) {
      final tag = m.group(0)!;
      final id = _attr(tag, 'id');
      final href = _attr(tag, 'href');
      if (id != null && href != null) manifest[id] = Uri.decodeFull(href);
    }
    final out = <EpubChapter>[];
    for (final m in RegExp(r'<itemref\b[^>]*>').allMatches(opf)) {
      final href = manifest[_attr(m.group(0)!, 'idref')];
      if (href == null) continue;
      final path = _join(base, href.split('#').first);
      final xhtml = zip.readText(path);
      if (xhtml == null) continue;
      final title = TextFormats.html(
        RegExp(r'<h[1-3][^>]*>([\s\S]*?)</h[1-3]>', caseSensitive: false).firstMatch(xhtml)?.group(1) ?? '',
      ).replaceAll(RegExp(r'\s+'), ' ').trim();
      final text = TextFormats.html(xhtml).trim();
      if (text.length < 2) continue;
      out.add(EpubChapter(title.isEmpty ? '${out.length + 1}' : title, text));
    }
    return out;
  }

  static String? _attr(String tag, String name) =>
      RegExp('\\b$name="([^"]*)"').firstMatch(tag)?.group(1);

  static String _join(String base, String rel) {
    final parts = <String>[...base.split('/').where((p) => p.isNotEmpty)];
    for (final p in rel.split('/')) {
      if (p == '..') {
        if (parts.isNotEmpty) parts.removeLast();
      } else if (p != '.' && p.isNotEmpty) {
        parts.add(p);
      }
    }
    return parts.join('/');
  }
}
