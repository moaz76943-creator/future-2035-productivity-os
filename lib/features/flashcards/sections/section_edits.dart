import 'dart:convert';

/// A section the user made. [parent] is 'root' (a top-level card, like a group) or the uid of a
/// group or of another top-level node of the user's (two levels only).
class CustomSection {
  const CustomSection({
    required this.id,
    required this.parent,
    required this.title,
    this.emoji = '📁',
  });

  /// 'u1', 'u2', ... (card tags are 'sec_u1').
  final String id;
  final String parent;
  final String title;
  final String emoji;

  String get uid => 'c:$id';

  Map<String, Object?> toJson() => {'id': id, 'parent': parent, 'title': title, 'emoji': emoji};
}

/// Everything the user changed on top of the fixed section tree. Kept in the settings store
/// (key_values), never touched by a word-pack update: packs only add words, and these edits only
/// refer to section ids, so nothing the user did is lost or undone.
class SectionEdits {
  const SectionEdits({
    this.titles = const {},
    this.hidden = const {},
    this.pinned = const [],
    this.order = const {},
    this.custom = const [],
    this.merged = const {},
    this.nextId = 1,
  });

  static const storeKey = 'flash.sections.v1';

  /// uid -> the user's own title.
  final Map<String, String> titles;
  final Set<String> hidden;

  /// Pinned uids, first on top inside their parent.
  final List<String> pinned;

  /// parent uid ('root' for the top level) -> the children's uids in the user's order.
  final Map<String, List<String>> order;
  final List<CustomSection> custom;

  /// uid of a word-holding node -> uid of the node it was merged into (its cards show there).
  final Map<String, String> merged;
  final int nextId;

  SectionEdits _copy({
    Map<String, String>? titles,
    Set<String>? hidden,
    List<String>? pinned,
    Map<String, List<String>>? order,
    List<CustomSection>? custom,
    Map<String, String>? merged,
    int? nextId,
  }) => SectionEdits(
    titles: titles ?? this.titles,
    hidden: hidden ?? this.hidden,
    pinned: pinned ?? this.pinned,
    order: order ?? this.order,
    custom: custom ?? this.custom,
    merged: merged ?? this.merged,
    nextId: nextId ?? this.nextId,
  );

  /// The edits seen through [move] (today's uid for one saved by an older version, see
  /// Taxonomy.migrateUid). A title, hide or pin made on a part that was merged into a bigger
  /// section is dropped (it would change the whole section), while one [follows] accepts — a section
  /// that was split — carries its title, hide and pin to the first successor. Merges, order and parents of
  /// the user's own sections follow the move. The stored data is not rewritten.
  SectionEdits migrated(String Function(String uid) move, {bool Function(String uid)? follows}) {
    bool keep(String u) => move(u) == u || (follows?.call(u) ?? false);
    List<String> mapped(List<String> l) => {for (final u in l) move(u)}.toList();
    // The successor's own title wins over one carried in from the section that was split.
    final titles = <String, String>{
      for (final e in this.titles.entries)
        if (keep(e.key) && move(e.key) != e.key) move(e.key): e.value,
      for (final e in this.titles.entries)
        if (move(e.key) == e.key) e.key: e.value,
    };
    return SectionEdits(
      titles: titles,
      hidden: {
        for (final u in hidden)
          if (keep(u)) move(u),
      },
      pinned: mapped([
        for (final u in pinned)
          if (keep(u)) u,
      ]),
      order: {
        for (final e in order.entries)
          if (keep(e.key) || e.key == 'root') move(e.key): mapped(e.value),
      },
      custom: [
        for (final c in custom)
          CustomSection(id: c.id, parent: move(c.parent), title: c.title, emoji: c.emoji),
      ],
      merged: {
        for (final e in merged.entries)
          if (move(e.key) != move(e.value)) move(e.key): move(e.value),
      },
      nextId: nextId,
    );
  }

