/// What the content-v2 manifest says, and nothing the app has to guess.
///
/// The builder (build_content_packs.py) writes one gzip JSONL file per
/// language and content section, verbs split into an index and four tiers,
/// and a manifest carrying every file's records, size and sha256. The
/// manifest is fetched first, so the app knows what changed, what a section
/// costs to download, and which language its explanations are in, without
/// downloading anything to find out.
library;

import 'content_levels.dart';
import 'content_pack_status.dart';

export 'content_pack_status.dart' show SectionStatus;

/// The thirteen content sections, then the additions that travel as packs.
///
/// Letters, exercises, listening, stories and goal tracks are sections in
/// the manifest like any other, which is what lets a language that does not
/// have one yet say so with its name and reason instead of the app hiding a
/// row. Their pack contract is ADDON_PACKS.md beside this bundle; an absent
/// entry is already handled, because a Latin-script language has no letters
/// and a language whose stories are unwritten has no series to fake.
/// The daily path and the daily challenge are not here because they are
/// built on the phone from downloaded content. Dialect comparison used to
/// be one of those too, and pairing two word packs by concept was all it
/// could honestly do; the measured sentence families travel in the manifest
/// now, under `shared`, because a family belongs to no single language.
/// Not taxonomy sections: those are topics
/// for words (assets/taxonomy), these are the kinds of material a language
/// offers. The two ideas share an English word and nothing else.
enum ContentSection {
  words('words'),
  sentences('sentences'),
  verbs('verbs'),
  conversations('conversations'),
  collocations('collocations'),
  grammar('grammar'),
  gradedTexts('graded_texts'),
  numbersTime('numbers_time'),
  wordFamilies('word_families'),
  synonymsAntonyms('synonyms_antonyms'),
  commonErrors('common_errors'),
  idioms('idioms'),
  prepositions('prepositions'),
  letters('letters'),
  exercises('exercises'),
  listening('listening'),
  stories('stories'),
  goalTracks('goal_tracks');

  /// The thirteen sections every language is built from.
  static const core = [
    words,
    sentences,
    verbs,
    conversations,
    collocations,
    grammar,
    gradedTexts,
    numbersTime,
    wordFamilies,
    synonymsAntonyms,
    commonErrors,
    idioms,
    prepositions,
  ];

  const ContentSection(this.id);

  /// Directory name in the packs, key in the manifest, value in the database.
  final String id;

  static ContentSection? byId(String id) {
    for (final s in values) {
      if (s.id == id) return s;
    }
    return null;
  }
}

/// One downloadable file.
class ContentFile {
  const ContentFile({
    required this.records,
    required this.bytes,
    required this.rawBytes,
    required this.sha256,
  });

  final int records;

  /// Compressed size: what the download costs and what the phone keeps.
  final int bytes;

  /// Size after gzip, so the loader can refuse a file that expands absurdly.
  final int rawBytes;
  final String sha256;

  static ContentFile? parse(Object? j) {
    if (j is! Map) return null;
    final sha = j['sha256'];
    if (sha is! String || sha.length != 64) return null;
    int n(String k) => j[k] is int ? j[k] as int : 0;
    return ContentFile(
      records: n('records'),
      bytes: n('bytes'),
      rawBytes: n('raw_bytes'),
      sha256: sha,
    );
  }
}

/// A section of one language: its files, and the language it explains in.
class SectionEntry {
  const SectionEntry({
    required this.section,
    required this.records,
    required this.files,
    this.explanationLangs = const [],
    this.pilot = false,
    this.status = SectionStatus.present,
    this.statusReason,
  });

  final ContentSection section;
  final int records;

  /// File name without `.jsonl.gz` -> the file. One entry for most sections;
  /// verbs hold `verbs_index` and `verbs_tier1..4`, because the index is
  /// enough to search and one verb's table is not worth unpacking 10MB.
  final Map<String, ContentFile> files;

  /// Languages this section's explanations exist in, empty when the material
  /// is in the target language and pairs with any meaning language. This is
  /// data in the manifest on purpose: whether a German interface may be
  /// shown Arabic explanations is a product decision, and it should not be
  /// a condition scattered through screens. Arabic is never a silent
  /// fallback here, exactly as packMeaning already refuses to make it one.
  final List<String> explanationLangs;

  /// Built from pre-V2 pilot data. Only a build asked for with
  /// --pilot-addons carries this, so a release manifest cannot ship a pilot
  /// by forgetting that the flag exists.
  final bool pilot;

  /// The builder's verdict; see [SectionStatus]. An `error` entry stays
  /// in the map with no files so it cannot pass for a missing section.
  final SectionStatus status;

  /// Why the builder marked it so. Diagnostic, not UI copy.
  final String? statusReason;

  bool get downloadable => !status.unavailable && files.isNotEmpty;

