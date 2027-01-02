import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:future_os/core/files/zip_reader.dart';
import 'package:future_os/features/reading/data/pdf_objects.dart';

/// Builds a one-entry ZIP; the declared fields can lie, like a crafted file.
Uint8List zip({
  String name = 'a.txt',
  required List<int> packed,
  int method = 8,
  int? declaredSize,
  int? centralNameLen,
  int count = 1,
}) {
  final out = BytesBuilder();
  final central = BytesBuilder();
  void u16(BytesBuilder b, int v) => b.add([v & 0xff, v >> 8 & 0xff]);
  void u32(BytesBuilder b, int v) =>
      b.add([v & 0xff, v >> 8 & 0xff, v >> 16 & 0xff, v >> 24 & 0xff]);
  final n = utf8.encode(name);
  u32(out, 0x04034b50);
  for (final v in [20, 0, method, 0, 0]) {
    u16(out, v);
  }
  u32(out, 0);
  u32(out, packed.length);
  u32(out, declaredSize ?? packed.length);
  u16(out, n.length);
  u16(out, 0);
  out
    ..add(n)
    ..add(packed);
  u32(central, 0x02014b50);
  for (final v in [20, 20, 0, method, 0, 0]) {
    u16(central, v);
  }
  u32(central, 0);
  u32(central, packed.length);
  u32(central, declaredSize ?? packed.length);
  for (final v in [centralNameLen ?? n.length, 0, 0, 0, 0]) {
    u16(central, v);
  }
  u32(central, 0);
  u32(central, 0);
  central.add(n);
  final cdOffset = out.length;
  final cd = central.toBytes();
  out.add(cd);
  u32(out, 0x06054b50);
  for (final v in [0, 0, count, count]) {
    u16(out, v);
  }
  u32(out, cd.length);
  u32(out, cdOffset);
  u16(out, 0);
  return out.toBytes();
}

List<int> deflate(List<int> data) => ZLibEncoder(raw: true).convert(data);

void main() {
  test('a valid deflated and a valid stored entry still read back', () {
    final data = utf8.encode('hello book');
    final z = ZipReader.open(zip(packed: deflate(data), declaredSize: data.length))!;
    expect(z.readText('a.txt'), 'hello book');
    final s = ZipReader.open(zip(packed: data, method: 0, declaredSize: data.length))!;
    expect(s.readText('a.txt'), 'hello book');
  });

  test('a central directory whose name runs past the file is null, not a crash', () {
    final data = utf8.encode('x');
    final crafted = zip(packed: deflate(data), declaredSize: 1, centralNameLen: 65535);
    expect(() => ZipReader.open(crafted), returnsNormally);
    expect(ZipReader.open(crafted), isNull);
  });

  test('a directory claiming more entries than it holds is null', () {
    final data = utf8.encode('x');
    expect(ZipReader.open(zip(packed: deflate(data), declaredSize: 1, count: 2)), isNull);
    expect(ZipReader.open(zip(packed: deflate(data), declaredSize: 1, count: 0xffff)), isNull);
  });

  test('a zip bomb whose header lies about its size expands to null', () {
    final bomb = deflate(Uint8List(1024 * 1024)); // 1 MiB of zeros, tiny packed
    final z = ZipReader.open(zip(packed: bomb, declaredSize: 10))!;
    expect(z.read('a.txt', maxBytes: 1024), isNull);
    expect(z.read('a.txt'), isNull, reason: 'real size must match the declared size');
  });

  test('a stored entry bigger than the cap is null even if it lies', () {
    final data = Uint8List(5000);
    final z = ZipReader.open(zip(packed: data, method: 0, declaredSize: 10))!;
    expect(z.read('a.txt', maxBytes: 1024), isNull);
    expect(z.read('a.txt'), isNull);
  });

  test('an honest entry over the caller cap is null; under it reads', () {
    final data = Uint8List(5000);
    final z = ZipReader.open(zip(packed: deflate(data), declaredSize: data.length))!;
    expect(z.read('a.txt', maxBytes: 1024), isNull);
    expect(z.read('a.txt', maxBytes: 8192), hasLength(5000));
  });

  test('inflateCapped stops at the cap for zlib data too', () {
    final packed = Uint8List.fromList(ZLibEncoder().convert(Uint8List(1024 * 1024)));
    expect(inflateCapped(packed, 1024, raw: false), isNull);
    expect(inflateCapped(packed, 2 * 1024 * 1024, raw: false), hasLength(1024 * 1024));
    expect(inflateCapped(Uint8List.fromList([1, 2, 3]), 1024, raw: false), isNull);
  });

  test('a PDF flate stream bomb is null; an honest stream reads', () {
    Uint8List pdf(List<int> packed) {
      final head = latin1.encode(
        '%PDF-1.5\n1 0 obj\n<< /Length ${packed.length} /Filter /FlateDecode >>\nstream\n',
      );
      final tail = latin1.encode('\nendstream\nendobj\n');
      return Uint8List.fromList([...head, ...packed, ...tail]);
    }

    final bomb = ZLibEncoder().convert(Uint8List(40 * 1024 * 1024));
    expect(PdfFile(pdf(bomb)).streamText(1), isNull);
    final honest = ZLibEncoder().convert(utf8.encode('BT (hi) Tj ET'));
    expect(PdfFile(pdf(honest)).streamText(1), contains('(hi)'));
  });
}
