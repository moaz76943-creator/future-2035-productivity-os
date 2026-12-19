import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';
import 'package:flutter/foundation.dart' show compute;
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';

import '../../../core/text/pronunciation_guard.dart';
import '../domain/content_manifest.dart';

enum ContentFailure { network, checksum, needsNewerApp, missing }

class ContentException implements Exception {
  const ContentException(this.failure, [this.detail = '']);
  final ContentFailure failure;
  final String detail;
  @override
  String toString() => 'ContentException($failure $detail)';
}

/// Downloads language content a section at a time and keeps it on the phone.
///
/// This generalises the pattern GithubWordPacks already proved — a timeout,
/// a size ceiling, no redirects, an atomic write, and a damaged refresh
/// that never replaces a usable copy — rather than inventing a second one.
/// Three differences are deliberate, and each fixes something the audit
/// found in the old packs:
///
/// * The manifest comes first, so the app knows sizes, records and
///   checksums before it spends any of the learner's data.
/// * There is no automatic prune. The old code deleted every language but
///   three, which punishes anyone learning two. The learner sees what each
///   language weighs and removes it themselves.
/// * The ceiling is per section file. A whole language is 1.1-1.9MB
///   compressed and one section is far less, so nobody downloads 1.4MB to
///   read 90KB of German conversations, and nothing unpacks 22MB of verbs
///   to show one table.
class ContentStore {
  ContentStore({http.Client? client, Future<Directory> Function()? storage, this.base = _base})
    : _client = client ?? http.Client(),
      _storage = storage ?? getApplicationSupportDirectory;

  static const _base =
      'https://raw.githubusercontent.com/moaz76943-creator/'
      'future-2035-productivity-os/content-packs/content-v2';

  /// What this loader can read. The manifest's `min_app_version` is compared
  /// against this, because the app has no runtime source for its pubspec
  /// version and a check nobody can evaluate would be decoration.
  static const capability = 1;

  static const _timeout = Duration(seconds: 30);

  /// Far above the largest section file the builder makes, far below
  /// anything that could hurt a phone. The manifest's own size is the real
  /// expectation; this is only the wall.
  static const _maxBytes = 8 * 1024 * 1024;
  static const _maxRawBytes = 64 * 1024 * 1024;

  final http.Client _client;
  final Future<Directory> Function() _storage;
  final String base;
  final _pending = <String, Future<void>>{};
  final _pendingProgress = <String, List<void Function(int)>>{};
  ContentManifest? _manifest;
  Future<ContentManifest>? _manifestPending;
  var _tmpCounter = 0;

  /// True when the server's manifest needs a newer app but a usable cached
  /// manifest is serving the downloaded sections. The screen says so
  /// instead of the whole library going dark after a content release.
  bool newerContentNeedsApp = false;

  void close() => _client.close();

  static void _validate(String part) {
    if (part.length > 60 || !RegExp(r'^[a-zA-Z0-9][a-zA-Z0-9_-]*$').hasMatch(part)) {
      throw ContentException(ContentFailure.missing, 'bad path part: $part');
    }
  }

  Future<Directory> _root() async => Directory('${(await _storage()).path}/content_v2');

  Future<File> _file(String code, String name) async {
    _validate(code);
    _validate(name);
    return File('${(await _root()).path}/$code/$name.jsonl.gz');
  }

  /// The manifest, from the network when it can and from the phone when it
  /// cannot. A learner offline with downloaded sections must still see them
  /// listed, with their counts, so a failed refresh is not an empty screen.
  Future<ContentManifest> manifest({bool refresh = false}) {
    if (!refresh && _manifest != null) return Future.value(_manifest);
    // One refresh at a time: two screens racing used to write the same
    // .tmp file and one of them renamed the other's half.
    return _manifestPending ??= _loadManifest().whenComplete(() => _manifestPending = null);
  }

