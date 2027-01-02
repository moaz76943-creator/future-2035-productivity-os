part of 'curated_word_media.dart';

extension _CuratedMediaValidation on CuratedWordMedia {
  Map<String, dynamic>? _parseIndex(
    Uint8List? bytes, {
    String? generation,
    String? bucket,
  }) {
    try {
      if (bytes == null) return null;
      final value = jsonDecode(utf8.decode(bytes));
      if (value is! Map<String, dynamic>) return null;
      if (value['format'] == 1) {
        if (value['items'] is! Map ||
            value['files'] is! Map ||
            value['archives'] is! Map) {
          return null;
        }
        if (generation != null) {
          final items = value['items'] as Map;
          if (value['generation'] != generation ||
              value['bucket'] != bucket ||
              value['locale_holds'] is! Map ||
              items.length > CuratedWordMedia._maxShardItems ||
              (value['files'] as Map).length > CuratedWordMedia._maxShardItems ||
              (value['archives'] as Map).length > CuratedWordMedia._maxShardItems ||
              !items.keys.every((key) =>
                  key is String && CuratedWordMedia._validKey(key) && CuratedWordMedia.bucketFor(key) == bucket)) {
            return null;
          }
        }
        return value;
      }
      if (value['format'] == 2 && generation == null && bytes.length <= CuratedWordMedia._maxRoot) {
        final version = value['generation'];
        final shards = value['shards'];
        if (value.length == 3 &&
            version is String && CuratedWordMedia._generation.hasMatch(version) &&
            shards is List && shards.length <= 256 &&
            shards.every((entry) => entry is String && CuratedWordMedia._bucket.hasMatch(entry)) &&
            shards.toSet().length == shards.length) {
          return value;
        }
      }
    } on Object {
      // A broken index cannot interrupt study, or supersede a verified cache.
    }
    return null;
  }

  bool _isHeld(Object? policy, String key, String? front, String? back) {
    if (policy == null) return false;
    if (policy is! Map) return true;
    final holds = <String>{};
    for (final entry in policy.entries) {
      final locale = entry.key;
      final keys = entry.value;
      if (locale is! String || keys is! List || keys.any((e) => e is! String)) {
        return true;
      }
      final tag = CuratedWordMedia._localeTag(locale);
      if (tag.isEmpty) return true;
      if (keys.contains(key)) holds.add(tag);
    }
    if (holds.isEmpty) return false;
    return [CuratedWordMedia._localeTag(front), CuratedWordMedia._localeTag(back)].any(
      (locale) =>
          locale.isEmpty || holds.contains(locale) || holds.contains(locale.split('-').first),
    );
  }

}
