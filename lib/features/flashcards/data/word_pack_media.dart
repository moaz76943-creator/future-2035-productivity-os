import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

/// Shared concept media manifest loaded lazily from `content-packs/media`.
/// One WebP asset per concept key serves all languages with zero APK bloat.
class WordPackMedia {
  const WordPackMedia({required this.baseUrl, required this.items});
  static const empty = WordPackMedia(baseUrl: '', items: {});

  final String baseUrl;
  final Map<String, String> items;

  String? urlFor(String conceptKey) {
    final file = items[conceptKey];
    if (baseUrl.isEmpty || file == null || file.isEmpty) return null;
    if (file.toLowerCase().endsWith('.svg')) return null;
    return '$baseUrl/$file';
  }

  static WordPackMedia parse(String body) {
    final j = jsonDecode(body);
    if (j is! Map) return empty;
    final base = '${j['base_url'] ?? ''}'.trim().replaceAll(RegExp(r'/+$'), '');
    final raw = j['items'];
    final map = <String, String>{
      if (raw is Map)
        for (final e in raw.entries)
          if (e.value is String && '${e.value}'.trim().isNotEmpty)
            '${e.key}': '${e.value}'.trim(),
    };
    return WordPackMedia(baseUrl: base, items: map);
  }
}

class GithubWordPackMedia {
  GithubWordPackMedia({http.Client? client}) : _client = client ?? http.Client();
  static const _manifestUrl =
      'https://raw.githubusercontent.com/moaz76943-creator/future-2035-productivity-os/content-packs/media/media_manifest.json';
  final http.Client _client;
  WordPackMedia? _cache;

  Future<WordPackMedia> load() async {
    if (_cache case final m?) return m;
    try {
      final r = await _client.get(Uri.parse(_manifestUrl)).timeout(const Duration(seconds: 12));
      if (r.statusCode != 200) return _cache = WordPackMedia.empty;
      return _cache = WordPackMedia.parse(utf8.decode(r.bodyBytes));
    } catch (_) {
      return WordPackMedia.empty;
    }
  }
}

final wordPackMediaProvider = Provider<GithubWordPackMedia>((_) => GithubWordPackMedia());
