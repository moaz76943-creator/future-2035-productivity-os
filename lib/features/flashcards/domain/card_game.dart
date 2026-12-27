import 'dart:math' as math;

import 'package:intl/intl.dart' show Bidi;

import '../../../core/database/app_database.dart';
import 'sentence_rules.dart';
import 'study.dart';
import 'world_languages.dart';

/// The training games of a deck. To add one: a value here, a board in
/// presentation/card_game_screen/, a case in `_board` and in `gameTitle`/`gameIcon`
/// (the compiler lists every switch that needs it); the deck menu picks it up by itself.
/// They only practise: no rating is stored,
/// so they can never disturb the FSRS schedule of the normal review.
enum GameKind { match, drill, type, listen, blitz, sentence }

GameKind? gameKindFromName(String? s) => GameKind.values.asNameMap()[s];

/// Why a game cannot start, in the terms the learner can act on.
enum GameBlock { none, needCards, notTypable, noVoice, needSentences }

/// Pure rules shared by the games (no Flutter, no database writes).
/// Medal for a best score (percent). Calm, colour only: no pictures.
enum GameLevel {
  bronze(60),
  silver(80),
  gold(95);

  const GameLevel(this.minPercent);
  final int minPercent;

  /// The highest level reached, or null below bronze.
  static GameLevel? of(int percent) {
    GameLevel? best;
    for (final l in values) {
      if (percent >= l.minPercent) best = l;
    }
    return best;
  }
}

abstract final class GameRules {
  /// The timed challenge lasts this long.
  static const blitzTime = Duration(seconds: 60);

  /// Cards drawn for the daily round (hardest across all decks).
  static const dailySize = 10;

  /// Games need this many distinct cards (four answers to choose from, or
  /// four pairs to join).
  static const minCards = 4;

  /// Pairs shown together in one matching round.
  static const roundSize = 5;

  /// Longest meaning shown whole on a tile; longer ones show their first
  /// meaning only, so a tile never has to be cut.
  static const maxTileChars = 48;

  /// The text of one side as a tile: the first meaning when the side lists
  /// several and is long. Never shortened by cutting characters.
  static String tileText(String text) {
    final t = text.trim();
    if (t.length <= maxTileChars) return t;
    final alts = StudyRules.alternatives(t);
    return alts.isEmpty ? t : alts.first;
  }

  /// Whether [text] reads right to left. Decided per text, not per app
  /// language, so an Arabic word inside an English UI (and the reverse) is
  /// laid out correctly.
  static bool isRtl(String text) => Bidi.detectRtlDirectionality(text);

  /// Cards a game can use. Typing needs a side that can be typed on an
  /// ordinary keyboard; the others take every playable card.
  static List<CardRow> forGame(GameKind kind, Iterable<CardRow> cards) {
    final ok = playable(cards);
    return switch (kind) {
      GameKind.type => [
        for (final c in ok)
          if (typeReversed(c) != null) c,
      ],
      GameKind.sentence => [
        for (final c in ok)
          if (SentenceRules.of(c) != null) c,
      ],
      _ => ok,
    };
  }

  /// Characters that are impractical to type from a card (kanji and kana:
  /// many homophones, composing keyboards): such a side is never the answer.
  static bool typable(String text) =>
      !text.runes.any((r) => r >= 0x3040 && r <= 0x30FF || r >= 0x3400 && r <= 0x9FFF);

  /// Which way a card is asked when typing: false = front asked, back typed;
  /// true = back asked, front typed; null = neither side can be typed.
  static bool? typeReversed(CardRow c) {
    if (typable(tileText(c.back))) return false;
    if (typable(tileText(c.front))) return true;
    return null;
  }

  /// Cards that can be played: both sides filled, and the two sides differ.
  static List<CardRow> playable(Iterable<CardRow> cards) => [
    for (final c in cards)
      if (StudyRules.searchKey(c.front).isNotEmpty &&
          StudyRules.searchKey(c.back).isNotEmpty &&
          StudyRules.searchKey(c.front) != StudyRules.searchKey(c.back))
        c,
  ];

