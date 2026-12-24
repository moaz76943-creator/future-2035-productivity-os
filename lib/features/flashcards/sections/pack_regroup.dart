import '../data/word_packs.dart';
import 'taxonomy.dart';

/// A pack seen through the section system: every key 'oldBranch.concept' becomes
/// 'group.section.concept' (same for all languages), so the pack's tree is the 2-level tree.
extension WordPackRegroup on WordPack {
  /// [localNames] are this language's section titles ('home', 'home.kitchen'); [listSections] puts
  /// the list words into sections (assets/taxonomy/vmap); the English
  /// pack gets the taxonomy's English titles, which every other language falls back to.
  WordPack regrouped(
    Taxonomy t, {
    Map<String, String> localNames = const {},
    bool english = false,
    Map<String, String> listSections = const {},
  }) {
    // List words (keys without a branch) sit in the 'group.section' the language's list map gives.
    String newKey(String key) {
      final home = listSections[key];
      return home == null ? t.remapKey(key) : '$home.$key';
    }

    Map<String, V> remap<V>(Map<String, V> m) {
      final out = <String, V>{};
      for (final e in m.entries) {
        out.putIfAbsent(newKey(e.key), () => e.value);
      }
      return out;
    }

    final newItems = remap(items);
    final sources = <String, String>{};
    final ambiguous = <String>{};
    for (final key in items.keys) {
      final next = newKey(key);
      final source = sourceConceptOf(key);
      if (source == null || sources.containsKey(next)) {
        ambiguous.add(next);
      } else {
        sources[next] = source;
      }
    }
    for (final key in ambiguous) {
      sources.remove(key);
    }
    final seen = <String>{};
    for (final k in newItems.keys) {
      final p = k.split('.');
      seen.add(p.length >= 2 ? '${p[0]}.${p[1]}' : k);
    }
    int rank(String branch) {
      final id = branch.split('.').last;
      var i = 0;
      for (final g in t.groups) {
        for (final s in g.children) {
          if (s.id == id) return i;
          i++;
        }
      }
      return 1 << 20;
    }

    final branches = seen.toList()..sort((a, b) => rank(a).compareTo(rank(b)));
    return WordPack(
      names: {if (english) ...t.englishNames, ...localNames},
      items: newItems,
      emoji: remap(emoji),
      scale: scale,
      levels: remap(levels),
      fallbackMeanings: remap(fallbackMeanings),
      glosses: remap(glosses),
      branchOrder: branches,
      sourceConcepts: sources,
    );
  }
}
