/// Plain-text extraction from markup formats (Markdown, subtitles, HTML).
/// Pure functions, safe to run in an isolate.
abstract final class TextFormats {
  // ------------------------------------------------------------- Markdown

  static String markdown(String md) {
    var s = md.replaceAll('\r\n', '\n').replaceAll('\r', '\n');
    s = s.replaceAll(RegExp(r'^---\n[\s\S]*?\n---\n'), ''); // front matter
    s = s.replaceAllMapped(RegExp(r'```[^\n]*\n([\s\S]*?)```'), (m) => m[1]!);
    s = s.replaceAll(RegExp(r'!\[[^\]]*\]\([^)]*\)'), '');
    s = s.replaceAllMapped(RegExp(r'\[([^\]]*)\]\([^)]*\)'), (m) => m[1]!);
    s = s.replaceAllMapped(RegExp(r'\[\[([^\]|]*)(?:\|([^\]]*))?\]\]'), (m) => m[2] ?? m[1]!);
    s = s.replaceAll(RegExp(r'<[^>\n]+>'), '');
    final lines = <String>[];
    for (var line in s.split('\n')) {
      line = line.replaceFirst(RegExp(r'^\s{0,3}#{1,6}\s*'), '');
      line = line.replaceFirst(RegExp(r'^\s*>+\s?'), '');
      line = line.replaceFirst(RegExp(r'^\s*(?:[-*+]|\d+[.)])\s+(?:\[[ xX]\]\s+)?'), '');
      if (RegExp(r'^\s*(?:[-*_]\s*){3,}$').hasMatch(line)) continue; // rules
      if (RegExp(r'^\s*\|?[\s:|-]+\|[\s:|-]*$').hasMatch(line)) continue; // table dividers
      line = line.replaceAll('|', ' ');
      line = line.replaceAllMapped(RegExp(r'(\*\*|__|\*|_|~~|`)(\S(?:.*?\S)?)\1'), (m) => m[2]!);
      lines.add(line.trim());
    }
    return lines.join('\n');
  }

  // ------------------------------------------------------------ Subtitles

  /// SRT / WebVTT: no counters, no times, no markup; one line per cue.
  static String subtitles(String srt) {
    final cues = <String>[];
    var cue = <String>[];
    void flush() {
      if (cue.isNotEmpty) cues.add(cue.join(' '));
      cue = <String>[];
    }

    final time = RegExp(r'\d{1,2}:\d{2}(?::\d{2})?[.,]\d{1,3}\s*-->');
    for (final raw in srt.replaceAll('\r\n', '\n').replaceAll('\r', '\n').split('\n')) {
      final line = raw.trim().replaceAll(RegExp(r'<[^>]*>|\{\\[^}]*\}'), '').trim();
      if (raw.trim().isEmpty) {
        flush();
      } else if (time.hasMatch(raw) || RegExp(r'^\d+$').hasMatch(line) ||
          line.startsWith('WEBVTT') || line.startsWith('NOTE') || line.startsWith('STYLE')) {
        continue;
      } else if (line.isNotEmpty) {
        cue.add(line.replaceFirst(RegExp(r'^[-–]\s+'), ''));
      }
    }
    flush();
    return cues.join('\n');
  }

  // ----------------------------------------------------------------- HTML

  static String html(String html) {
    var s = html.replaceAll(RegExp(r'<(script|style|head)[\s\S]*?</\1>', caseSensitive: false), ' ');
    s = s.replaceAll(RegExp(r'<br\s*/?>', caseSensitive: false), '\n');
    s = s.replaceAll(RegExp(r'</(p|div|h[1-6]|li|tr|blockquote|section|title)>', caseSensitive: false), '\n\n');
    s = s.replaceAll(RegExp(r'<[^>]+>'), '');
    return decodeEntities(s);
  }

  static String decodeEntities(String s) {
    const named = {
      'amp': '&', 'lt': '<', 'gt': '>', 'quot': '"', 'apos': "'", 'nbsp': ' ',
      'hellip': '…', 'mdash': '—', 'ndash': '–', 'lsquo': '‘', 'rsquo': '’',
      'ldquo': '“', 'rdquo': '”', 'laquo': '«', 'raquo': '»', 'shy': '',
    };
    return s.replaceAllMapped(RegExp(r'&(#x[0-9a-fA-F]+|#\d+|[a-zA-Z]+);'), (m) {
      final e = m[1]!;
      if (e.startsWith('#x')) return _char(int.tryParse(e.substring(2), radix: 16), m[0]!);
      if (e.startsWith('#')) return _char(int.tryParse(e.substring(1)), m[0]!);
      return named[e] ?? m[0]!;
    });
  }

  static String _char(int? code, String fallback) =>
      code == null || code <= 0 || code > 0x10FFFF ? fallback : String.fromCharCode(code);
}
