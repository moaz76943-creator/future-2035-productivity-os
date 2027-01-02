/// Family-safe stories: the beginner series a parent can preview and
/// hand to a child, in every one of the 81 languages and varieties the
/// packs carry, with no story written, translated or borrowed here.
///
/// Nothing new is authored. The packs' plots were checked clean before
/// they shipped — no romance, no religious or spiritual turn, no
/// alcohol, gambling, music, severe violence or profanity, and no bad
/// trait rewarded — and this file adds the gates a family sitting
/// needs on top of that checked plot, each one provable from the
/// record itself rather than claimed about it:
///
/// * Beginner load only. A1 and A2 series stay; B1 and B2 leave the
///   family list by reading load, not by suspicion, and stay in the
///   ordinary list untouched. Measured on the live packs before this
///   was written: 642 of 1,043 series (3,210 of 5,616 episodes) are
///   family-eligible, eight in each of 80 languages and two of the
///   three Sinhala (si) series that exist; the 401 excluded are
///   exactly the 241 B1 and 160 B2 series.
/// * Previewable. The cast and the setting must both be present, so a
///   parent reads who is in the story and where it happens before a
///   child opens an episode. A series that cannot be previewed is
///   absent from the family list, never described by invention.
/// * Complete. Every episode body must be present; a hole with a
///   title is not a children's story.
/// * Refused scenarios stay refused in every language at once. The
///   language-independent metadata a pack may carry is read for whole
///   tokens naming dating, alcohol, gambling, worship, music,
///   violence, smoking, drugs or profanity, so such a scenario is
///   refused once rather than filtered language by language. Whole
///   tokens only: a barcode is not a bar, and a songbird in a title
///   is not a song.
///
/// The limit is stated, not hidden: this gate reads level,
/// completeness, preview fields and shared metadata. It does not
/// re-read 642 plots in 81 languages, and no native speaker has
/// reviewed them; the clean-plot claim rests on the packs' own check
/// plus these deterministic gates, which is why the preview fields
/// are required instead of optional.
///
/// Progress is never touched. Family mode only narrows which series
/// the list offers and hides the longer season-two chapters while it
/// is on; every progress row keeps its own key, and turning the mode
/// off returns the full list exactly as it was.
library;

import 'record_access.dart';

/// Why a series is not in the family list, named so an exclusion is a
/// stated reason and never a silent disappearance.
enum FamilySafeExclusion {
  /// B1 or above, or a level the data does not state: reading load a
  /// child sitting does not ask for.
  readingLoad,

  /// No cast or no setting: a parent cannot preview who and where.
  notPreviewable,

  /// An episode body is missing, or there are no episodes at all.
  incomplete,

  /// Shared metadata names a refused scenario (see [_refusedTokens]).
  refusedScenario,
}

/// Scenario words that keep a series out of the family list in every
/// language. Matched as whole tokens of the shared metadata, never as
/// substrings.
const _refusedTokens = {
  // Romance and dating.
  'romance',
  'romantic',
  'dating',
  'kiss',
  'lover',
  'boyfriend',
  'girlfriend',
  // Alcohol, smoking and drugs.
  'alcohol',
  'wine',
  'beer',
  'bar',
  'pub',
  'smoking',
  'cigarette',
  'tobacco',
  'drugs',
  // Gambling.
  'gambling',
  'casino',
  'lottery',
  'betting',
  // Religion and spiritual practice.
  'prayer',
  'religion',
  'religious',
  'church',
  'mosque',
  'temple',
  'synagogue',
  'priest',
  'imam',
  'rabbi',
  'monk',
  'nun',
  'yoga',
  'meditation',
  'horoscope',
  'astrology',
  'magic',
  'witch',
  // Music.
  'music',
  'song',
  'concert',
  'singer',
  // Severe violence.
  'violence',
  'violent',
  'kill',
  'murder',
  'weapon',
  'gun',
  'knife',
  'war',
  'blood',
  // Profanity.
  'profanity',
  'swearing',
};

bool _refused(Rec series) {
  final meta = <String?>[
    series.s('title_en'),
    series.s('scenario_title_en'),
    series.s('section_main'),
    series.s('section_sub'),
    ...series.strings('values'),
    for (final e in series.maps('episodes')) ...e.strings('values'),
  ].whereType<String>().join(' ');
  final tokens = meta.toLowerCase().split(RegExp('[^a-z]+'));
  return tokens.any(_refusedTokens.contains);
}

/// The reason [series] is excluded from the family list, or null when
/// it belongs there. Refusal is read first: a refused scenario is
/// refused whatever its level, so the named reason is the safety one
/// and not the reading-load one.
FamilySafeExclusion? familySafeExclusion(Rec series) {
  if (_refused(series)) return FamilySafeExclusion.refusedScenario;
  final cefr = series.cefr;
  if (cefr != 'A1' && cefr != 'A2') return FamilySafeExclusion.readingLoad;
  final episodes = series.maps('episodes');
  if (episodes.isEmpty || episodes.any((e) => e.s('body') == null)) {
    return FamilySafeExclusion.incomplete;
  }
  final cast = series.maps('cast');
  final previewable =
      series.s('setting') != null &&
      cast.isNotEmpty &&
      cast.every((p) => p.s('name') != null);
  if (!previewable) return FamilySafeExclusion.notPreviewable;
  return null;
}

/// Whether [series] is offered while family-safe mode is on.
bool isFamilySafeStory(Rec series) => familySafeExclusion(series) == null;
