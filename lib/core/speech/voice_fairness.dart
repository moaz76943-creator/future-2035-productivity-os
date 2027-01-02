/// Whether a voice the phone lists may honestly speak a language tag.
///
/// One rule for every surface that speaks or grades by ear: language
/// material, the flashcard listening game, and the speak buttons beside
/// them. Before this file the language content refused a wrong accent
/// while the listening game accepted one, so a Canadian deck on a phone
/// with only a US voice was graded in an accent the deck never claimed.
///
/// The rule, by what the tag names:
/// - A script (pa-Arab-PK) needs a voice that names the same script. A
///   Gurmukhi voice cannot read Shahmukhi, and borrowing it is a wrong
///   reading dressed as success.
/// - A region (en-CA, pt-BR, fr-CA, es-419, zh-TW) needs that region,
///   or a script that proves the variety (zh-Hant for zh-TW, zh-Hans
///   for zh-CN). Another region is another accent, and an unregioned
///   listing (`en`, `pt`, `fr`) proves no accent at all for a language
///   the app ships in more than one variety.
/// - A sole variety (hi-IN, tg-TJ) accepts its unregioned listing: a
///   bare `hi` voice is Hindi, and there is no second Hindi variety in
///   the app for it to be confused with.
/// - A base tag (de, ar, en) accepts any voice of that language: the
///   material claims the language, not a variety.
///
/// Hiding is the honest answer when no listed voice passes: the caller
/// shows its no-voice message instead of grading, or reading aloud, a
/// substitute. The four languages with no documented free voice (ceb,
/// mn, pa-Arab-PK, tg-TJ) and the five with only another accent's voice
/// documented (en-CA, en-IE, en-NZ, en-ZA, nn) are not banned by name
/// here; they appear the moment a phone lists a real voice for them,
/// and stay hidden while it lists only a substitute (fil for ceb,
/// ru for mn and tg-TJ, pa-IN for pa-Arab-PK, en-US for the English
/// varieties, nb for nn).
library;

/// Bases the app ships in more than one regional variety, so a bare
/// listing cannot prove which accent would actually speak.
const _ambiguousBases = {'en', 'es', 'pt', 'fr', 'zh'};

/// Script that proves a region-named variety when the voice names the
/// script instead of the region.
const _scriptProvesRegion = {'zh-tw': 'hant', 'zh-cn': 'hans'};

/// Region that only writes one script, for a tag that names the script.
const _regionProvesScript = {'zh-tw': 'hant', 'zh-cn': 'hans', 'pa-in': 'guru'};

List<String> _parts(String tag) =>
    tag.replaceAll('_', '-').toLowerCase().split('-').where((p) => p.isNotEmpty).toList();

String? _scriptOf(List<String> parts) =>
    parts.skip(1).where((p) => p.length == 4).firstOrNull;

String? _regionOf(List<String> parts) =>
    parts.skip(1).where((p) => p.length != 4).firstOrNull;

/// True when one of [available] (the engine's own language list) may
/// speak [tag] without substituting another script or accent.
bool voiceFairFor(String tag, Iterable<String> available) {
  final want = _parts(tag);
  if (want.isEmpty) return false;
  final wantScript = _scriptOf(want);
  final wantRegion = _regionOf(want);
  for (final listed in available) {
    final have = _parts(listed);
    if (have.isEmpty || have.first != want.first) continue;
    final haveScript = _scriptOf(have);
    final haveRegion = _regionOf(have);
    if (wantScript != null) {
      // The script is the claim; the region beside it (PK in
      // pa-Arab-PK) is where that script is written, and a voice
      // naming the script without the region still reads it. A region
      // that only writes that script proves it too (zh-TW is Hant,
      // pa-IN is Guru).
      if (haveScript == wantScript) return true;
      if (haveScript == null &&
          _regionProvesScript['${want.first}-$haveRegion'] == wantScript) {
        return true;
      }
      continue;
    }
    if (wantRegion == null) {
      // Base tag: any voice of the language. The two exceptions are
      // bases the app writes in two scripts, where the base tag means
      // one of them: `pa` is Gurmukhi, not Shahmukhi, and `sr` content
      // is Cyrillic, not Latin. Other explicit scripts (ja-Jpan,
      // ko-Kore) name the only script that language uses here.
      if (want.first == 'pa' && haveScript == 'arab') continue;
      if (want.first == 'sr' && haveScript == 'latn') continue;
      return true;
    }
    if (haveRegion == wantRegion) return true;
    if (haveScript != null &&
        _scriptProvesRegion['${want.first}-$wantRegion'] == haveScript) {
      return true;
    }
    if (haveRegion == null &&
        haveScript == null &&
        !_ambiguousBases.contains(want.first)) {
      return true;
    }
  }
  return false;
}
