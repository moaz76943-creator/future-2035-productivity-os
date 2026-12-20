/// What the content-v2 manifest says, and nothing the app has to guess.
///
/// The builder (build_content_packs.py) writes one gzip JSONL file per
/// language and content section, verbs split into an index and four tiers,
/// and a manifest carrying every file's records, size and sha256. The
/// manifest is fetched first, so the app knows what changed, what a section
/// costs to download, and which language its explanations are in, without
/// downloading anything to find out.
library;

/// The thirteen content sections, then the additions that travel as packs.
///
/// Letters, exercises, listening, stories and goal tracks are sections in
/// the manifest like any other, which is what lets a language that does not
/// have one yet say so with its name and reason instead of the app hiding a
/// row. Their pack contract is ADDON_PACKS.md beside this bundle; an absent
/// entry is already handled, because a Latin-script language has no letters
/// and a language whose stories are unwritten has no series to fake.
/// Dialect comparison, the daily path and the daily challenge are not here
/// because they are built on the phone from downloaded content. Not taxonomy sections: those are topics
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
    words, sentences, verbs, conversations, collocations, grammar,
    gradedTexts, numbersTime, wordFamilies, synonymsAntonyms, commonErrors,
    idioms, prepositions,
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

class ContentManifest {
  const ContentManifest({
    required this.version,
    required this.minAppVersion,
    required this.nativeReviewed,
    required this.concepts,
    required this.languages,
  });

  /// Content version, recorded on cards and progress taken from it.
  final int version;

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

  Map<ContentSection, SectionEntry> of(String contentCode) => languages[contentCode] ?? const {};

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
          if (files.isEmpty) continue;
          sections[section] = SectionEntry(
            section: section,
            records: entry['records'] is int
                ? entry['records'] as int
                : files.values.first.records,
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
        languages['${lang.key}'] = sections;
      }
    }
    return ContentManifest(
      version: j['version'] is int ? j['version'] as int : 0,
      minAppVersion: j['min_app_version'] is int ? j['min_app_version'] as int : 1,
      nativeReviewed: j['native_reviewed'] == true,
      concepts: j['shared'] is Map ? ContentFile.parse((j['shared'] as Map)['concepts']) : null,
      languages: languages,
    );
  }
}
