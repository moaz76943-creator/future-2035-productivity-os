/// The six browsing levels, as an assignment layer over content that never
/// moves.
///
/// Every sound record in sixteen sections carries a level (1-5 on the path,
/// 6 the extended library), a shelf, a browsing unit and an order inside
/// its level, in one small file per language (`<lang>/levels.jsonl.gz`,
/// built by df_addons/levels and gated by the pack builder, which refuses
/// a pack whose levels do not cover its records). The ids are the content's
/// own ids, letter for letter, so this layer can organise and filter
/// without ever touching progress: SRS and cards stay keyed on the id, and
/// a level is a property of how a screen shows a record, never of the
/// record's identity.
///
/// There is no placement test here and nothing may invent one. The learner
/// picks a level, or picks "all", and can open any other level at any time;
/// the manifest says `placement_test: null` for exactly that reason, and
/// this file has no field a later screen could mistake for a score.
library;

import 'record_access.dart';

/// One level's name and hint, as the manifest carries them once at its top.
///
/// Names exist in Arabic and English today, and the hint in Arabic only.
/// [nameFor] therefore gives an Arabic interface its own name and every
/// other interface the English one beside the translated word for "level"
/// the screen already prints; inventing 79 names in Dart would be worse,
/// and the ARB keys that should replace this are listed, with their Arabic
/// and English values, in df_addons/levels/arb_keys.md for the translation
/// pass. A hint is only ever shown to the interface it was written in.
class LevelDefinition {
  const LevelDefinition({
    required this.level,
    required this.key,
    required this.names,
    this.hints = const {},
  });

  final int level;

  /// `foundation`, `building`, ... `library`. Stable, never displayed.
  final String key;

  /// Language code -> name (`ar`, `en` today).
  final Map<String, String> names;
  final Map<String, String> hints;

  bool get isLibrary => level == 6;

  String nameFor(String languageCode) =>
      names[languageCode] ?? names['en'] ?? names.values.firstOrNull ?? key;

  String? hintFor(String languageCode) => hints[languageCode];

  static LevelDefinition? parse(Object? j) {
    if (j is! Map) return null;
    final level = j['level'];
    if (level is! int || level < 1 || level > 6) return null;
    final names = <String, String>{};
    final hints = <String, String>{};
    for (final e in j.entries) {
      final k = '${e.key}';
      final v = e.value;
      if (v is! String || v.isEmpty) continue;
      // `ar`, `en`, and whatever a later manifest adds, beside `ar_hint`.
      // Reading the shape rather than two hard-coded codes is what lets a
      // translated manifest land without an app change.
      if (k.endsWith('_hint')) {
        hints[k.substring(0, k.length - 5)] = v;
      } else if (k != 'key') {
        names[k] = v;
      }
    }
    if (names.isEmpty) return null;
    return LevelDefinition(
      level: level,
      key: j['key'] is String ? j['key'] as String : 'level$level',
      names: names,
      hints: hints,
    );
  }

  /// The definitions at the top of the manifest, in level order. A manifest
  /// built before levels has none, which is an answer, not an error: the
  /// screens then show the content exactly as they did before.
  static List<LevelDefinition> parseAll(Object? j) {
    final raw = j is Map ? j['levels'] : j;
    if (raw is! List) return const [];
    final out = [for (final v in raw) ?parse(v)]
      ..sort((a, b) => a.level.compareTo(b.level));
    // Six levels or none. Half a set of names would label some chips and
    // leave others as bare numbers, which reads as a bug in the content.
    return out.length == 6 && out.map((d) => d.level).toSet().length == 6 ? out : const [];
  }
}

/// One record's assignment.
class LevelRow {
  const LevelRow({
    required this.section,
    required this.id,
    required this.level,
    required this.shelf,
    required this.unit,
    required this.order,
    this.basis,
    this.group,
    this.duplicateOf,
  });

  final String section;
  final String id;
  final int level;