  SectionEdits rename(String uid, String title) {
    final t = {...titles};
    final clean = title.trim();
    if (clean.isEmpty) {
      t.remove(uid);
    } else {
      t[uid] = clean;
    }
    return _copy(titles: t);
  }

  SectionEdits setHidden(String uid, bool value) =>
      _copy(hidden: value ? {...hidden, uid} : ({...hidden}..remove(uid)));

  SectionEdits setPinned(String uid, bool value) {
    final p = [...pinned]..remove(uid);
    return _copy(pinned: value ? [...p, uid] : p);
  }

  SectionEdits reorder(String parent, List<String> uids) => _copy(
    order: {
      ...order,
      parent: [...uids],
    },
  );

  /// New section under [parent]; its id is [nextId] and the next call uses the following one.
  (SectionEdits, CustomSection) addCustom(String parent, String title, {String emoji = '📁'}) {
    final node = CustomSection(
      id: 'u$nextId',
      parent: parent,
      title: title.trim(),
      emoji: emoji.trim().isEmpty ? '📁' : emoji.trim(),
    );
    return (_copy(custom: [...custom, node], nextId: nextId + 1), node);
  }

  /// Deletes a section the user made (its cards fall back to "my words"; no card is deleted).
  SectionEdits removeCustom(String uid) => _copy(
    custom: [
      for (final c in custom)
        if (c.uid != uid) c,
    ],
    titles: {...titles}..remove(uid),
    hidden: {...hidden}..remove(uid),
    pinned: [
      for (final p in pinned)
        if (p != uid) p,
    ],
    merged: {
      for (final e in merged.entries)
        if (e.key != uid && e.value != uid) e.key: e.value,
    },
  );

  /// Shows the cards of [uid] inside [target]; [uid] itself disappears from the lists.
  SectionEdits mergeInto(String uid, String target) =>
      uid == target || resolve(target) == uid ? this : _copy(merged: {...merged, uid: target});

  SectionEdits unmerge(String uid) => _copy(merged: {...merged}..remove(uid));

  /// Where the cards of [uid] are shown after merges (follows a chain, never loops).
  String resolve(String uid) {
    var cur = uid;
    for (var i = 0; i < 8; i++) {
      final next = merged[cur];
      if (next == null) return cur;
      cur = next;
    }
    return cur;
  }

  String encode() => jsonEncode({
    'titles': titles,
    'hidden': hidden.toList(),
    'pinned': pinned,
    'order': order,
    'custom': [for (final c in custom) c.toJson()],
    'merged': merged,
    'next': nextId,
  });

  static SectionEdits decode(String? raw) {
    if (raw == null || raw.isEmpty) return const SectionEdits();
    try {
      final j = jsonDecode(raw);
      if (j is! Map) return const SectionEdits();
      Map<String, String> strings(Object? v) => {
        if (v is Map)
          for (final e in v.entries)
            if (e.value is String) '${e.key}': e.value as String,
      };
      List<String> list(Object? v) => [
        if (v is List)
          for (final e in v)
            if (e is String) e,
      ];
      return SectionEdits(
        titles: strings(j['titles']),
        hidden: list(j['hidden']).toSet(),
        pinned: list(j['pinned']),
        order: {
          if (j['order'] is Map)
            for (final e in (j['order'] as Map).entries) '${e.key}': list(e.value),
        },
        custom: [
          if (j['custom'] is List)
            for (final c in (j['custom'] as List))
              if (c is Map && c['id'] is String && c['title'] is String)
                CustomSection(
                  id: c['id'] as String,
                  parent: '${c['parent'] ?? 'root'}',
                  title: c['title'] as String,
                  emoji: '${c['emoji'] ?? '📁'}',
                ),
        ],
        merged: strings(j['merged']),
        nextId: j['next'] is int ? j['next'] as int : 1,
      );
    } on Object {
      return const SectionEdits();
    }
  }
}