  Future<ContentManifest> _loadManifest() async {
    final cached = File('${(await _root()).path}/manifest.json');
    try {
      final body = await _fetch('$base/manifest.json', limit: 2 * 1024 * 1024);
      final parsed = ContentManifest.parse(jsonDecode(utf8.decode(body)) as Map<String, dynamic>);
      if (parsed.minAppVersion > capability) {
        throw const ContentException(ContentFailure.needsNewerApp);
      }
      await _writeAtomically(cached, body);
      newerContentNeedsApp = false;
      return _manifest = parsed;
    } on ContentException catch (e) {
      final old = await _cachedManifest(cached);
      if (old != null) {
        // Content that needs a newer app must not take away content this
        // app already reads. Keep serving the cache and let the screen
        // explain the update; only a phone with no cache has nothing.
        newerContentNeedsApp = e.failure == ContentFailure.needsNewerApp;
        return _manifest = old;
      }
      throw e;
    } on Object catch (e) {
      final old = await _cachedManifest(cached);
      if (old != null) return _manifest = old;
      throw ContentException(ContentFailure.network, '$e');
    }
  }

  Future<ContentManifest?> _cachedManifest(File f) async {
    try {
      if (!await f.exists()) return null;
      return ContentManifest.parse(jsonDecode(await f.readAsString()) as Map<String, dynamic>);
    } on Object {
      return null;
    }
  }

  /// Which of a section's files are on the phone, at the manifest's size.
  /// Size alone is the check here because the checksum was verified when
  /// the file arrived; re-hashing every section to draw a list would be
  /// work nobody asked for.
  Future<Set<String>> downloaded(String code, SectionEntry entry) async {
    final have = <String>{};
    for (final e in entry.files.entries) {
      final f = await _file(code, e.key);
      if (await f.exists() && await f.length() == e.value.bytes) have.add(e.key);
    }
    return have;
  }

  /// Files that are on the phone at some size. A file here but not in
  /// [downloaded] is an older content version: it still reads, and the
  /// screen offers the update instead of pretending the section is gone.
  Future<Set<String>> present(String code, SectionEntry entry) async {
    final have = <String>{};
    for (final name in entry.files.keys) {
      if (await (await _file(code, name)).exists()) have.add(name);
    }
    return have;
  }

  Future<bool> hasFile(String code, String name) async => (await _file(code, name)).exists();

  /// Bytes actually on the phone for [names], not what the manifest says a
  /// full section would weigh.
  Future<int> presentBytes(String code, Iterable<String> names) async {
    var total = 0;
    for (final name in names) {
      final f = await _file(code, name);
      if (await f.exists()) total += await f.length();
    }
    return total;
  }

  Future<bool> isComplete(String code, SectionEntry entry) async =>
      (await downloaded(code, entry)).length == entry.files.length;

  /// Downloads what a section is missing. [only] narrows it to named files,
  /// which is how verbs fetch their index now and a tier when a table opens.
  Future<void> download(
    String code,
    SectionEntry entry, {
    Set<String>? only,
    void Function(double fraction)? onProgress,
  }) async {
    final want = {
      for (final e in entry.files.entries)
        if (only == null || only.contains(e.key)) e.key: e.value,
    };
    final have = await downloaded(code, entry);
    final missing = {
      for (final e in want.entries)
        if (!have.contains(e.key)) e.key: e.value,
    };
    if (missing.isEmpty) return;
    final total = missing.values.fold(0, (a, f) => a + f.bytes);
    var done = 0;
    for (final e in missing.entries) {
      await _downloadFile(
        '$base/$code/${e.key}.jsonl.gz',
        await _file(code, e.key),
        e.value,
        onBytes: (n) => onProgress?.call(total == 0 ? 1 : (done + n) / total),
      );
      done += e.value.bytes;
      onProgress?.call(total == 0 ? 1 : done / total);
    }
  }

