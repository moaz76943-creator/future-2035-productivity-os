import 'dart:isolate';
import 'dart:typed_data';

import '../../../core/transfer/text_file_decoder.dart';
import '../../../core/transfer/transfer_model.dart';
import '../../../core/transfer/transfer_reader.dart';
import '../domain/text_cleaner.dart';
import 'epub_text.dart';
import 'pdf_text.dart';
import 'text_formats.dart';

/// Why a file could not be turned into text.
enum ImportProblem { unsupported, tooLarge, encrypted, noText }

/// A text read from a file.
class ImportedText {
  const ImportedText({
    required this.title,
    required this.text,
    required this.source,
    this.chapters = const [],
    this.truncated = false,
  });

  final String title;
  final String text;

  /// File type: txt, md, srt, docx, epub or pdf.
  final String source;

  /// Chapter titles with their offsets in [text] (books, headings).
  final List<(String, int)> chapters;

  /// The text was cut at [ReadingImporter.maxChars].
  final bool truncated;
}

class ImportResult {
  const ImportResult.ok(ImportedText this.text) : problem = null;
  const ImportResult.failed(ImportProblem this.problem) : text = null;
  final ImportedText? text;
  final ImportProblem? problem;
}

/// Reads the formats the studio accepts. Parsing runs in an isolate so the
/// screen stays smooth, and nothing bigger than [maxBytes] is opened.
abstract final class ReadingImporter {
  /// File types shown to the person in the import sheet.
  static const extensions = ['txt', 'md', 'pdf', 'docx', 'epub', 'srt'];

  static const maxBytes = 40 * 1024 * 1024;
  static const maxChars = 3000000;

  static Future<ImportResult> fromFile(String fileName, Uint8List bytes) async {
    if (bytes.length > maxBytes) return const ImportResult.failed(ImportProblem.tooLarge);
    final ext = fileName.contains('.') ? fileName.split('.').last.toLowerCase() : '';
    final title = fileName.contains('.') ? fileName.substring(0, fileName.lastIndexOf('.')) : fileName;
    if (!extensions.contains(ext) && ext != 'vtt') return const ImportResult.failed(ImportProblem.unsupported);
    if (ext == 'pdf') return _finish(title, 'pdf', await PdfText.extract(bytes), pdf: true);
    return Isolate.run(() => parse(title, ext, bytes));
  }

  /// Synchronous part (also used by tests).
  static ImportResult parse(String title, String ext, Uint8List bytes) {
    switch (ext) {
      case 'md':
        return _finish(title, 'md', TextFormats.markdown(TextFileDecoder.decode(bytes)));
      case 'srt' || 'vtt':
        return _finish(title, 'srt', TextFormats.subtitles(TextFileDecoder.decode(bytes)));
      case 'docx':
        return _docx(title, bytes);
      case 'epub':
        return _epub(title, bytes);
      case 'pdf':
        return _finish(title, 'pdf', PdfText.extractSync(bytes), pdf: true);
      default:
        return _finish(title, 'txt', TextFileDecoder.decode(bytes));
    }
  }

  static ImportResult _finish(
    String title,
    String source,
    String? raw, {
    bool pdf = false,
    List<(String, int)> chapters = const [],
  }) {
    if (raw == null) return const ImportResult.failed(ImportProblem.encrypted);
    var text = pdf ? TextCleaner.clean(raw) : raw.replaceAll('\r\n', '\n').trim();
    if (text.trim().isEmpty) return const ImportResult.failed(ImportProblem.noText);
    var cut = false;
    if (text.length > maxChars) {
      final at = text.lastIndexOf(RegExp(r'[.!?。\n]'), maxChars);
      text = text.substring(0, at > maxChars ~/ 2 ? at + 1 : maxChars);
      cut = true;
    }
    return ImportResult.ok(
      ImportedText(
        title: title,
        text: text,
        source: source,
        chapters: [for (final c in chapters) if (c.$2 < text.length) c],
        truncated: cut,
      ),
    );
  }

  static ImportResult _docx(String title, Uint8List bytes) {
    final blocks = TransferReader.docxBlocks(bytes);
    final b = StringBuffer();
    final chapters = <(String, int)>[];
    for (final x in blocks) {
      final line = x.kind == DocBlockKind.table ? x.rows.map((r) => r.join(' ')).join('\n') : x.text;
      if (line.trim().isEmpty) continue;
      if (b.isNotEmpty) b.write('\n\n');
      if ((x.kind == DocBlockKind.heading || x.kind == DocBlockKind.title) && x.level <= 2) {
        chapters.add((line.trim(), b.length));
      }
      b.write(line.trim());
    }
    return _finish(title, 'docx', b.toString(), chapters: chapters);
  }

  static ImportResult _epub(String title, Uint8List bytes) {
    final book = EpubText.chapters(bytes);
    final b = StringBuffer();
    final chapters = <(String, int)>[];
    for (final c in book) {
      if (b.isNotEmpty) b.write('\n\n');
      chapters.add((c.title, b.length));
      final body = c.text.trim();
      b.write(body.startsWith(c.title) ? body : '${c.title}\n\n$body');
    }
    return _finish(title, 'epub', b.toString(), chapters: chapters);
  }
}
