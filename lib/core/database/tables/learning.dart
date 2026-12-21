// ignore_for_file: recursive_getters

part of '../tables.dart';

/// Progress in downloaded language content that is not a card (schema v13).
///
/// The content itself never enters the database. It stays in read-only
/// files the app downloads per language and section, because a card cannot
/// hold the roles of a dialogue or the questions under a text, and 20,000
/// imported rows would wreck every screen designed for decks a person
/// made. What belongs here is only what the learner did: a text read and
/// how its questions went, a grammar card opened, a dialogue finished.
///
/// Rows are keyed by the content's own identity, so a content update can
/// replace every file on the phone without touching a single row of the
/// user's (docs/DATA_SAFETY.md rule 4). An item that disappears from a
/// later content version leaves a harmless row behind; nothing joins on
/// it, and the progress a person earned is not ours to delete.
@DataClassName('LearningProgressRow')
class LearningProgress extends Table {
  /// Content code, not app tag (`en_GB`, `tg-TJ`, `pa-Arab-PK`): progress
  /// follows the files, and the files are named this way.
  TextColumn get language => text()();

  /// Content section id: words | sentences | verbs | conversations |
  /// collocations | grammar | graded_texts | numbers_time | word_families |
  /// synonyms_antonyms | common_errors | idioms | prepositions.
  /// (Not a taxonomy section. The two ideas share a word in English and
  /// nothing else, so the code says `content section` in full.)
  TextColumn get section => text()();

  /// The item's id in its section file (sentence_id, text_id, verb_id ...).
  TextColumn get itemId => text()();

  /// opened | done. Kept as text, like every other state in this database,
  /// so a later state needs no migration.
  TextColumn get state => text().withDefault(const Constant('opened'))();

  /// Questions answered right, and how many there were. 0/0 when the item
  /// asks nothing, which is most of them.
  IntColumn get correct => integer().withDefault(const Constant(0))();
  IntColumn get total => integer().withDefault(const Constant(0))();

  /// Small JSON for what one section needs and no other does: where reading
  /// stopped, which dialogue role was practised. Never content itself.
  TextColumn get data => text().withDefault(const Constant('{}'))();

  /// Content version the learner was looking at, so a later screen can say
  /// the material changed since instead of pretending it did not.
  IntColumn get contentVersion => integer().withDefault(const Constant(0))();

  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {language, section, itemId};
}

/// When downloaded content is due again (schema v13, B5's spec §4).
///
/// Its own table, never a flashcard, for the three reasons the spec gives:
/// the learner's decks must not fill up with content they never chose, a
/// cascading delete must not be able to take progress with it, and editing a
/// card must not break its link to the record it came from. It is also not
/// `learning_progress`, which knows what was finished and how well; this
/// knows when it should come back, and the two change for different reasons.
///
/// The FSRS columns are the flashcards' columns, deliberately identical, so
/// one scheduler serves both and nobody maintains two sets of maths. An item
/// that disappears from a later content version keeps its row and simply
/// stops appearing in the queue, because the queue is built from what is on
/// the phone. If the id returns, so does the progress.
@DataClassName('ContentReviewStateRow')
class ContentReviewStates extends Table {
  /// Content code, as in [LearningProgress].
  TextColumn get language => text()();

  /// Content section id. Exercises and dictation schedule their source
  /// record rather than themselves, so this is a section a learner can open.
  TextColumn get section => text()();

  TextColumn get itemId => text()();

  /// The part learned apart from the rest, '' for the record as a whole: a
  /// verb's `column|person` cell today, a preposition's sense when a screen
  /// asks about one. From the content's own keys, never from its order.
  TextColumn get facet => text().withDefault(const Constant(''))();

  /// new | learning | review | relearning, exactly as flashcards spell it.
  TextColumn get state => text().withDefault(const Constant('new'))();
  RealColumn get stability => real().withDefault(const Constant(0))();
  RealColumn get difficulty => real().withDefault(const Constant(0))();
  IntColumn get intervalDays => integer().withDefault(const Constant(0))();
  IntColumn get repetitions => integer().withDefault(const Constant(0))();
  IntColumn get lapses => integer().withDefault(const Constant(0))();
  IntColumn get learningStep => integer().withDefault(const Constant(0))();
  DateTimeColumn get dueAt => dateTime().nullable()();
  DateTimeColumn get lastReviewAt => dateTime().nullable()();

  /// A leech the learner put aside. Nothing sets this automatically: eight
  /// lapses earns an offer, not a silent deletion from the queue.
  BoolColumn get suspended => boolean().withDefault(const Constant(false))();