  /// One card per distinct front and per distinct meaning: two tiles that
  /// look the same would make a pair ambiguous.
  static List<CardRow> distinct(Iterable<CardRow> cards) {
    final fronts = <String>{};
    final backs = <String>{};
    return [
      for (final c in cards)
        if (fronts.add(StudyRules.searchKey(c.front)) &&
            backs.add(StudyRules.searchKey(tileText(c.back))))
          c,
    ];
  }

  /// How much a card needs practice, from its FSRS memory state: difficulty,
  /// lapses, and being due or new. Higher = practise first.
  static double weakness(CardRow c, DateTime nowUtc) {
    var w = c.difficulty + c.lapses * 2.0;
    final due = c.dueAt;
    if (c.state != 'new' && due != null && !due.isAfter(nowUtc)) w += 3;
    if (c.state == 'learning' || c.state == 'relearning') w += 2;
    return w;
  }

  /// Up to [limit] cards for a session: the weakest first, with a little
  /// randomness so the same cards do not come back in the same order.
  static List<CardRow> pick(
    Iterable<CardRow> cards, {
    required int limit,
    required DateTime nowUtc,
    required math.Random random,
  }) {
    final scored = [
      for (final c in distinct(playable(cards))) (c, weakness(c, nowUtc) + random.nextDouble() * 4),
    ]..sort((a, b) => b.$2.compareTo(a.$2));
    return [for (final s in scored.take(limit)) s.$1];
  }

  /// Splits [cards] into matching rounds of up to [roundSize]; a short last
  /// round is topped up from earlier cards so it never has fewer than 3 pairs.
  static List<List<CardRow>> rounds(List<CardRow> cards, math.Random random) {
    final out = <List<CardRow>>[];
    for (var i = 0; i < cards.length; i += roundSize) {
      out.add(cards.sublist(i, math.min(i + roundSize, cards.length)));
    }
    if (out.length > 1 && out.last.length < 3) {
      final last = out.removeLast();
      final donors = out.last.toList()..shuffle(random);
      out.add([...last, ...donors.take(3 - last.length)]);
    }
    return out;
  }

  /// The reason [eligible] cards are not enough for [kind], given how
  /// many distinct playable cards exist at all.
  ///
  /// The sentence game used to claim its own reason unconditionally, so
  /// a deck of two cards was told to add sentences when the truth was
  /// simpler and the same as every other game's: there are not four
  /// cards yet. A specific reason is only honest once the general one
  /// has been met, which the typing and listening games already knew.
  static GameBlock blockFor(GameKind kind, {required int eligible, required int playable}) {
    if (eligible >= minCards) return GameBlock.none;
    if (playable < minCards) return GameBlock.needCards;
    return switch (kind) {
      GameKind.type => GameBlock.notTypable,
      GameKind.listen => GameBlock.noVoice,
      GameKind.sentence => GameBlock.needSentences,
      _ => GameBlock.needCards,
    };
  }

  /// Whether the phone can speak [tag]: its engine lists the language.
  ///
  /// Another region's accent is accepted here, unlike in the language
  /// content, because these are the learner's own cards and a Brazilian
  /// deck read by the only Portuguese voice on the phone is help, not a
  /// claim about a variety. A script is different in kind: a Gurmukhi
  /// voice cannot read Shahmukhi at all, so a tag that names a script
  /// needs a voice that names the same one, and the listening game then
  /// explains itself instead of playing silence as a question.
  static bool canSpeak(String tag, Iterable<String> engineLanguages) {
    if (tag.isEmpty) return false;
    final code = languageCode(tag);
    String? scriptOf(String t) => t
        .replaceAll('_', '-')
        .split('-')
        .skip(1)
        .where((p) => p.length == 4)
        .map((p) => p.toLowerCase())
        .firstOrNull;
    final script = scriptOf(tag);
    return engineLanguages.any(
      (l) => languageCode(l) == code && (script == null || scriptOf(l) == script),
    );
  }
}
