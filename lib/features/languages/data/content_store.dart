import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';
import 'package:flutter/foundation.dart' show compute;
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';

import '../../../core/platform/phone_care.dart';
import '../../../core/text/pronunciation_guard.dart';
import '../domain/content_manifest.dart';

part 'content_store_io.dart';
part 'content_store_manifest.dart';

enum ContentFailure { network, checksum, needsNewerApp, missing, storage }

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
  ContentStore({
    http.Client? client,
    Future<Directory> Function()? storage,
    Future<int> Function()? freeBytes,
    this.base = _base,
  }) : _client = client ?? http.Client(),
       _storage = storage ?? getApplicationSupportDirectory,
       // The phone's own StatFs answer, through the care channel that
       // already reports it. -1 means the phone would not say, and an
       // unknown is never treated as a full disk.
       _freeBytes = freeBytes ?? (() async => (await ChannelPhoneCare().info()).freeBytes);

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
  final Future<int> Function() _freeBytes;

  /// Hashes already measured this session, by path, size and mtime. A
  /// file that changes under us gets a new mtime and is measured again.
  final _hashes = <String, ({int size, int mtime, String sha})>{};
  final String base;
  final _pending = <String, Future<File>>{};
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

  static Future<String> _sha256(List<int> bytes) async => (await Sha256().hash(
    bytes,
  )).bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();

  /// Refuses a download the phone plainly cannot hold, before a byte of
  /// the learner's data is spent on it. [bytes] is the difference alone —
  /// the files actually missing or changed — staged beside the copies
  /// they will replace, which is why the whole difference has to fit at
  /// once. A phone that will not report its free space is not a full
  /// phone: the write itself stays the last guard, and it fails safe.
  Future<void> _requireSpace(int bytes) async {
    final free = await _freeBytes().catchError((Object _) => -1);
    if (free >= 0 && free < bytes) {
      throw ContentException(ContentFailure.storage, 'need $bytes, free $free');
    }
  }

  /// Downloads what a section is missing. [only] narrows it to named files,
  /// which is how verbs fetch their index now and a tier when a table opens.
  Future<void> download(
    String code,
    SectionEntry entry, {
    Set<String>? only,
    void Function(double fraction)? onProgress,
  }) async {
    // An `error`/`not_applicable` section has nothing to fetch, and
    // returning quietly would let a caller mark the pack installed.
    if (!entry.downloadable) {
      throw ContentException(
        ContentFailure.missing,
        '$code/${entry.section.id}: ${entry.status.name}',
      );
    }
    await _recover(code);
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
    await _requireSpace(total);
    // The whole difference is staged and verified before any of it
    // lands. Verbs are an index plus four tiers, and the old loop
    // renamed each file as it arrived: a connection that died on tier 3
    // left a new index describing old tiers, a section no manifest ever
    // described, while the screen reported a clean failure. Now a
    // failure anywhere removes the staged files and the phone keeps
    // exactly the version it had, which is the promise the checksum
    // message already made in words.
    final staged = <(String, File, File, String)>[];
    var done = 0;
    try {
      for (final e in missing.entries) {
        final dest = await _file(code, e.key);
        final tmp = await _stageFile(
          '$base/$code/${e.key}.jsonl.gz',
          dest,
          e.value,
          onBytes: (n) => onProgress?.call(total == 0 ? 1 : (done + n) / total),
        );
        staged.add((e.key, tmp, dest, e.value.sha256));
        done += e.value.bytes;
        onProgress?.call(total == 0 ? 1 : done / total);
      }
      // Staging alone left one window: a crash inside the rename loop
      // landed half the section. The journal closes it — staged files
      // get fixed names, the journal naming them and their checksums
      // lands atomically, and only then do renames start. A crash
      // before the journal keeps the old version whole; a crash after
      // it is rolled forward by _recover on the next touch, so the
      // phone holds one version or the other, never a mixture a
      // manifest never described.
      await _beginCommit(code, staged);
      if (!await _rollForward(code)) {
        throw ContentException(ContentFailure.checksum, '$code/${entry.section.id}');
      }
    } on Object {
      for (final (_, tmp, _, _) in staged) {
        await tmp.delete().catchError((Object _) => tmp);
      }
      rethrow;
    }
  }

  /// One rename in one directory, which is as close to atomic as a file
  /// gets. A staged file another caller already committed is not an
  /// error: two screens asking for the same file share one download.
  Future<void> _commit(File tmp, File dest) async {
    try {
      if (await tmp.exists()) await tmp.rename(dest.path);
    } on FileSystemException catch (e) {
      throw ContentException(ContentFailure.storage, '$e');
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
  Future<bool> hasShared(String name, ContentFile expected) async =>
      _matches(await _file('shared', name), expected);

  Future<void> _downloadShared(String name, ContentFile e) => _downloadOne('shared', name, e);

  /// One language's levels; an older copy still serves what is here.
  Future<void> downloadLevels(String code, ContentFile expected) =>
      _downloadOne(code, 'levels', expected);

  Future<void> _downloadOne(String code, String name, ContentFile expected) async {
    final file = await _file(code, name);
    if (await _matches(file, expected)) return;
    try {
      await _requireSpace(expected.bytes);
      await _commit(await _stageFile('$base/$code/$name.jsonl.gz', file, expected), file);
    } on ContentException {
      // An older copy still serves what is on the phone. Failing here
      // because the manifest moved on and the network is gone would empty
      // words, the daily path or a comparison that was already downloaded.
      if (!await file.exists()) rethrow;
    }
  }

  /// Records of a downloaded file, unpacked and parsed off the UI thread.
  /// 5,000 sentences or 14,600 words must not freeze a screen that is
  /// trying to draw a progress indicator.
  Future<List<Map<String, dynamic>>> read(String code, String name) async {
    await _recover(code);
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
}
