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
