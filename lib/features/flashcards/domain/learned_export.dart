import '../../../core/transfer/transfer_model.dart';

/// One card the learner has actually studied, with the schedule that
/// proves it. A card that was only added to a deck is not here: exports
/// built from this list are "what I learned", never the whole deck.
class LearnedCard {
  const LearnedCard({
    required this.id,
    required this.front,
    required this.back,
    this.example,
    this.explanation,
    this.notes,
    this.tags = const [],
    this.state = 'review',
    this.repetitions = 0,
    this.lapses = 0,
    this.intervalDays = 0,
    this.ease = 2500,
    this.dueAt,
    this.suspended = false,
    this.stability = 0,
    this.difficulty = 0,
  });

  /// Stable card id from the database; an Anki re-export keeps the same
  /// note identity, so importing twice updates instead of duplicating.
  final String id;
  final String front;
  final String back;
  final String? example;
  final String? explanation;
  final String? notes;
  final List<String> tags;

  /// new | learning | review | relearning, as the database spells it.
  final String state;
  final int repetitions;
  final int lapses;
  final int intervalDays;

  /// Ease factor ×1000 (2500 = 2.5), the same unit Anki calls `factor`.
  final int ease;
  final DateTime? dueAt;
  final bool suspended;

  /// FSRS memory state, 0 when the card has none yet.
  final double stability;
  final double difficulty;
}

/// Localized words a workbook page needs. Passed in, so this file holds
/// no interface text of its own and every language reads its own.
class WorkbookLabels {
  const WorkbookLabels({
    required this.summary,
    required this.practice,
    required this.answers,
    required this.example,
    required this.explanation,
    required this.notes,
  });

  /// Already formatted, e.g. "12 of 40 cards learned".
  final String summary;
  final String practice;
  final String answers;
  final String example;
  final String explanation;
  final String notes;
}

/// A printable workbook of [cards]: first a practice pass (the front and
/// a blank line to write on, the answer nowhere on the page), then the
/// answer key with the example and notes. Rendered to PDF by the same
/// Android text layout every other export uses, so Arabic shaping and
/// right-to-left order come from the phone, not from a font guess.
TransferDoc learnedWorkbookDoc({
  required String deckName,
  required List<LearnedCard> cards,
  required WorkbookLabels labels,
  bool rtl = false,
}) {
  final blocks = <DocBlock>[
    DocBlock(DocBlockKind.title, deckName),
    DocBlock(DocBlockKind.paragraph, labels.summary),
    DocBlock(DocBlockKind.heading, labels.practice),
  ];
  for (var i = 0; i < cards.length; i++) {
    blocks
      ..add(DocBlock(DocBlockKind.paragraph, '${i + 1}. ${cards[i].front}'))
      ..add(const DocBlock(DocBlockKind.paragraph, '______________________________'));
  }
  blocks.add(DocBlock(DocBlockKind.heading, labels.answers));
  for (var i = 0; i < cards.length; i++) {
    final c = cards[i];
    blocks.add(DocBlock(DocBlockKind.paragraph, '${i + 1}. ${c.front} — ${c.back}'));
    void extra(String label, String? value) {
      if (value != null && value.trim().isNotEmpty) {
        blocks.add(DocBlock(DocBlockKind.bullet, '$label: $value'));
      }
    }

    extra(labels.example, c.example);
    extra(labels.explanation, c.explanation);
    extra(labels.notes, c.notes);
  }
  return TransferDoc(blocks: blocks, rtl: rtl);
}