  /// Lapses the learner has already answered for (schema v14), beside the
  /// FSRS columns rather than among them.
  ///
  /// A leech was derived from [lapses] alone, so "put it back on the path"
  /// had nothing to write except a smaller lapse count, and erasing somebody's
  /// history to make a button work is not a trade worth making. Successful
  /// treatment and an explicit return copy [lapses] here; the item is set
  /// aside again only after three new ones. Old rows get 0, which is what the
  /// derived rule already meant, so no learner's queue changes because this
  /// column arrived.
  IntColumn get leechAcknowledgedLapses => integer().withDefault(const Constant(0))();

  @override
  Set<Column> get primaryKey => {language, section, itemId, facet};
}

/// Every graded answer, kept so the scheduler can one day be fitted to real
/// sessions instead of to somebody's opinion (B5 §2, B1 §7).
///
/// It also does three jobs today that the state table cannot: accuracy over
/// the last week, how long the learner has been away, and how much new
/// material today has already introduced. All three shape the daily path,
/// and all three would be guesses without a log.
@DataClassName('ContentReviewLogRow')
class ContentReviewLogs extends Table {
  TextColumn get id => text()();
  TextColumn get language => text()();
  TextColumn get section => text()();
  TextColumn get itemId => text()();
  TextColumn get facet => text().withDefault(const Constant(''))();
  DateTimeColumn get reviewedAt => dateTime()();

  /// 1 = again, 2 = hard, 3 = good, 4 = easy. Easy is never inferred from
  /// an auto-graded answer, so 4 only appears if a screen ever asks.
  IntColumn get rating => integer().check(rating.isBetweenValues(1, 4))();
  TextColumn get stateBefore => text()();
  IntColumn get intervalBefore => integer()();
  IntColumn get intervalAfter => integer()();
  RealColumn get stabilityBefore => real().withDefault(const Constant(0))();
  RealColumn get stabilityAfter => real().withDefault(const Constant(0))();
  RealColumn get difficultyBefore => real().withDefault(const Constant(0))();
  RealColumn get difficultyAfter => real().withDefault(const Constant(0))();

  /// How long the item took, when a screen measures it. Null today, and the
  /// column exists because the daily path's per-section costs are planning
  /// estimates until medians from this column replace them.
  IntColumn get elapsedMs => integer().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// One item in one treatment session, and what became of it (schema v14).
///
/// The eight lapses that make an item a leech, and the three new ones that
/// bring it back after treatment, were both tuned on a model whose learner
/// fails a fixed share of every review. Nobody should keep numbers like that
/// once real sessions exist, and nobody can replace them without a record of
/// what was treated, how long it took and whether it worked. That is all this
/// table is for; it schedules nothing and no screen reads it to decide
/// anything about today.
///
/// A row is written when the item is opened and finished when it is answered,
/// so a session the learner walked away from is visible as exactly that
/// rather than as a session that never happened. `finished_at` null means
/// started and not finished, which is a fact worth having about a surface
/// that asks people to face the words they keep losing.
@DataClassName('ContentTreatmentLogRow')
class ContentTreatmentLogs extends Table {
  TextColumn get id => text()();

  /// The sitting this item belonged to, so five items treated together are
  /// not read later as five separate decisions to come here.
  TextColumn get sessionId => text()();
  TextColumn get language => text()();
  TextColumn get section => text()();
  TextColumn get itemId => text()();
  TextColumn get facet => text().withDefault(const Constant(''))();

  /// started | succeeded | failed | no_check | skipped | returned | known |
  /// suspended. Text, like every other state in this database.
  TextColumn get result => text().withDefault(const Constant('started'))();

  /// Lapses when the item was opened, and what was acknowledged afterwards.
  /// Both, because the question the log has to answer one day is whether
  /// eight was the right line, and a log that kept only the outcome could
  /// not say what the items above and below it looked like.
  IntColumn get lapsesBefore => integer().withDefault(const Constant(0))();
  IntColumn get acknowledgedAfter => integer().withDefault(const Constant(0))();
  DateTimeColumn get startedAt => dateTime()();
  DateTimeColumn get finishedAt => dateTime().nullable()();

  /// How long the item took, when the screen measured it. The daily path's
  /// per-section costs are planning estimates until medians like this one
  /// replace them, and a graded text's ninety seconds is the least measured
  /// number in that table.
  IntColumn get elapsedMs => integer().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}