  int get bytes => files.values.fold(0, (a, f) => a + f.bytes);

  /// True when the section explains itself in a language the learner chose.
  bool explainedIn(String contentCode) =>
      explanationLangs.isEmpty ||
      explanationLangs.contains(contentCode) ||
      // Explanations are written per language ('en'), while the learner's
      // meaning code may be a variety ('en_GB'). English explanations are
      // available to a British-English learner; this folds only the
      // explanation lookup, never the content itself.
      explanationLangs.contains(contentCode.split(RegExp('[-_]')).first);
}

/// One measured family of varieties, packed once for all of its languages.
///
/// The builder compares the same sentences across a family and keeps the
/// rows that really differ, each with the difference classified. That work
/// cannot happen on the phone: it needs the corpora side by side and the
/// rules that tell a spelling convention from a rephrasing, and a screen
/// that guessed at either would invent dialectology.
class DialectFamily {
  const DialectFamily({
    required this.name,
    required this.languages,
    required this.file,
    required this.teachable,
  });

  /// `english`, `punjabi`... The file is `shared/dialect_<name>.jsonl.gz`.
  final String name;

  /// Content codes in the family, base first. This list is the only place
  /// that knows Bokmål and Nynorsk belong together: they share no base tag,
  /// so the old screen, which grouped by the part before the hyphen, could
  /// never offer Norwegian at all.
  final List<String> languages;
  final ContentFile file;

  /// Rows the builder judged worth teaching. The rest travel in the file
  /// with `teachable: false` and the screen drops them, because a template
  /// artifact or a pure rephrasing is not a difference between varieties.
  final int teachable;

  String get fileName => 'dialect_$name';
}

class ContentManifest {
  const ContentManifest({
    required this.version,
    required this.minAppVersion,
    required this.nativeReviewed,
    required this.concepts,
    required this.languages,
    this.dialectFamilies = const [],
    this.levelDefinitions = const [],
    this.levelFiles = const {},
    this.languageStatus = const {},
    this.contentId = '',
  });

  /// Content version, recorded on cards and progress. Not an identity:
  /// freeze and R2 both carry 1 while 52 files differ, so change
  /// detection must use [contentId] or the per-file checksums.
  final int version;

  /// Fingerprint of every file checksum here; moves when any file does.
  final String contentId;

  /// Content code -> builder `_meta.status` (`complete`/`partial`/`error`).
  final Map<String, String> languageStatus;

  /// Loader capability this content needs, not the pubspec version: the app
  /// has no runtime source for its own version (no package_info), and a
  /// number nobody can read would be decoration. See
  /// ContentStore.capability.
  final int minAppVersion;

  /// False today, and the screens say so rather than implying otherwise.
  final bool nativeReviewed;

  /// The shared 15,000 concepts, downloaded once for every language.
  final ContentFile? concepts;

  /// Content code -> section id -> entry. A section a language does not
  /// have is absent, which is different from empty: Arabic has no
  /// common_errors because it is the language the errors are explained to.
  final Map<String, Map<ContentSection, SectionEntry>> languages;

  /// The seven measured families, empty in a manifest built before them.
  final List<DialectFamily> dialectFamilies;

  /// The six browsing levels' names and hints, once at the top of the
  /// manifest rather than repeated per language. Empty in a manifest
  /// built before levels, and the screens then show the content exactly
  /// as they did before rather than inventing names.
  final List<LevelDefinition> levelDefinitions;

  /// Content code -> that language's level assignments file.
  ///
  /// The builder writes it into the language's entry in the same shape as
  /// an addition section (`levels`, with records, bytes and sha256, and
  /// no explanation language, because assignments explain nothing), and
  /// it is parsed here rather than as a [ContentSection] on purpose:
  /// levels are not material a learner opens. An enum value would put a
  /// row on the language screen, ask for a name in 81 files and a screen
  /// behind it, and the thing behind it would be a table of ids.
  final Map<String, ContentFile> levelFiles;

  /// True where this manifest can organise [contentCode] by level. Both
  /// halves have to be there: a file without names would label chips
  /// with bare numbers, and names without a file assign nothing.
  bool hasLevels(String contentCode) =>
      levelDefinitions.length == 6 && levelFiles.containsKey(contentCode);

  Map<ContentSection, SectionEntry> of(String contentCode) => languages[contentCode] ?? const {};

  /// The family [contentCode] belongs to, or null. Most languages have no
  /// second variety in the app, and their screen says so rather than
  /// comparing them with a neighbour.
  DialectFamily? familyOf(String contentCode) {
    for (final f in dialectFamilies) {
      if (f.languages.contains(contentCode)) return f;
    }
    return null;
  }