  /// The shared concepts, once for every language.
  Future<void> downloadConcepts(ContentManifest m) async {
    final f = m.concepts;
    if (f == null) throw const ContentException(ContentFailure.missing, 'concepts');
    await _downloadShared('concepts', f);
  }

  /// One family of measured dialect differences, shared by its varieties.
  ///
  /// A family at a time, never all seven: the English file is 46 KB and the
  /// Chinese one 394 KB, and nobody learning Spanish should pay for either.
  Future<void> downloadDialectFamily(DialectFamily family) =>
      _downloadShared(family.fileName, family.file);

  /// Whether a shared file is on the phone at the manifest's size.
  Future<bool> hasShared(String name, ContentFile expected) async {
    final f = await _file('shared', name);
    return await f.exists() && await f.length() == expected.bytes;
  }

  Future<void> _downloadShared(String name, ContentFile expected) async {
    final file = await _file('shared', name);
    if (await file.exists() && await file.length() == expected.bytes) return;
    try {
      await _downloadFile('$base/shared/$name.jsonl.gz', file, expected);
    } on ContentException {
      // An older copy still serves what is on the phone. Failing here
      // because the manifest moved on and the network is gone would empty
      // words, the daily path or a comparison that was already downloaded.
      if (!await file.exists()) rethrow;
    }
  }

  Future<void> _downloadFile(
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
          limit: _maxBytes,
          onBytes: (n) {
            for (final f in [...?_pendingProgress[dest.path]]) {
              f(n);
            }
          },
        );
        // The checksum decides, and it decides before anything is written.
        // A file that did not arrive intact changes nothing on the phone.
        final digest = await Sha256().hash(bytes);
        final hex = digest.bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
        if (hex != expected.sha256 || bytes.length != expected.bytes) {
          throw ContentException(ContentFailure.checksum, url);
        }
        await _writeAtomically(dest, bytes);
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
      response = await _client.send(request).timeout(_timeout);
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
      await for (final chunk in response.stream.timeout(_timeout)) {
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

  Future<void> _writeAtomically(File f, List<int> bytes) async {
    await f.parent.create(recursive: true);
    final tmp = File('${f.path}.${identityHashCode(this)}.${_tmpCounter++}.tmp');
    await tmp.writeAsBytes(bytes, flush: true);
    await tmp.rename(f.path);
  }

  /// Records of a downloaded file, unpacked and parsed off the UI thread.
  /// 5,000 sentences or 14,600 words must not freeze a screen that is
  /// trying to draw a progress indicator.
  Future<List<Map<String, dynamic>>> read(String code, String name) async {
    final f = await _file(code, name);
    if (!await f.exists()) {
      throw ContentException(ContentFailure.missing, '$code/$name');
    }
    final bytes = await f.readAsBytes();
    try {
      return await compute(_unpackJsonl, bytes);
    } on Object catch (e) {
      // A file that no longer unpacks is not a copy worth keeping, and
      // leaving it would make every later visit fail the same way.
      await f.delete().catchError((_) => f);
      throw ContentException(ContentFailure.checksum, '$code/$name: $e');
    }
  }

  /// Frees a section's files. Cards and progress stay: they are the
  /// learner's, and the confirmation the screen shows says exactly that.
  Future<void> remove(String code, SectionEntry entry) async {
    for (final name in entry.files.keys) {
      final f = await _file(code, name);
      if (await f.exists()) await f.delete();
    }
  }

  /// Bytes on the phone per content code, for the storage screen.
  Future<Map<String, int>> storageByLanguage() async {
    final root = await _root();
    if (!await root.exists()) return const {};
    final out = <String, int>{};
    await for (final e in root.list()) {
      if (e is! Directory) continue;
      var total = 0;
      await for (final f in e.list()) {
        if (f is File && f.path.endsWith('.jsonl.gz')) total += await f.length();
      }
      if (total > 0) out[e.uri.pathSegments.where((s) => s.isNotEmpty).last] = total;
    }
    return out;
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
