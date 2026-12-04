import '../../../../l10n/gen/app_localizations.dart';
import '../../data/word_packs.dart';

/// Readable, translated name of a word-pack topic or branch id
/// ('home', 'study_and_work', 'study_and_work.career_and_travel').
///
/// Order: a title the app-language pack ships, then the English pack's title,
/// then the app's own translation of known topic ids, then the id made readable
/// ('hobbies_and_sports' -> 'Hobbies & sports'). Raw ids are never shown.
String packTopicName(AppLocalizations l10n, String id, WordPack mine, WordPack en) {
  final titled = mine.names[id] ?? en.names[id];
  if (titled != null && titled.isNotEmpty && titled != id) return titled;
  final parts = [
    for (final s in id.split('.'))
      if (s.isNotEmpty && s != 'general' && s != 'core') s,
  ];
  final last = parts.isEmpty ? id : parts.last;
  return knownTopicName(l10n, last) ?? readableTopicId(last);
}

/// The app's translation of a common topic id, or null.
String? knownTopicName(AppLocalizations l10n, String id) => switch (id) {
  'home' => l10n.packTopicHome,
  'life' => l10n.packTopicLife,
  'study' => l10n.packTopicStudy,
  'world' => l10n.packTopicWorld,
  'study_and_work' => l10n.packTopicStudyWork,
  'daily_life' => l10n.packTopicDailyLife,
  'core_basics' || 'basics' => l10n.packTopicBasics,
  'advanced_topics' => l10n.packTopicAdvanced,
  'travel' => l10n.packTopicTravel,
  'work' => l10n.packTopicWork,
  'health' => l10n.packTopicHealth,
  'career_and_travel' => l10n.packTopicCareerTravel,
  'society_and_tech' => l10n.packTopicSocietyTech,
  'food_and_drink' => l10n.packTopicFoodDrink,
  _ => null,
};

/// 'hobbies_and_sports' -> 'Hobbies & sports'.
String readableTopicId(String id) {
  final words = id.replaceAll('_and_', ' & ').replaceAll('_', ' ').trim();
  if (words.isEmpty) return id;
  return words[0].toUpperCase() + words.substring(1);
}
