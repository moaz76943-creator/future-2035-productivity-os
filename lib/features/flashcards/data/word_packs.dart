import 'dart:convert';
import 'package:http/http.dart' as http;

/// Downloadable word lists by topic, one file per language, built by the helper
/// agents on the repository's `content-packs` branch. Only the chosen language
/// is fetched, on request; nothing about the user is sent and nothing is stored
/// except the cards the user adds.
class WordPack {
  const WordPack({
    required this.names,
    required this.items,
    this.emoji = const {},
  });

  /// 'home' and 'home.kitchen' -> title.
  final Map<String, String> names;

  /// 'home.kitchen.fridge' -> word.
  final Map<String, String> items;
  final Map<String, String> emoji;

  static WordPack parse(String body) {
    final j = jsonDecode(body);
    if (j is! Map) return const WordPack(names: {}, items: {});

    Map<String, String> mapOfStrings(Object? v) => {
          if (v is Map)
            for (final e in v.entries)
              if (e.value is String && '${e.value}'.trim().isNotEmpty)
                '${e.key}': '${e.value}'.trim(),
        };

    final rawItems = j['items'];
    if (rawItems is Map) {
      return WordPack(
        names: mapOfStrings(j['names']),
        items: mapOfStrings(rawItems),
        emoji: mapOfStrings(j['emoji']),
      );
    }

    final parsedNames = mapOfStrings(j['names']);
    final parsedItems = <String, String>{};
    if (rawItems is List) {
      for (var i = 0; i < rawItems.length; i++) {
        final entry = rawItems[i];
        if (entry is! Map) continue;
        final target = '${entry['target'] ?? ''}'.trim();
        if (target.isEmpty) continue;
        final main = '${entry['main'] ?? 'general'}'.trim();
        final sub = '${entry['sub'] ?? 'core'}'.trim();
        final id = '${entry['id'] ?? 'item_$i'}'.trim();
        final branchKey = '$main.$sub';
        final itemKey = '$branchKey.$id';
        parsedItems[itemKey] = target;

        parsedNames.putIfAbsent(main, () => main);
        final ar = '${entry['ar'] ?? ''}'.trim();
        if (ar.isNotEmpty && !parsedNames.containsKey(branchKey)) {
          parsedNames[branchKey] = '$sub · $ar';
        } else {
          parsedNames.putIfAbsent(branchKey, () => sub);
        }
      }
    }

    return WordPack(
      names: parsedNames,
      items: parsedItems,
      emoji: mapOfStrings(j['emoji']),
    );
  }

  /// Topic ids in file order ('home'), each with its branch ids ('home.kitchen').
  Map<String, List<String>> tree() {
    final t = <String, List<String>>{};
    for (final k in names.keys.where((k) => k.contains('.'))) {
      t.putIfAbsent(k.split('.').first, () => []).add(k);
    }
    return t;
  }

  /// Words of one branch: concept key -> word.
  Map<String, String> branch(String key) => {
        for (final e in items.entries)
          if (e.key.startsWith('$key.')) e.key: e.value,
      };
}

/// Pack file code for an app language tag (pt-BR -> pt, zh-TW -> zh_Hant).
String packCode(String tag) =>
    tag == 'zh-TW' ? 'zh_Hant' : tag.split('-').first;

abstract interface class WordPackSource {
  Future<WordPack> load(String code);
}

class GithubWordPacks implements WordPackSource {
  GithubWordPacks({http.Client? client}) : _client = client ?? http.Client();

  static const _base =
      'https://raw.githubusercontent.com/moaz76943-creator/future-2035-productivity-os/content-packs/packs';
  final http.Client _client;
  final _cache = <String, WordPack>{};

  @override
  Future<WordPack> load(String code) async {
    if (_cache[code] case final p?) return p;
    final r = await _client
        .get(Uri.parse('$_base/$code.json'))
        .timeout(const Duration(seconds: 20));
    if (r.statusCode == 404) return const WordPack(names: {}, items: {});
    if (r.statusCode != 200) throw http.ClientException('HTTP ${r.statusCode}');
    return _cache[code] = WordPack.parse(utf8.decode(r.bodyBytes));
  }
}
