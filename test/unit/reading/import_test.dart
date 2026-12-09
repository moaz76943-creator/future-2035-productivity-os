import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:future_os/core/files/zip_writer.dart';
import 'package:future_os/features/reading/data/reading_import.dart';
import 'package:future_os/features/reading/data/pdf_text.dart';
import 'package:future_os/features/reading/data/text_formats.dart';

void main() {
  zipTests();
  test('PDF with plain fonts: text of every page, in order', () {
    final text = PdfText.extractSync(File('test/unit/reading/fixtures/latin.pdf').readAsBytesSync());
    expect(text, contains('Hello world. This is the first line of page one.'));
    expect(text, contains('Second line (with parentheses) and a hyphen-word.'));
    expect(text!.indexOf('Page two'), greaterThan(text.indexOf('Second line')));
  });

  test('PDF with embedded fonts (ToUnicode): Latin, Arabic and Chinese read back', () async {
    final text = await PdfText.extract(File('test/unit/reading/fixtures/mixed.pdf').readAsBytesSync());
    expect(text, contains('Hello world. This is a test.'));
    expect(text, contains('مرحبا بالعالم'));
    expect(text, contains('你好'));
  });

  test('PDF: encrypted or damaged files give null, blank gives empty', () {
    expect(PdfText.extractSync(Uint8List.fromList(utf8.encode('%PDF-1.4\n/Encrypt 1 0 R'))), isNull);
    expect(PdfText.extractSync(Uint8List.fromList(utf8.encode('garbage'))), '');
  });

  test('Markdown becomes plain text', () {
    const md = '# Title\n\nSome **bold** and _italic_ text with a [link](http://x.io) and ![img](a.png).\n\n- item one\n- [x] done\n\n> quote\n\n```dart\nvar a = 1;\n```\n---\n| a | b |\n|---|---|\n| 1 | 2 |';
    final t = TextFormats.markdown(md);
    expect(t, contains('Title'));
    expect(t, contains('Some bold and italic text with a link and .'));
    expect(t, contains('item one'));
    expect(t, contains('done'));
    expect(t, contains('quote'));
    expect(t, contains('var a = 1;'));
    expect(t.contains('**') || t.contains('http') || t.contains('```') || t.contains('---'), isFalse);
  });

  test('Subtitles lose numbers, times and tags', () {
    const srt = '1\n00:00:01,000 --> 00:00:03,000\n<i>Hello</i> there.\n- How are you?\n\n2\n00:00:04,000 --> 00:00:05,500\n{\\an8}Fine, thanks.\n';
    expect(TextFormats.subtitles(srt), 'Hello there. How are you?\nFine, thanks.');
    expect(TextFormats.subtitles('WEBVTT\n\n00:01.000 --> 00:02.000\nHi.'), 'Hi.');
  });

  test('HTML entities and block tags', () {
    expect(TextFormats.html('<p>Tom &amp; Jerry&#8217;s</p><p>Next&nbsp;one</p>').trim(), 'Tom & Jerry’s\n\nNext one');
  });
}

void zipTests() {
  test('EPUB: chapters in spine order with offsets; DOCX: headings become chapters', () {
    final epub = ZipWriter()
      ..add('META-INF/container.xml', utf8.encode('<container><rootfiles><rootfile full-path="OEBPS/content.opf"/></rootfiles></container>'))
      ..add('OEBPS/content.opf', utf8.encode('<package><manifest><item id="b" href="ch2.xhtml"/><item id="a" href="text/ch1.xhtml"/></manifest><spine><itemref idref="a"/><itemref idref="b"/></spine></package>'))
      ..add('OEBPS/text/ch1.xhtml', utf8.encode('<html><body><h1>First</h1><p>One &amp; two.</p></body></html>'))
      ..add('OEBPS/ch2.xhtml', utf8.encode('<html><body><h2>Second</h2><p>Three.</p></body></html>'));
    final r = ReadingImporter.parse('Book', 'epub', epub.finish());
    final t = r.text!;
    expect(t.text, 'First\n\nOne & two.\n\nSecond\n\nThree.');
    expect(t.chapters, [('First', 0), ('Second', t.text.indexOf('Second'))]);

    final docx = ZipWriter()
      ..add('word/document.xml', utf8.encode('<w:document><w:body>'
          '<w:p><w:pPr><w:pStyle w:val="Heading1"/></w:pPr><w:r><w:t>Intro</w:t></w:r></w:p>'
          '<w:p><w:r><w:t>Hello docx.</w:t></w:r></w:p></w:body></w:document>'));
    final d = ReadingImporter.parse('Doc', 'docx', docx.finish()).text!;
    expect(d.text, 'Intro\n\nHello docx.');
    expect(d.chapters, [('Intro', 0)]);
  });

  test('importer reports clear problems', () async {
    expect((await ReadingImporter.fromFile('a.exe', Uint8List(3))).problem, ImportProblem.unsupported);
    expect((await ReadingImporter.fromFile('a.txt', Uint8List.fromList(utf8.encode('   ')))).problem, ImportProblem.noText);
    expect((await ReadingImporter.fromFile('a.pdf', Uint8List.fromList(utf8.encode('%PDF /Encrypt')))).problem, ImportProblem.encrypted);
    final ok = await ReadingImporter.fromFile('Story.txt', Uint8List.fromList(utf8.encode('Once upon a time.')));
    expect((ok.text!.title, ok.text!.source), ('Story', 'txt'));
  });
}
