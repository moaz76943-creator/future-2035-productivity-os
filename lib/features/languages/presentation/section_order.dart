import '../../../l10n/gen/app_localizations.dart';
import '../domain/content_manifest.dart';
import 'learn_widgets.dart';

/// The four sections a learner is most likely to be looking for by name.
///
/// Words, sentences and verbs already opened the language screen; stories
/// were seventeenth of eighteen, behind every reference section, which is
/// a long way down for the one section people read for pleasure. This list
/// is the single source for both halves of finding them: the entrance
/// subtitle below names exactly these, and the language screen shows
/// exactly these first, so the promise and the page cannot drift apart.
const leadSections = [
  ContentSection.words,
  ContentSection.sentences,
  ContentSection.verbs,
  ContentSection.stories,
];

/// What the "Learn languages" entrance says is behind it.
///
/// The old line was `wordPacksHint`, "word lists by topic", which is true
/// of the word-packs sheet that still uses it and false of `/learn`, where
/// twenty-two sections live. Nobody taps a word list looking for a story.
/// This composes the section names the destination itself shows, so it
/// needs no new key in 81 files, it can never disagree with the tiles the
/// learner lands on, and a regional language that inherits a section name
/// inherits the same word in both places. The ellipsis is what keeps four
/// names from claiming to be the whole module.
///
/// It names sections and nothing more. It does not say every sentence
/// opens its verb, because the measured links cover 14.2% of sentences
/// and seven languages sit under 5%; a subtitle is not the place to
/// promise what the content cannot yet do.
String learnEntranceSubtitle(AppLocalizations l10n) =>
    '${[for (final s in leadSections) sectionName(l10n, s)].join(' · ')} …';

/// The order the language screen shows its sections in.
///
/// Three different facts, kept apart on purpose. Supported is
/// [ContentSection.values]: every one of them has a screen and a name in
/// the app language, and a manifest id outside that list is dropped at
/// parse time rather than shown as a row nobody can open. Available is
/// what this language's manifest entry actually holds, which the tile
/// says in place, with its size or its reason. Shown is this list, and it
/// does not shrink when a section is unavailable, because a gap nobody
/// can see looks like a bug and because a row that moves between
/// languages cannot be learned by position.
///
/// The only row that ever leaves is listening without a voice on the
/// phone, which was already the rule: four of the 81 have none at all,
/// and a permanently grey row teaches nothing. Everything else keeps its
/// enum order behind the lead four, so this change moves exactly one
/// section, stories, from seventeenth to fourth.
List<ContentSection> languageDisplaySections({required bool voice}) => [
  ...leadSections,
  for (final s in ContentSection.values)
    if (!leadSections.contains(s) && (s != ContentSection.listening || voice)) s,
];
