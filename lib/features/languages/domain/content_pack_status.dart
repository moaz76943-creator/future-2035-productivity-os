/// Builder verdicts on pack sections, and the pack's fingerprint.
///
/// Split from content_manifest.dart at the house file limit; the
/// manifest re-exports [SectionStatus] so screens keep one import.
library;

/// What the builder said about a section, carried instead of dropped.
///
/// `error` is a section the builder tried and failed to build (ms/sk
/// synonyms in the R2 window): it has no file, and before this was read
/// it vanished from the map, so a broken pack looked exactly like a
/// section the language simply does not have. `partial` is a section
/// that shipped short (si stories, 3 of 13 series). `notApplicable` is
/// the honest absence (letters in a Latin-script language). Anything
/// else, including a manifest built before the field existed, is
/// [present] when files parsed and [unknown] when they did not: an
/// unrecognised word must never be read as success.
enum SectionStatus {
  present,
  partial,
  error,
  notApplicable,
  unknown;

  static SectionStatus parse(Object? v, {required bool hasFiles}) => switch (v) {
    'present' || 'complete' => present,
    'partial' => partial,
    'error' => error,
    'not_applicable' => notApplicable,
    _ => hasFiles ? present : unknown,
  };

  /// True when nothing may be downloaded or presented as ready.
  bool get unavailable => this == error || this == notApplicable || this == unknown;
}

/// Fingerprint of a manifest's file checksums: FNV-1a over sorted
/// `code/section/file=sha256` parts. Not a security hash — the per-file
/// sha256 already did that work — only a stable name for "this exact
/// set of files" that moves when any file does, which the manifest
/// `version` demonstrably does not (freeze and R2 both say 1 while 52
/// files differ).
String packContentId(Iterable<String> parts) {
  final sorted = [...parts]..sort();
  var hash = 0xcbf29ce484222325;
  for (final unit in sorted.join('\n').codeUnits) {
    hash = (hash ^ unit) * 0x100000001b3;
  }
  return hash.toUnsigned(64).toRadixString(16).padLeft(16, '0');
}
