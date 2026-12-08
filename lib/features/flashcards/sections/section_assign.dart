import '../data/word_packs.dart';
import 'taxonomy.dart';

const _tagPrefix = 'sec_';

/// The section id a card was put in by hand ('sec_kitchen_dishes' -> 'kitchen_dishes'), or null.
String? sectionTagOf(String tags) {
  for (final t in tags.split(RegExp(r'[\s,]+'))) {
    if (t.startsWith(_tagPrefix) && t.length > _tagPrefix.length) return t.substring(_tagPrefix.length);
  }
  return null;
}

/// [tags] with the card's section replaced by [id] (null = no hand-made section). Other tags
/// (level, topic, the user's own) stay exactly as they were.
String withSectionTag(String tags, String? id) {
  final rest = [
    for (final t in tags.split(RegExp(r'[\s,]+')))
      if (t.isNotEmpty && !t.startsWith(_tagPrefix)) t,
  ];
  return [...rest, if (id != null) '$_tagPrefix$id'].join(' ');
}

/// Lower-cased word -> section id for one regrouped pack (first word wins), so cards made from a
/// pack before the section system still land in their section without any change to the card.
Map<String, String> sectionByWord(WordPack pack, Taxonomy t) {
  final out = <String, String>{};
  for (final e in pack.items.entries) {
    final id = t.sectionOfKey(e.key);
    if (id != null) out.putIfAbsent(e.value.trim().toLowerCase(), () => id);
  }
  return out;
}

/// Section id of a card: its own tag, else the pack word it was made from, else null ("my words").
String? sectionOfCard({required String tags, required String front, required Map<String, String> byWord}) =>
    sectionTagOf(tags) ?? byWord[front.trim().toLowerCase()];
