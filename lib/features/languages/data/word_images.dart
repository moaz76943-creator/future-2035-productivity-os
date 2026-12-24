import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

/// Word pictures, keyed by the word's own id (`app_key` in the image
/// box), served from the `content-packs` branch next to the packs.
///
/// The box is not pushed yet, so today the manifest 404s and every word
/// honestly has no picture. The moment `media/media_manifest.json` and
/// the WebP files land on `content-packs`, the same build starts
/// showing them — no app update, and no invented placeholder meanwhile.
///
/// Manifest contract (see docs/WORD_IMAGES.md):
/// ```json
/// {
///   "base_url": "https://raw.githubusercontent.com/.../content-packs/media",
///   "items": {
///     "W00001": {"card": "256/W00001.webp", "zoom": "512/W00001.webp"}
///   }
/// }
/// ```
/// A plain string value is also accepted and serves both sizes.
class WordImages {
  const WordImages({required this.baseUrl, required this.items});

  static const empty = WordImages(baseUrl: '', items: {});

  static const defaultBaseUrl =
      'https://raw.githubusercontent.com/moaz76943-creator/'
      'future-2035-productivity-os/content-packs/media';

  final String baseUrl;

  /// app_key -> (card 256, zoom 512) relative WebP paths.
  final Map<String, ({String card, String zoom})> items;

  bool get isEmpty => items.isEmpty;

  String? cardUrl(String appKey) => _url(items[appKey]?.card);
  String? zoomUrl(String appKey) => _url(items[appKey]?.zoom);

  String? _url(String? file) {
    if (baseUrl.isEmpty || file == null || !_safeWebp(file)) return null;
    return '$baseUrl/$file';
  }

  /// Only a relative WebP path inside the media folder may ever load:
  /// no absolute URLs, no traversal, no other format sneaking in.
  static bool _safeWebp(String file) {
    final f = file.trim();
    return f.isNotEmpty &&
        f.toLowerCase().endsWith('.webp') &&
        !f.contains('://') &&
        !f.startsWith('/') &&
        !f.split('/').contains('..');
  }

  static WordImages parse(String body) {
    final Object? j;
    try {
      j = jsonDecode(body);
    } on FormatException {
      return empty;
    }
    if (j is! Map) return empty;
    var base = '${j['base_url'] ?? ''}'.trim().replaceAll(RegExp(r'/+$'), '');
    if (base.isEmpty) base = defaultBaseUrl;
    final raw = j['items'];
    final items = <String, ({String card, String zoom})>{};
    if (raw is Map) {
      for (final e in raw.entries) {
        final key = '${e.key}'.trim();
        if (key.isEmpty) continue;
        final v = e.value;
        if (v is String && _safeWebp(v)) {
          items[key] = (card: v.trim(), zoom: v.trim());
        } else if (v is Map) {
          final card = '${v['card'] ?? ''}'.trim();
          final zoom = '${v['zoom'] ?? ''}'.trim();
          // A half entry is no entry: a card that cannot zoom, or a
          // zoom with no card, would lie about what the box holds.
          if (_safeWebp(card) && _safeWebp(zoom)) {
            items[key] = (card: card, zoom: zoom);
          }
        }
      }
    }
    return WordImages(baseUrl: base, items: items);
  }
}

class GithubWordImages {
  GithubWordImages({http.Client? client}) : _client = client ?? http.Client();

  static const manifestUrl = '${WordImages.defaultBaseUrl}/media_manifest.json';

  final http.Client _client;
  WordImages? _cache;

  /// Never throws: a missing box, a dead network or a broken manifest
  /// all mean the same honest thing — no pictures yet.
  Future<WordImages> load() async {
    if (_cache case final m?) return m;
    try {
      final r = await _client
          .get(Uri.parse(manifestUrl))
          .timeout(const Duration(seconds: 12));
      if (r.statusCode != 200) return _cache = WordImages.empty;
      return _cache = WordImages.parse(utf8.decode(r.bodyBytes));
    } catch (_) {
      return WordImages.empty;
    }
  }
}

final wordImagesLoaderProvider = Provider<GithubWordImages>(
  (_) => GithubWordImages(),
);

final wordImagesProvider = FutureProvider<WordImages>(
  (ref) => ref.watch(wordImagesLoaderProvider).load(),
);