  static ContentManifest parse(Map<String, dynamic> j) {
    if (j['schema'] != 'content-v2') {
      throw FormatException('Not a content-v2 manifest: ${j['schema']}');
    }
    final explanations = <String, List<String>>{
      if (j['explanation_langs'] is Map)
        for (final e in (j['explanation_langs'] as Map).entries)
          if (e.value is List) '${e.key}': [for (final v in e.value as List) '$v'],
    };
    final languages = <String, Map<ContentSection, SectionEntry>>{};
    final levelFiles = <String, ContentFile>{};
    final languageStatus = <String, String>{};
    final raw = j['languages'];
    if (raw is Map) {
      for (final lang in raw.entries) {
        if (lang.value is! Map) continue;
        final sections = <ContentSection, SectionEntry>{};
        for (final e in (lang.value as Map).entries) {
          final section = ContentSection.byId('${e.key}');
          if (section == null || e.value is! Map) continue; // null = not for this language
          final entry = e.value as Map;
          final files = <String, ContentFile>{};
          if (section == ContentSection.verbs) {
            final index = ContentFile.parse(entry['index']);
            if (index != null) files['verbs_index'] = index;
            if (entry['tiers'] is Map) {
              for (final t in (entry['tiers'] as Map).entries) {
                final f = ContentFile.parse(t.value);
                if (f != null) files['verbs_${t.key}'] = f;
              }
            }
          } else {
            final f = ContentFile.parse(entry);
            if (f != null) files[section.id] = f;
          }
          final status = SectionStatus.parse(entry['status'], hasFiles: files.isNotEmpty);
          // Dropping a fileless section whole is how `error` became
          // indistinguishable from absent. Keep it, with its status.
          if (files.isEmpty && entry['status'] == null) continue;
          sections[section] = SectionEntry(
            status: status,
            statusReason: entry['reason'] is String ? entry['reason'] as String : null,
            section: section,
            records: entry['records'] is int
                ? entry['records'] as int
                : (files.isEmpty ? 0 : files.values.first.records),
            files: files,
            // An entry may say for itself, and the additions do: Arabic
            // stories explain in English while German ones explain in
            // Arabic, so one global answer would lie about one of them.
            explanationLangs: entry['explanation_langs'] is List
                ? [for (final v in entry['explanation_langs'] as List) '$v']
                : explanations[section.id] ?? const [],
            pilot: entry['pilot'] == true,
          );
        }
        // The assignments file, in the additions' shape. A file whose
        // checksum did not parse is dropped whole, exactly as a section
        // is: levels the app cannot verify are levels it does not show.
        final levels = ContentFile.parse((lang.value as Map)['levels']);
        if (levels != null) levelFiles['${lang.key}'] = levels;
        final meta = (lang.value as Map)['_meta'];
        if (meta is Map && meta['status'] is String) languageStatus['${lang.key}'] = meta['status'];
        languages['${lang.key}'] = sections;
      }
    }
    return ContentManifest(
      version: j['version'] is int ? j['version'] as int : 0,
      minAppVersion: j['min_app_version'] is int ? j['min_app_version'] as int : 1,
      nativeReviewed: j['native_reviewed'] == true,
      concepts: j['shared'] is Map ? ContentFile.parse((j['shared'] as Map)['concepts']) : null,
      languages: languages,
      dialectFamilies: _families(j['shared']),
      levelDefinitions: LevelDefinition.parseAll(j['levels']),
      levelFiles: levelFiles,
      languageStatus: languageStatus,
      contentId: packContentId([
        for (final lang in languages.entries)
          for (final sec in lang.value.entries)
            for (final f in sec.value.files.entries)
              '${lang.key}/${sec.key.id}/${f.key}=${f.value.sha256}',
        for (final e in levelFiles.entries) '${e.key}/levels=${e.value.sha256}',
      ]),
    );
  }

  /// Families whose file did not parse are dropped whole, exactly as a
  /// section without a sound checksum is. The `status` the builder wrote
  /// while nothing read these files is deliberately not consulted: gating
  /// on it would keep the screen dark until someone remembered to change a
  /// string in another repository's build script.
  static List<DialectFamily> _families(Object? shared) {
    if (shared is! Map) return const [];
    final compare = shared['dialect_compare'];
    final families = compare is Map ? compare['families'] : null;
    if (families is! Map) return const [];
    final out = <DialectFamily>[];
    for (final e in families.entries) {
      final entry = e.value;
      if (entry is! Map) continue;
      final file = ContentFile.parse(entry);
      final languages = entry['languages'];
      if (file == null || languages is! List) continue;
      final codes = [
        for (final v in languages)
          if (v is String && v.isNotEmpty) v,
      ];
      if (codes.length < 2) continue;
      out.add(
        DialectFamily(
          name: '${e.key}',
          languages: codes,
          file: file,
          teachable: entry['teachable'] is int ? entry['teachable'] as int : 0,
        ),
      );
    }
    out.sort((a, b) => a.name.compareTo(b.name));
    return out;
  }
}
