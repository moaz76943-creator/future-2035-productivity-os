import 'section_edits.dart';
import 'taxonomy.dart';

/// Counts for one section (and, summed, for everything under it).
class SectionStats {
  const SectionStats({this.total = 0, this.due = 0, this.fresh = 0, this.mastered = 0});

  final int total;
  final int due;
  final int fresh;
  final int mastered;

  SectionStats operator +(SectionStats o) => SectionStats(
    total: total + o.total,
    due: due + o.due,
    fresh: fresh + o.fresh,
    mastered: mastered + o.mastered,
  );

  /// 0..1 share of mastered cards (the small progress ring).
  double get progress => total == 0 ? 0 : mastered / total;
}

/// A section as the screen shows it: title after the user's edits, counts, visible children.
class SectionView {
  const SectionView({
    required this.node,
    required this.title,
    required this.stats,
    required this.children,
    required this.pinned,
    this.parent = 'root',
  });

  final SecNode node;
  final String title;
  final SectionStats stats;
  final List<SectionView> children;
  final bool pinned;
  final String parent;

  String get uid => node.uid;
  String get emoji => node.emoji;
}

/// Ids of the word-holding nodes (section ids and custom ids, no prefix) -> counts of the cards
/// in them. Merged nodes are folded into their target; hidden and empty parts are left out.
/// Two levels only: a group (or a card of the user's at the top) and the sections inside it.
List<SectionView> buildSectionTree({
  required Taxonomy tax,
  required SectionEdits rawEdits,
  required Map<String, SectionStats> statsById,
  required String Function(SecNode node) nameOf,
  String otherTitle = '',
}) {
  final edits = rawEdits.migrated(tax.migrateUid, follows: tax.editFollows);
  final byUid = <String, SectionStats>{};
  for (final e in statsById.entries) {
    final uid = _uidOfId(e.key, tax);
    final target = edits.resolve(uid);
    byUid[target] = (byUid[target] ?? const SectionStats()) + e.value;
  }

  // Where a section of the user's belongs: 'root' or a group, or (when it was made inside a
  // section or deeper) the top-level node above it, so the tree never gets a third level.
  final customById = {for (final c in edits.custom) c.uid: c};
  String topOf(CustomSection c) {
    var p = c.parent;
    for (var i = 0; i < 4; i++) {
      final up = customById[p];
      if (up == null) break;
      if (up.parent == 'root') return up.uid;
      p = up.parent;
    }
    if (p.startsWith('l:')) {
      final g = tax.groupOfSection(p.substring(2));
      return g == null ? 'root' : 'g:$g';
    }
    return p == 'root' || tax.byUid(p) != null ? p : 'root';
  }

  List<SecNode> customUnder(String parentUid) => [
    for (final c in edits.custom)
      if (topOf(c) == parentUid)
        SecNode(kind: SecKind.custom, id: c.id, en: c.title, emoji: c.emoji),
  ];

  SectionView? view(SecNode n, String parent) {
    if (edits.hidden.contains(n.uid) || edits.merged.containsKey(n.uid)) return null;
    final kids = _ordered([...n.children, ...customUnder(n.uid)], edits, n.uid);
    final views = [for (final k in kids) ?view(k, n.uid)];
    var stats = n.holdsWords ? (byUid[n.uid] ?? const SectionStats()) : const SectionStats();
    for (final v in views) {
      stats += v.stats;
    }
    if (stats.total == 0 && n.kind != SecKind.custom) return null;
    return SectionView(
      node: n,
      title: edits.titles[n.uid] ?? (n.kind == SecKind.custom ? n.en : nameOf(n)),
      stats: stats,
      children: views,
      pinned: edits.pinned.contains(n.uid),
      parent: parent,
    );
  }

  final roots = _ordered([...tax.groups, ...customUnder('root')], edits, 'root');
  final out = [for (final r in roots) ?view(r, 'root')];
  final other = byUid['o:other'];
  if (other != null && other.total > 0) {
    out.add(
      SectionView(
        node: const SecNode(kind: SecKind.other, id: 'other', en: '', emoji: '🗂️'),
        title: otherTitle,
        stats: other,
        children: const [],
        pinned: false,
      ),
    );
  }
  return out;
}

String _uidOfId(String id, Taxonomy tax) {
  if (id == 'other') return 'o:other';
  if (tax.section(id) != null) return 'l:${tax.canonicalId(id)}';
  return 'c:$id';
}

/// [nodes] in the user's order for [parentUid]; nodes it does not list keep their normal place
/// after the listed ones; pinned nodes come first.
List<SecNode> _ordered(List<SecNode> nodes, SectionEdits edits, String parentUid) {
  final saved = edits.order[parentUid] ?? const <String>[];
  final pos = {for (final (i, u) in saved.indexed) u: i};
  final base = {for (final (i, n) in nodes.indexed) n.uid: i};
  final sorted = [...nodes]
    ..sort((a, b) {
      final pa = edits.pinned.indexOf(a.uid);
      final pb = edits.pinned.indexOf(b.uid);
      if ((pa >= 0) != (pb >= 0)) return pa >= 0 ? -1 : 1;
      if (pa >= 0 && pb >= 0) return pa.compareTo(pb);
      final oa = pos[a.uid] ?? (1 << 20) + base[a.uid]!;
      final ob = pos[b.uid] ?? (1 << 20) + base[b.uid]!;
      return oa.compareTo(ob);
    });
  return sorted;
}
