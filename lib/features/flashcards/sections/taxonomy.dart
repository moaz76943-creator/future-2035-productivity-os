import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

enum SecKind { group, section, leaf, custom, other }

/// One node of the fixed section tree (group -> section -> leaf) or a node the user made.
/// [uid] is unique across kinds ('g:home', 's:kitchen', 'l:kitchen_dishes', 'c:u3').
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

  String get uid => '${kind.name.substring(0, 1)}:$id';

  /// Nodes that hold words of their own (a card can sit in them).
  bool get holdsWords => kind == SecKind.leaf || kind == SecKind.custom || kind == SecKind.other;
}

/// The fixed, language-independent section system (assets/taxonomy/*.json, built by
/// tool/taxonomy/build.py). Pack keys are 'oldBranch.concept'; [remapKey] turns them into
/// 'group.leaf.concept', the same for every language.
class Taxonomy {
  Taxonomy._(this.groups, this._defaults, this._split) {
    for (final g in groups) {
      for (final s in g.children) {
        for (final l in s.children) {
          _leafGroup[l.id] = g.id;
          _leaves[l.id] = l;
          _byUid[l.uid] = l;
        }
        _byUid[s.uid] = s;
      }
      _byUid[g.uid] = g;
    }
  }

  final List<SecNode> groups;
  final Map<String, String> _defaults;
  final Map<String, Map<String, String>> _split;
  final _leafGroup = <String, String>{};
  final _leaves = <String, SecNode>{};
  final _byUid = <String, SecNode>{};

  static Taxonomy parse(String sectionsJson, String aliasJson) {
    final t = jsonDecode(sectionsJson) as Map<String, dynamic>;
    final a = jsonDecode(aliasJson) as Map<String, dynamic>;
    SecNode node(SecKind k, Map<String, dynamic> m, List<SecNode> kids) => SecNode(
      kind: k,
      id: '${m['id']}',
      en: '${m['en']}',
      emoji: '${m['emoji']}',
      children: kids,
    );
    final groups = [
      for (final g in (t['groups'] as List<dynamic>).cast<Map<String, dynamic>>())
        node(SecKind.group, g, [
          for (final s in (g['sections'] as List<dynamic>).cast<Map<String, dynamic>>())
            node(SecKind.section, s, [
              for (final l in (s['leaves'] as List<dynamic>).cast<Map<String, dynamic>>()) node(SecKind.leaf, l, const []),
            ]),
        ]),
    ];
    return Taxonomy._(
      groups,
      {for (final e in (a['defaults'] as Map<String, dynamic>).entries) e.key: '${e.value}'},
      {
        for (final e in (a['split'] as Map<String, dynamic>).entries)
          e.key: {
            for (final c in (e.value as Map<String, dynamic>).entries) c.key: '${c.value}',
          },
      },
    );
  }

  static Future<Taxonomy> fromAssets() async => parse(
    await rootBundle.loadString('assets/taxonomy/sections.json'),
    await rootBundle.loadString('assets/taxonomy/alias.json'),
  );

  SecNode? leaf(String id) => _leaves[id];

  /// Any fixed node by its uid ('g:home', 's:kitchen', 'l:kitchen_dishes').
  SecNode? byUid(String uid) => _byUid[uid];

  String? groupOfLeaf(String leafId) => _leafGroup[leafId];

  /// Old key 'life.kitchen.bowl' -> 'home.kitchen_dishes.bowl'. Keys of branches the taxonomy
  /// does not know (list packs) are returned unchanged.
  String remapKey(String key) {
    final dot = key.lastIndexOf('.');
    if (dot < 1) return key;
    final branch = key.substring(0, dot);
    final cid = key.substring(dot + 1);
    final fallback = _defaults[branch];
    if (fallback == null) return key;
    final leaf = _split[branch]?[cid] ?? fallback;
    final group = _leafGroup[leaf];
    return group == null ? key : '$group.$leaf.$cid';
  }

  /// Leaf id of a (new or old) pack key, or null for keys outside the taxonomy.
  String? leafOfKey(String key) {
    final parts = key.split('.');
    if (parts.length >= 3 && _leaves.containsKey(parts[1]) && _leafGroup[parts[1]] == parts[0]) {
      return parts[1];
    }
    final mapped = remapKey(key);
    return mapped == key ? null : mapped.split('.')[1];
  }

  /// Titles of one language by id ('home', 'home.kitchen_dishes') from its English-keyed names;
  /// titles it lacks are left out (the English pack's title is the fallback).
  Map<String, String> localTitles(Map<String, String> byEnglish) => {
    for (final g in groups) ...{
      if (byEnglish[g.en] case final t?) g.id: t,
      for (final s in g.children)
        for (final l in s.children)
          if (byEnglish[l.en] case final t?) '${g.id}.${l.id}': t,
    },
  };

  /// English titles by id ('home', 'home.kitchen_dishes'), the fallback for every language.
  Map<String, String> get englishNames => {
    for (final g in groups) ...{
      g.id: g.en,
      for (final s in g.children)
        for (final l in s.children) '${g.id}.${l.id}': l.en,
    },
  };
}
