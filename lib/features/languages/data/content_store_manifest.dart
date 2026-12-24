part of 'content_store.dart';

/// Knowing, as opposed to fetching: the manifest (from the network when
/// it can, from the phone when it cannot) and every question a screen
/// asks about what is already downloaded. Split out at 398 lines, before
/// the next honest feature had to choose between the house file limit and
/// a comment that explains why a guard exists. The store itself keeps
/// the downloads, and content_store_io.dart keeps the wire and the disk.
extension ContentStoreManifest on ContentStore {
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
      if (parsed.minAppVersion > ContentStore.capability) {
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
      rethrow;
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

  /// Which of a section's files are on the phone as the manifest
  /// describes them: same size and same sha256.
  ///
  /// Size alone used to be the check, on the reasoning that the checksum
  /// was verified when the file arrived. That was true of the file and
  /// false of the manifest: a content release that fixes a sentence
  /// without changing the gzip's length looked already downloaded
  /// forever, and so did a file damaged on disk at its old size. Section
  /// files are tens to hundreds of kilobytes, so measuring the ones whose
  /// size already matches is cheap, and the session cache keeps a list
  /// from paying for it twice.
  Future<Set<String>> downloaded(String code, SectionEntry entry) async {
    await _recover(code);
    final have = <String>{};
    for (final e in entry.files.entries) {
      if (await _matches(await _file(code, e.key), e.value)) have.add(e.key);
    }
    return have;
  }

  Future<bool> _matches(File f, ContentFile expected) async {
    try {
      final stat = await f.stat();
      if (stat.type == FileSystemEntityType.notFound || stat.size != expected.bytes) {
        return false;
      }
      final mtime = stat.modified.microsecondsSinceEpoch;
      final cached = _hashes[f.path];
      if (cached != null && cached.size == stat.size && cached.mtime == mtime) {
        return cached.sha == expected.sha256;
      }
      final sha = await ContentStore._sha256(await f.readAsBytes());
      _hashes[f.path] = (size: stat.size, mtime: mtime, sha: sha);
      return sha == expected.sha256;
    } on FileSystemException {
      return false;
    }
  }

  /// Whether one named file is on the phone exactly as the manifest
  /// describes it. The language screen asks this about the levels file,
  /// because a levels file that is missing or stale rides along with the
  /// next section download, and the size it shows has to say so.
  Future<bool> matchesFile(String code, String name, ContentFile expected) async =>
      _matches(await _file(code, name), expected);

  /// Bytes the levels file will add to the next section download of
  /// [code]: the manifest's own size for it while it is missing or stale,
  /// and nothing once the phone holds exactly that file. The language
  /// screen downloads the levels in the same tap as the first section,
  /// so a size that left them out understated that tap by the whole
  /// assignments file — around 220KB in the current packs, which is
  /// more than some sections weigh by themselves. The number comes from
  /// the manifest rather than a constant here, because the packs will
  /// grow and a constant would quietly start lying again.
  Future<int> pendingLevelsBytes(String code, ContentManifest manifest) async {
    final levels = manifest.levelFiles[code];
    if (levels == null || await matchesFile(code, 'levels', levels)) return 0;
    return levels.bytes;
  }

  /// Files that are on the phone at some size. A file here but not in
  /// [downloaded] is an older content version: it still reads, and the
  /// screen offers the update instead of pretending the section is gone.
  Future<Set<String>> present(String code, SectionEntry entry) async {
    await _recover(code);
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

  /// Complete means every promised file is here at its checksum. An
  /// `error` section promises no files, and 0 == 0 used to call that
  /// complete; it is not, and neither is a fileless entry of any kind.
  Future<bool> isComplete(String code, SectionEntry entry) async =>
      entry.downloadable &&
      (await downloaded(code, entry)).length == entry.files.length;

  /// The content files one code actually holds, by name, with no
  /// manifest consulted. This is what lets a phone that has lost its
  /// manifest still list the sections it can read.
  Future<Set<String>> filesOnDisk(String code) async {
    ContentStore._validate(code);
    final dir = Directory('${(await _root()).path}/$code');
    if (!await dir.exists()) return const {};
    return {
      await for (final e in dir.list())
        if (e is File && e.path.endsWith('.jsonl.gz'))
          e.uri.pathSegments.last.replaceAll('.jsonl.gz', ''),
    };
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
