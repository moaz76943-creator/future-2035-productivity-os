import 'dart:convert';

import '../../../core/database/app_database.dart';

/// Where a study session stopped, so leaving in a hurry loses nothing:
/// the position (practice rounds only; the scheduled queue shrinks as cards
/// are rated, so it resumes by itself) and the comfort options.
class ReviewResume {
  const ReviewResume({
    this.scope = '',
    this.index = 0,
    this.day = '',
    this.calm = false,
    this.travel = false,
  });

  /// Study scope name the position belongs to.
  final String scope;
  final int index;

  /// Calendar day (yyyy-mm-dd) of the position; an old one is not resumed.
  final String day;
  final bool calm;
  final bool travel;

  /// Position to resume in a queue of [length] cards, or 0 to start over.
  int resumeAt({required String scope, required String today, required int length}) =>
      this.scope == scope && day == today && index > 0 && index < length ? index : 0;

  String encode() => jsonEncode({
    'scope': scope,
    'index': index,
    'day': day,
    'calm': calm,
    'travel': travel,
  });

  static ReviewResume decode(String? raw) {
    if (raw == null) return const ReviewResume();
    try {
      final j = jsonDecode(raw);
      if (j is! Map) return const ReviewResume();
      return ReviewResume(
        scope: j['scope'] is String ? j['scope'] as String : '',
        index: j['index'] is int ? j['index'] as int : 0,
        day: j['day'] is String ? j['day'] as String : '',
        calm: j['calm'] == true,
        travel: j['travel'] == true,
      );
    } on FormatException {
      return const ReviewResume();
    }
  }
}

/// Reads and writes one [ReviewResume] per deck in the app's key-value table.
class ReviewResumeStore {
  const ReviewResumeStore(this._db);
  final AppDatabase _db;

  static String _key(String deckId) => 'flash.resume.$deckId';

  Future<ReviewResume> load(String deckId) async =>
      ReviewResume.decode(await _db.readValue(_key(deckId)));

  Future<void> save(String deckId, ReviewResume r) => _db.writeValue(_key(deckId), r.encode());
}