  /// `core`, `library` or `reference`. An identical duplicate word keeps
  /// its level and sits on the library shelf, so search finds it and a
  /// lesson does not repeat it.
  final String shelf;

  /// Browsing unit inside (section, level), 1-based, and the record's
  /// 1-based order in that level. Units are sitting-sized chunks; they
  /// carry no difficulty claim of their own.
  final int unit;
  final int order;

  /// Why this level: authored CEFR, concept frequency, script batches...
  /// Kept because the signals are not equally strong, and a screen that
  /// one day explains a level must not have to guess.
  final String? basis;

  /// The content's own topic where it has one, never invented from a rank.
  final String? group;
  final String? duplicateOf;

  bool get inLibrary => shelf == 'library' || level == 6;

  static LevelRow? parse(Rec j) {
    final section = j.s('section');
    final id = j.s('id');
    final level = j.i('level');
    if (section == null || id == null || level == null || level < 1 || level > 6) {
      return null;
    }
    return LevelRow(
      section: section,
      id: id,
      level: level,
      shelf: j.s('shelf') ?? (level == 6 ? 'library' : 'core'),
      unit: j.i('unit') ?? 1,
      order: j.i('order') ?? 0,
      basis: j.s('basis'),
      group: j.s('group'),
      duplicateOf: j.s('duplicate_of'),
    );
  }
}

/// One language's assignments, indexed by (section, id).
///
/// About 25,000 rows and a few hundred kilobytes unpacked, so this is a map
/// in memory built at first need, not a database and not a disk index.
class LevelIndex {
  LevelIndex(Iterable<LevelRow> rows)
    : rows = List.unmodifiable(rows),
      _by = {for (final r in rows) (r.section, r.id): r};

  factory LevelIndex.parse(List<Rec> records) =>
      LevelIndex([for (final r in records) ?LevelRow.parse(r)]);

  final List<LevelRow> rows;
  final Map<(String, String), LevelRow> _by;

  bool get isEmpty => rows.isEmpty;

  LevelRow? row(String section, String id) => _by[(section, id)];

  /// The assignment(s) a shipped record browses under.
  ///
  /// Three shapes, and the differences are the data's, not conveniences:
  ///
  /// * Most sections: the record's own id, looked up directly.
  /// * Exercises and listening are derived, so they inherit their source
  ///   record's level through the `srs_ref` the builder already ships. A
  ///   frozen copy in the levels file would go stale the day they are
  ///   regenerated, and a source that does not resolve returns nothing
  ///   here rather than an invented level; the builder names those ids in
  ///   the manifest, and the screen keeps them under "all".
  /// * A goal track is a container spanning levels, so its modules carry
  ///   the levels (`track/module`). Assigning the track one level would be
  ///   a lie about most of its modules, so a track browses under every
  ///   level its modules reach.
  List<LevelRow> rowsFor(String section, Rec record) {
    if (section == 'exercises' || section == 'listening') {
      final ref = record.nested('srs_ref');
      final from = ref?.s('section');
      final item = ref?.s('item_id');
      if (from == null || item == null) return const [];
      final r = row(from, item);
      return r == null ? const [] : [r];
    }
    if (section == 'goal_tracks') {
      final track = record.s('track_id');
      if (track == null) return const [];
      return [
        for (final m in record.maps('modules'))
          if (m.s('module_id') case final module?) ?row(section, '$track/$module'),
      ];
    }
    final r = row(section, recordId(section, record));
    return r == null ? const [] : [r];
  }
}

/// What a section's level chips need, computed once from what is actually
/// on the phone.
///
/// Counts come from the downloaded records, never from the manifest's
/// totals: a language whose words are here and whose stories are not must
/// not show a chip promising stories, and a level with nothing in this
/// section (grammar in 5, letters past 1 in an alphabet) gets no chip at
/// all instead of a chip that opens an empty page.
class LevelBrowse<T> {
  LevelBrowse(this.items, List<LevelRow> Function(T) rowsOf)
    : rows = [for (final item in items) rowsOf(item)];

  final List<T> items;

