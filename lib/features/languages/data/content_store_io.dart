part of 'content_store.dart';

/// The wire and the disk: fetching with a ceiling, verifying before
/// anything is written, staging beside the destination, and unpacking
/// with a cap while the gzip expands. Split out when the staged section
/// update took the store past the house file limit; the store above
/// decides what a section needs, and this half moves bytes safely.
extension _ContentStoreIo on ContentStore {
  /// Fetches one file, verifies it, and writes it beside its destination
  /// without touching the destination. The caller decides when, and
  /// whether, anything lands.
  Future<File> _stageFile(
    String url,
    File dest,
    ContentFile expected, {
    void Function(int bytes)? onBytes,
  }) {
    // One download at a time per file, however many screens ask. Later
    // callers still get progress: deduplication used to drop their callback
    // and leave their indicator frozen at zero.
    if (onBytes != null) (_pendingProgress[dest.path] ??= []).add(onBytes);
    return _pending[dest.path] ??= () async {
      try {
        final bytes = await _fetch(
          url,
          limit: ContentStore._maxBytes,
          onBytes: (n) {
            for (final f in [...?_pendingProgress[dest.path]]) {
              f(n);
            }
          },
        );
        // The checksum decides, and it decides before anything is written.
        // A file that did not arrive intact changes nothing on the phone.
        if (await ContentStore._sha256(bytes) != expected.sha256 || bytes.length != expected.bytes) {
          throw ContentException(ContentFailure.checksum, url);
        }
        return await _writeStaged(dest, bytes);
      } finally {
        _pending.remove(dest.path);
        _pendingProgress.remove(dest.path);
      }
    }();
  }

  Future<List<int>> _fetch(
    String url, {
    required int limit,
    void Function(int bytes)? onBytes,
  }) async {
    final request = http.Request('GET', Uri.parse(url))..followRedirects = false;
    final http.StreamedResponse response;
    try {
      response = await _client.send(request).timeout(ContentStore._timeout);
    } on Object catch (e) {
      throw ContentException(ContentFailure.network, '$e');
    }
    if (response.statusCode != 200 || (response.contentLength ?? 0) > limit) {
      await response.stream.listen(null).cancel();
      throw ContentException(
        response.statusCode == 404 ? ContentFailure.missing : ContentFailure.network,
        'HTTP ${response.statusCode} $url',
      );
    }
    final bytes = BytesBuilder(copy: false);
    try {
      await for (final chunk in response.stream.timeout(ContentStore._timeout)) {
        if (bytes.length + chunk.length > limit) {
          throw ContentException(ContentFailure.checksum, 'too large: $url');
        }
        bytes.add(chunk);
        onBytes?.call(bytes.length);
      }
    } on ContentException {
      rethrow;
    } on Object catch (e) {
      // A connection that dies mid-stream is a network failure like any
      // other; unwrapped, it reached screens as a raw SocketException.
      throw ContentException(ContentFailure.network, '$e');
    }
    return bytes.takeBytes();
  }

  Future<void> _writeAtomically(File f, List<int> bytes) async =>
      _commit(await _writeStaged(f, bytes), f);

  /// The staged write, and the last guard when the phone would not say
  /// how much room it has. A disk that fills here used to surface as a
  /// raw FileSystemException, which screens read as a network failure
  /// and answered with "check the connection" — advice no connection
  /// could satisfy. The half-written temporary goes with it, so a full
  /// disk is not made fuller by the attempt.
  Future<File> _writeStaged(File f, List<int> bytes) async {
    final tmp = File('${f.path}.${identityHashCode(this)}.${_tmpCounter++}.tmp');
    try {
      await f.parent.create(recursive: true);
      await tmp.writeAsBytes(bytes, flush: true);
      return tmp;
    } on FileSystemException catch (e) {
      await tmp.delete().catchError((Object _) => tmp);
      throw ContentException(ContentFailure.storage, '$e');
    }
  }

}

/// Top level so `compute` can run it in an isolate.
Future<List<Map<String, dynamic>>> _unpackJsonl(Uint8List bytes) async {
  // Capped while it expands, not after: gzip.decode of a hostile or broken
  // file allocates the whole expansion before any check can run.
  final builder = BytesBuilder(copy: false);
  await for (final chunk in gzip.decoder.bind(Stream.value(bytes))) {
    if (builder.length + chunk.length > ContentStore._maxRawBytes) {
      throw const FormatException('Section expands beyond the ceiling');
    }
    builder.add(chunk);
  }
  final raw = builder.takeBytes();
  final out = <Map<String, dynamic>>[];
  for (final line in const LineSplitter().convert(utf8.decode(raw))) {
    if (line.trim().isEmpty) continue;
    final j = jsonDecode(line);
    // The gz stays exactly as the manifest checksummed it, so the strip
    // happens here: no record reaches a screen, a card or progress with a
    // written-pronunciation field, even if a builder ever ships one.
    if (j is Map<String, dynamic>) out.add(recordWithoutPronunciation(j));
  }
  return out;
}
