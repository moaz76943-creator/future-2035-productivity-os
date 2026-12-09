part of '../tables.dart';

/// Texts of the Reading Studio (schema v12): pasted or imported text with the
/// place where reading stopped. Kept in the database so backups include them.
@DataClassName('ReadingTextRow')
class ReadingTexts extends Table with Timestamps {
  TextColumn get id => text()();
  TextColumn get title => text().withDefault(const Constant(''))();
  TextColumn get body => text().withDefault(const Constant(''))();

  /// Number of characters in [body] (so the library never loads big texts).
  IntColumn get charCount => integer().withDefault(const Constant(0))();

  /// BCP-47 tag of the text (detected or chosen), '' = not decided yet.
  TextColumn get language => text().withDefault(const Constant(''))();

  /// Where it came from: paste, txt, md, pdf, docx, epub, srt.
  TextColumn get source => text().withDefault(const Constant('paste'))();

  /// Character offset where reading stopped (auto-resume).
  IntColumn get position => integer().withDefault(const Constant(0))();

  /// Furthest character offset reached; with the length it gives the percent done.
  IntColumn get furthest => integer().withDefault(const Constant(0))();

  /// JSON list of bookmarked character offsets.
  TextColumn get bookmarks => text().withDefault(const Constant('[]'))();

  /// JSON list of `[title, offset]` (book chapters); `[]` when none.
  TextColumn get chapters => text().withDefault(const Constant('[]'))();

  /// A-B loop of the last session, `start,end` offsets or ''.
  TextColumn get loop => text().withDefault(const Constant(''))();
  DateTimeColumn get lastReadAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}
