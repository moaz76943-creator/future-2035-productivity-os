import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

enum SecKind { group, section, custom, other }

/// One node of the fixed two-level tree (group -> section) or a node the user made.
/// [uid] is unique across kinds ('g:home', 'l:kitchen', 'c:u3'); sections keep the 'l:' prefix
/// they had as leaves, so edits saved by older versions still find them.
class SecNode {
  const SecNode({
    required this.kind,
    required this.id,
    required this.en,
    required this.emoji,
    this.children = const [],
  });

  final SecKind kind;
  final String id;
  final String en;
  final String emoji;
  final List<SecNode> children;

  String get uid => '${kind == SecKind.section ? 'l' : kind.name.substring(0, 1)}:$id';

  /// Nodes that hold words of their own (a card can sit in them).
  bool get holdsWords => kind != SecKind.group;

  /// A group or section of phrases (ids 'ph_...'), shown on the phrases side.
  bool get isPhrase => id.startsWith('ph_');
}

/// The fixed, language-independent section system (assets/taxonomy/*.json, built by
/// tool/taxonomy/build.py). Pack keys are 'oldBranch.concept'; [remapKey] turns them into
/// 'group.section.concept', the same for every language.
class Taxonomy {
  Taxonomy._(
    this.groups,
    this._defaults,
    this._split,
    this._legacy,
    this._oldSections,
    this._retired,
  ) {
    for (final g in groups) {
      for (final s in g.children) {
        _sectionGroup[s.id] = g.id;
        _sections[s.id] = s;
        _byUid[s.uid] = s;
      }
      _byUid[g.uid] = g;
    }
  }

  final List<SecNode> groups;
  final Map<String, String> _defaults;
  final Map<String, Map<String, String>> _split;

  /// Ids of the earlier 3-level tree: leaf id -> the section it was merged into.
  final Map<String, String> _legacy;

  /// Earlier middle level: old section id -> its group id.
  final Map<String, String> _oldSections;

  /// Sections split into several ('bedroom_bath' -> 'bedroom'): a saved edit follows the
  /// first successor, unlike a leaf merged into a bigger section.
  final Map<String, String> _retired;
  final _sectionGroup = <String, String>{};
  final _sections = <String, SecNode>{};
  final _byUid = <String, SecNode>{};

  static Taxonomy parse(String sectionsJson, String aliasJson, [String? phrasesJson]) {
    final t = jsonDecode(sectionsJson) as Map<String, dynamic>;
    final a = jsonDecode(aliasJson) as Map<String, dynamic>;
    SecNode node(SecKind k, Map<String, dynamic> m, List<SecNode> kids) => SecNode(
      kind: k,
      id: '${m['id']}',
      en: '${m['en']}',
      emoji: '${m['emoji']}',
      children: kids,
    );
    Map<String, String> strings(Object? v) => {
      if (v is Map<String, dynamic>)
        for (final e in v.entries) e.key: '${e.value}',
    };
    List<SecNode> groupsOf(Map<String, dynamic> json) => [
      for (final g in (json['groups'] as List<dynamic>).cast<Map<String, dynamic>>())
        node(SecKind.group, g, [
          for (final s in (g['sections'] as List<dynamic>).cast<Map<String, dynamic>>())
            node(SecKind.section, s, const []),
        ]),
    ];
    final groups = [
      ...groupsOf(t),
      if (phrasesJson != null) ...groupsOf(jsonDecode(phrasesJson) as Map<String, dynamic>),
    ];
    return Taxonomy._(
      groups,
      strings(a['defaults']),
      {for (final e in (a['split'] as Map<String, dynamic>).entries) e.key: strings(e.value)},
      strings(a['leaves']),
      strings(a['oldSections']),
      strings(a['retired']),
    );
  }

  static Future<Taxonomy> fromAssets() async => parse(
    await rootBundle.loadString('assets/taxonomy/sections.json'),
    await rootBundle.loadString('assets/taxonomy/alias.json'),
    await rootBundle.loadString('assets/taxonomy/phrases.json'),
  );

  /// The section with this id; ids of the earlier leaf level count as the section they joined.
  SecNode? section(String id) => _sections[canonicalId(id)];

  /// [id] of a section as it is today (an old leaf id becomes the section that absorbed it).
  String canonicalId(String id) => _sections.containsKey(id) ? id : (_legacy[id] ?? id);

  /// Any fixed node by its uid ('g:home', 'l:kitchen').
  SecNode? byUid(String uid) => _byUid[uid];

  String? groupOfSection(String id) => _sectionGroup[canonicalId(id)];

  /// Whether an edit saved on [uid] should follow it to today's uid. True for a section
  /// that was split; a leaf merged into a bigger section keeps its cards, not its title.
  bool editFollows(String uid) => uid.startsWith('l:') && _retired.containsKey(uid.substring(2));

  /// Today's uid for a uid saved by an older version ('l:bedroom_bath' -> 'l:bedroom'); a
  /// removed middle level ('s:kitchen') maps to its group ('g:home'); anything else is unchanged.
  String migrateUid(String uid) {
    if (uid.startsWith('l:')) return 'l:${canonicalId(uid.substring(2))}';
    if (uid.startsWith('s:')) {
      final g = _oldSections[uid.substring(2)];
      return g == null ? uid : 'g:$g';
    }
    return uid;
  }

  /// Old key 'life.kitchen.bowl' -> 'home.kitchen.bowl'. Keys of branches the taxonomy
  /// does not know (list packs) are returned unchanged.
  String remapKey(String key) {
    final dot = key.lastIndexOf('.');
    if (dot < 1) return key;
    final branch = key.substring(0, dot);
    final cid = key.substring(dot + 1);
    final fallback = _defaults[branch];
    if (fallback == null) {
      // Already in 'group.section' form, but the section may be retired: list maps built
      // before the split still say 'home.bedroom_bath'.
      final p = branch.split('.');
      if (p.length == 2) {
        final id = canonicalId(p[1]);
        if (id != p[1] && _sectionGroup[id] == p[0]) return '${p[0]}.$id.$cid';
      }
      return key;
    }
    final section = _split[branch]?[cid] ?? fallback;
    final group = _sectionGroup[section];
    return group == null ? key : '$group.$section.$cid';
  }

  /// Section id of a (new or old) pack key, or null for keys outside the taxonomy.
  String? sectionOfKey(String key) {
    final parts = key.split('.');
    // Phrase packs: 'phrases.<section>.<id>' sits in the phrase section 'ph_<section>'.
    if (parts.length >= 3 && parts[0] == 'phrases') {
      final id = 'ph_${parts[1]}';
      return _sections.containsKey(id) ? id : null;
    }
    if (parts.length >= 3) {
      final id = canonicalId(parts[1]);
      if (_sectionGroup[id] == parts[0]) return id;
    }
    final mapped = remapKey(key);
    return mapped == key ? null : mapped.split('.')[1];
  }

  /// Titles of one language by id ('home', 'home.kitchen') from its English-keyed names;
  /// titles it lacks are left out (the English pack's title is the fallback).
  Map<String, String> localTitles(Map<String, String> byEnglish) => {
    for (final g in groups) ...{
      g.id: ?byEnglish[g.en],
      for (final s in g.children) '${g.id}.${s.id}': ?byEnglish[s.en],
    },
  };

  /// English titles by id ('home', 'home.kitchen'), the fallback for every language.
  Map<String, String> get englishNames => {
    for (final g in groups) ...{g.id: g.en, for (final s in g.children) '${g.id}.${s.id}': s.en},
  };
}
