import '../data/word_packs.dart';
import 'taxonomy.dart';

/// A pack seen through the section system: every key 'oldBranch.concept' becomes
/// 'group.leaf.concept' (same for all languages), so the pack's tree is the new 3-level tree.
extension WordPackRegroup on WordPack {
  /// [localNames] are this language's section titles ('home', 'home.kitchen_dishes'); the English
  /// pack gets the taxonomy's English titles, which every other language falls back to.
  WordPack regrouped(Taxonomy t, {Map<String, String> localNames = const {}, bool english = false}) {
    Map<String, V> remap<V>(Map<String, V> m) {
      final out = <String, V>{};
      for (final e in m.entries) {
        out.putIfAbsent(t.remapKey(e.key), () => e.value);
      }
      return out;
    }

    final newItems = remap(items);
    final seen = <String>{};
    for (final k in newItems.keys) {
      final p = k.split('.');
      seen.add(p.length >= 2 ? '${p[0]}.${p[1]}' : k);
    }
    int rank(String branch) {
      final leaf = branch.split('.').last;
      final group = t.groupOfLeaf(leaf);
      if (group == null) return 1 << 20;
      var i = 0;
      for (final g in t.groups) {
        for (final s in g.children) {
          for (final l in s.children) {
            if (l.id == leaf) return i;
            i++;
          }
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
    );
  }
}
