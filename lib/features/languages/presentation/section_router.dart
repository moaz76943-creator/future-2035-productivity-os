import 'package:material_ui/material_ui.dart';

import '../domain/content_manifest.dart';
import 'daily_path_screen.dart';
import 'dialect_compare_screen.dart';
import 'exercises_screen.dart';
import 'explanation_screens.dart';
import 'language_screen.dart';
import 'leech_screen.dart';
import 'letters_screen.dart';
import 'listening_letters.dart';
import 'more_sections.dart';
import 'reading_screens.dart';
import 'sentences_screen.dart';
import 'stories_tracks.dart';
import 'verbs_screen.dart';
import 'words_screen.dart';

/// What `/learn/:lang/:section` opens.
///
/// Sections that travel as packs and the three that are built on the phone
/// share one address space, because the learner does not care which kind a
/// row is. An unknown id goes back to the language rather than to a blank
/// page.
Widget learnSectionPage(String code, String sectionId, String back, {DateTime? today}) {
  // Injectable for tests; the route has no ref to ask clockProvider with.
  final now = today ?? DateTime.now();
  return switch (sectionId) {
    'daily_path' => DailyPathScreen(contentCode: code, backTag: back),
    'leech_treatment' => LeechScreen(contentCode: code, backTag: back),
    'dialect_compare' => DialectCompareScreen(contentCode: code, backTag: back),
    // The challenge is an exercise session seeded by the date, so it is the
    // same all day and different tomorrow, with no server to ask.
    'daily_challenge' => ExercisesScreen(
      contentCode: code,
      backTag: back,
      seed: now.year * 372 + now.month * 31 + now.day,
    ),
    _ => switch (ContentSection.byId(sectionId)) {
      ContentSection.words => WordsScreen(contentCode: code, backTag: back),
      ContentSection.sentences => SentencesScreen(contentCode: code, backTag: back),
      ContentSection.verbs => VerbsScreen(contentCode: code, backTag: back),
      ContentSection.conversations => ConversationsScreen(contentCode: code, backTag: back),
      ContentSection.collocations => CollocationsScreen(contentCode: code, backTag: back),
      ContentSection.grammar => GrammarScreen(contentCode: code, backTag: back),
      ContentSection.gradedTexts => GradedTextsScreen(contentCode: code, backTag: back),
      ContentSection.numbersTime => NumbersTimeScreen(contentCode: code, backTag: back),
      ContentSection.wordFamilies => WordFamiliesScreen(contentCode: code, backTag: back),
      ContentSection.synonymsAntonyms => SynonymsScreen(contentCode: code, backTag: back),
      ContentSection.commonErrors => CommonErrorsScreen(contentCode: code, backTag: back),
      ContentSection.idioms => IdiomsScreen(contentCode: code, backTag: back),
      ContentSection.prepositions => PrepositionsScreen(contentCode: code, backTag: back),
      ContentSection.letters => LettersScreen(contentCode: code, backTag: back),
      ContentSection.exercises => ExercisesScreen(contentCode: code, backTag: back),
      ContentSection.listening => ListeningScreen(contentCode: code, backTag: back),
      ContentSection.stories => StoriesScreen(contentCode: code, backTag: back),
      ContentSection.goalTracks => GoalTracksScreen(contentCode: code, backTag: back),
      null => LanguageScreen(contentCode: code, backTag: back),
    },
  };
}
