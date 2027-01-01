import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

/// Reads entries of a ZIP file in memory (stored or deflated). Enough for
/// .xlsx and Anki .apkg packages; no encryption, no ZIP64.
///
/// The file is untrusted (a book, spreadsheet or deck someone sent), so
/// every length in it is checked against the bytes actually present and
/// decompression is capped while it runs: a header that lies about its
/// size (a zip bomb) returns null instead of expanding without bound.
class ZipReader {
  ZipReader._(this._bytes, this._entries);

  final Uint8List _bytes;
  final Map<String, _Entry> _entries;

  /// Most entries a real book/spreadsheet/deck carries; more is a crafted
  /// directory, not a document.
  static const maxEntries = 10000;

  /// Default cap for one entry. The largest file the app opens is 60 MiB
  /// (PDF) / 40 MiB (reading import), so a single honest entry never needs
  /// more than this; callers with a smaller need pass their own cap.
  static const defaultMaxBytes = 64 * 1024 * 1024;

  /// Null when [bytes] is not a ZIP file, or its directory is malformed.
  static ZipReader? open(Uint8List bytes) {
    if (bytes.length < 22 || bytes[0] != 0x50 || bytes[1] != 0x4B) return null;
    final d = ByteData.sublistView(bytes);
    // End of central directory: last 22..65557 bytes. The comment length
    // must land exactly on the end of the file, so a signature inside the
    // comment (or entry data) is not mistaken for the real record.
    var eocd = -1;
    for (var i = bytes.length - 22; i >= 0 && i >= bytes.length - 65557; i--) {
      if (d.getUint32(i, Endian.little) == 0x06054b50 &&
          i + 22 + d.getUint16(i + 20, Endian.little) == bytes.length) {
        eocd = i;
        break;
      }
    }
    if (eocd < 0) return null;
    final count = d.getUint16(eocd + 10, Endian.little);
    if (count > maxEntries) return null; // 0xFFFF would be ZIP64: unsupported
    final dirSize = d.getUint32(eocd + 12, Endian.little);
    var p = d.getUint32(eocd + 16, Endian.little);
    if (p > eocd || dirSize > eocd - p) return null;
    final dirEnd = p + dirSize;
    final entries = <String, _Entry>{};
    for (var n = 0; n < count; n++) {
      if (p + 46 > dirEnd || d.getUint32(p, Endian.little) != 0x02014b50) return null;
      final method = d.getUint16(p + 10, Endian.little);
      final compressed = d.getUint32(p + 20, Endian.little);
      final size = d.getUint32(p + 24, Endian.little);
      final nameLen = d.getUint16(p + 28, Endian.little);
      final extraLen = d.getUint16(p + 30, Endian.little);
      final commentLen = d.getUint16(p + 32, Endian.little);
      final local = d.getUint32(p + 42, Endian.little);
      final end = p + 46 + nameLen + extraLen + commentLen;
      if (end > dirEnd) return null;
      final name = utf8.decode(bytes.sublist(p + 46, p + 46 + nameLen), allowMalformed: true);
      entries[name] = _Entry(method, compressed, size, local);
      p = end;
    }
    return ZipReader._(bytes, entries);
  }

  Iterable<String> get names => _entries.keys;
  bool has(String name) => _entries.containsKey(name);

  /// The entry's bytes, or null when missing, too big, malformed or
  /// unsupported. The real expanded length must match the directory's
  /// declared size and stay within [maxBytes] while inflating.
  Uint8List? read(String name, {int maxBytes = defaultMaxBytes}) {
    final e = _entries[name];
    if (e == null || e.size > maxBytes) return null;
    final d = ByteData.sublistView(_bytes);
    final h = e.localHeader;
    if (h + 30 > _bytes.length || d.getUint32(h, Endian.little) != 0x04034b50) return null;
    final start = h + 30 + d.getUint16(h + 26, Endian.little) + d.getUint16(h + 28, Endian.little);
    if (start > _bytes.length || e.compressed > _bytes.length - start) return null;
    final data = Uint8List.sublistView(_bytes, start, start + e.compressed);
    try {
      final out = switch (e.method) {
        0 => data.length > maxBytes ? null : Uint8List.fromList(data),
        8 => inflateCapped(data, maxBytes, raw: true),
        _ => null,
      };
      return out != null && out.length == e.size ? out : null;
    } on Object {
      return null;
    }
  }

  String? readText(String name, {int maxBytes = defaultMaxBytes}) {
    final b = read(name, maxBytes: maxBytes);
    return b == null ? null : utf8.decode(b, allowMalformed: true);
  }
}

/// Inflates [data] (raw deflate when [raw], else zlib) but never holds
/// more than [maxBytes] of output: the moment expansion passes the cap it
/// stops and returns null. Input is fed in small slices so one decoder
/// step cannot allocate a huge chunk before the cap is checked.
Uint8List? inflateCapped(Uint8List data, int maxBytes, {required bool raw}) {
  final sink = _CappedBytes(maxBytes);
  try {
    final decoder = ZLibDecoder(raw: raw).startChunkedConversion(sink);
    const chunk = 4096;
    for (var i = 0; i < data.length; i += chunk) {
      final end = i + chunk < data.length ? i + chunk : data.length;
      decoder.addSlice(data, i, end, end == data.length);
    }
    if (data.isEmpty) decoder.close();
  } on Object {
    return null;
  }
  return sink.bytes.takeBytes();
}

class _CappedBytes extends ByteConversionSinkBase {
  _CappedBytes(this.limit);
  final int limit;
  final bytes = BytesBuilder();

  @override
  void add(List<int> chunk) {
    if (bytes.length + chunk.length > limit) throw const FormatException('too big');
    bytes.add(chunk);
  }

  @override
  void close() {}
}

class _Entry {
  const _Entry(this.method, this.compressed, this.size, this.localHeader);
  final int method;
  final int compressed;
  final int size;
  final int localHeader;
}
