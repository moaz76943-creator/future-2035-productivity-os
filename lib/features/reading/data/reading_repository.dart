import 'dart:convert';

import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../../../core/ids.dart';
import '../../../core/time/clock.dart';

/// A row of the library list. The text itself is not loaded here.
class ReadingSummary {
  const ReadingSummary({
    required this.id,
    required this.title,
    required this.language,
    required this.source,
    required this.position,
    required this.furthest,
    required this.charCount,
    required this.lastReadAt,
  });

  final String id;
  final String title;
  final String language;
  final String source;
  final int position;
  final int furthest;
  final int charCount;
  final DateTime? lastReadAt;

  /// 0..1 share of the text already read.
  double get progress => charCount <= 0 ? 0 : (furthest / charCount).clamp(0.0, 1.0);
}

/// Owns `reading_texts` (schema v12).
class ReadingRepository {
  ReadingRepository(this._db, this._clock);
  final AppDatabase _db;
  final Clock _clock;

  Stream<List<ReadingSummary>> watchAll() {
    return _db
        .customSelect(
          'SELECT id, title, language, source, position, furthest, char_count, last_read_at '
          'FROM reading_texts ORDER BY COALESCE(last_read_at, created_at) DESC',
          readsFrom: {_db.readingTexts},
        )
        .watch()
        .map(
          (rows) => [
            for (final r in rows)
              ReadingSummary(
                id: r.read<String>('id'),
                title: r.read<String>('title'),
                language: r.read<String>('language'),
                source: r.read<String>('source'),
                position: r.read<int>('position'),
                furthest: r.read<int>('furthest'),
                charCount: r.read<int>('char_count'),
                lastReadAt: r.readNullable<DateTime>('last_read_at'),
              ),
          ],
        );
  }

  Future<ReadingTextRow?> get(String id) =>
      (_db.select(_db.readingTexts)..where((t) => t.id.equals(id))).getSingleOrNull();

  Future<String> create({
    required String title,
    required String body,
    String language = '',
    String source = 'paste',
    List<(String, int)> chapters = const [],
  }) async {
    if (body.trim().isEmpty) throw ArgumentError('body');
    final id = newId();
    final now = _clock.nowUtc();
    final name = title.trim().isEmpty ? _titleFrom(body) : title.trim();
    await _db
        .into(_db.readingTexts)
        .insert(
          ReadingTextsCompanion.insert(
            id: id,
            title: Value(name),
            body: Value(body),
            charCount: Value(body.length),
            language: Value(language),
            source: Value(source),
            chapters: Value(jsonEncode([for (final c in chapters) [c.$1, c.$2]])),
            createdAt: now,
            updatedAt: now,
          ),
        );
    return id;
  }

  static String _titleFrom(String body) {
    final line = body.trimLeft().split('\n').first.trim();
    return line.length > 60 ? '${line.substring(0, 60).trimRight()}…' : line;
  }

  Future<void> _write(String id, ReadingTextsCompanion c) =>
      (_db.update(_db.readingTexts)..where((t) => t.id.equals(id))).write(c);

  /// Remembers where reading stopped (auto-resume) and the furthest point.
  Future<void> savePosition(String id, int position, int furthest) => _write(
    id,
    ReadingTextsCompanion(
      position: Value(position),
      furthest: Value(furthest),
      lastReadAt: Value(_clock.nowUtc()),
    ),
  );

  Future<void> setLanguage(String id, String tag) =>
      _write(id, ReadingTextsCompanion(language: Value(tag), updatedAt: Value(_clock.nowUtc())));

  Future<void> rename(String id, String title) {
    if (title.trim().isEmpty) return Future.value();
    return _write(
      id,
      ReadingTextsCompanion(title: Value(title.trim()), updatedAt: Value(_clock.nowUtc())),
    );
  }

  Future<void> setBookmarks(String id, List<int> offsets) =>
      _write(id, ReadingTextsCompanion(bookmarks: Value(jsonEncode(offsets))));

  /// A-B loop (character offsets) or null to clear it.
  Future<void> setLoop(String id, (int, int)? loop) =>
      _write(id, ReadingTextsCompanion(loop: Value(loop == null ? '' : '${loop.$1},${loop.$2}')));

  Future<void> delete(String id) =>
      (_db.delete(_db.readingTexts)..where((t) => t.id.equals(id))).go();

  static List<int> decodeBookmarks(String raw) {
    try {
      final l = jsonDecode(raw);
      return l is List ? [for (final v in l) if (v is int) v] : const [];
    } on Object {
      return const [];
    }
  }

  static List<(String, int)> decodeChapters(String raw) {
    try {
      final l = jsonDecode(raw);
      if (l is! List) return const [];
      return [
        for (final c in l)
          if (c is List && c.length == 2 && c[0] is String && c[1] is int) (c[0] as String, c[1] as int),
      ];
    } on Object {
      return const [];
    }
  }

  static (int, int)? decodeLoop(String raw) {
    final p = raw.split(',');
    if (p.length != 2) return null;
    final a = int.tryParse(p[0]);
    final b = int.tryParse(p[1]);
    return a == null || b == null || b <= a ? null : (a, b);
  }
}