  /// Parallel to [items]; empty where nothing assigned the record.
  final List<List<LevelRow>> rows;

  bool get hasLevels => rows.any((r) => r.isNotEmpty);

  /// Level -> how many of these records browse under it. A track counts
  /// under each level its modules reach, which is why these counts are a
  /// browsing promise ("this chip opens this many rows") and not a
  /// partition of the section; every other section assigns one level per
  /// record, and there the counts do add up.
  late final Map<int, int> counts = () {
    final out = <int, int>{};
    for (final r in rows) {
      for (final level in r.map((x) => x.level).toSet()) {
        out[level] = (out[level] ?? 0) + 1;
      }
    }
    return out;
  }();

  List<int> get levels => counts.keys.toList()..sort();

  /// The learner's saved level, where this section has anything at it.
  ///
  /// The choice is saved per language, not per section, because "I am
  /// working at level 4 in German" is one fact about the learner. Grammar
  /// has no level 6, though, and opening it onto an empty page because
  /// words were left in the library would look like lost content. So a
  /// section that cannot honour the choice shows everything, and it does
  /// not overwrite the choice on its way past.
  int? effective(int? chosen) => chosen != null && counts.containsKey(chosen) ? chosen : null;

  /// The records at [level], or all of them where [level] is null.
  ///
  /// "All" really is all, library and identical duplicates included, and
  /// a record nothing assigned stays in "all" rather than vanishing: the
  /// builder's gate says that should not happen for the sixteen sections,
  /// and hiding content would be the wrong way to find out it did.
  List<T> at(int? level) => level == null
      ? items
      : [
          for (var i = 0; i < items.length; i++)
            if (rows[i].any((r) => r.level == level)) items[i],
        ];

  /// The rows that place [item], by identity: records are maps, and two
  /// maps with the same contents are still two rows on the screen.
  List<LevelRow> rowsOf(T item) => _byItem[item] ?? const [];

  late final Map<T, List<LevelRow>> _byItem = Map.identity()
    ..addEntries([for (var i = 0; i < items.length; i++) MapEntry(items[i], rows[i])]);

  /// [items] at [level] in the level's own order, cut into its units.
  ///
  /// Only a section that assigns one row per record has units worth
  /// showing; a track's modules sit in several units at once, so tracks
  /// keep their own order under one heading rather than a fabricated one.
  List<({int unit, int from, int to, List<T> items})> units(int level) {
    final placed = <(LevelRow, T)>[];
    final unplaced = <T>[];
    for (var i = 0; i < items.length; i++) {
      final here = [
        for (final r in rows[i])
          if (r.level == level) r,
      ];
      if (here.isEmpty) continue;
      if (rows[i].length == 1) {
        placed.add((here.first, items[i]));
      } else {
        unplaced.add(items[i]);
      }
    }
    // Derived records inherit a unit from whichever section they came
    // from, and a sentence's unit 3 and a verb's unit 3 are not the same
    // place. A section whose rows span sections keeps its own order.
    if (placed.map((x) => x.$1.section).toSet().length > 1) {
      unplaced.addAll([for (final (_, item) in placed) item]);
      placed.clear();
    }
    if (placed.isEmpty) {
      return unplaced.isEmpty
          ? const []
          : [(unit: 0, from: 1, to: unplaced.length, items: unplaced)];
    }
    placed.sort((a, b) => a.$1.order.compareTo(b.$1.order));
    final out = <({int unit, int from, int to, List<T> items})>[];
    for (final (row, item) in placed) {
      if (out.isEmpty || out.last.unit != row.unit) {
        out.add((unit: row.unit, from: row.order, to: row.order, items: [item]));
      } else {
        final last = out.removeLast();
        out.add((
          unit: last.unit,
          from: last.from,
          to: row.order,
          items: [...last.items, item],
        ));
      }
    }
    if (unplaced.isNotEmpty) {
      out.add((unit: 0, from: 1, to: unplaced.length, items: unplaced));
    }
    return out;
  }
}
