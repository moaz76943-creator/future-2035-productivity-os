import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../domain/card_extras.dart';
import '../domain/learned_export.dart';

/// The learned cards of one deck, and how many cards the deck holds in
/// all, so an export can say "12 of 40" without a second query.
typedef LearnedDeck = ({List<LearnedCard> cards, int total});

/// Reads what the learner actually studied in a deck.
///
/// Learned means the schedule moved: the card left the `new` state, was
/// answered at least once, or carries a last-review moment. A card that
/// was only added, imported or downloaded is never exported as learned,
/// and a deleted card is never exported at all.
class LearnedCardsExport {
  LearnedCardsExport(this._db);
  final AppDatabase _db;

  Future<LearnedDeck> load(String deckId) async {
    final rows =
        await (_db.select(_db.flashcards)
              ..where((c) => c.deckId.equals(deckId) & c.deletedAt.isNull())
              ..orderBy([(c) => OrderingTerm.asc(c.createdAt)]))
            .get();
    final learned = [
      for (final r in rows)
        if (r.state != 'new' || r.repetitions > 0 || r.lastReviewAt != null) _card(r),
    ];
    return (cards: learned, total: rows.length);
  }

  LearnedCard _card(CardRow r) {
    final extras = CardExtras.decode(r.extra);
    return LearnedCard(
      id: r.id,
      front: r.front,
      back: r.back,
      example: extras[CardField.example],
      explanation: extras[CardField.explanation],
      notes: extras[CardField.notes],
      tags: r.tags.split(RegExp(r'[,;\s]+')).where((t) => t.isNotEmpty).toList(),
      state: r.state,
      repetitions: r.repetitions,
      lapses: r.lapses,
      intervalDays: r.intervalDays,
      ease: r.ease,
      dueAt: r.dueAt,
      suspended: r.suspended,
      stability: r.stability,
      difficulty: r.difficulty,
    );
  }
}
