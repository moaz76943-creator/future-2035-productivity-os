# Maintain fast and cheap (read this instead of exploring the code)

The session has no Flutter or Dart (see `AGENTS.md`). Use `bash tool/dev.sh start` (sync + status) and
`bash tool/dev.sh ci` (the failing CI lines only). Analyzer, tests and builds run on GitHub Actions.

## Where to change what (flashcards)
| Change | Edit |
|---|---|
| A game's rules, which cards it takes, typing limits | `flashcards/domain/card_game.dart` (pure, unit-tested) |
| A game's screen | `flashcards/presentation/card_game_screen/<game>_board.dart` |
| What games remember (best score, missed cards, streak day) | `data/flashcards_repository/games.dart` (key-value store, no schema change) |
| Review (FSRS) screen | `presentation/review_screen/` (state / actions / views / flip_card) |
| Scheduling maths | `domain/srs_scheduler.dart` |
| Sentence game rules (hide the word, exceptions) | `flashcards/domain/sentence_rules.dart` |
| Deck statistics: games section | `presentation/deck_games_stats.dart` (reads `gameBest` / `gameRounds`) |
| Daily round reminder | `notifications/domain/notification_plan.dart` (plan) + `application/reminder_sync.dart` (readiness) |
| Share texts (invite, challenge, deck) | `shared/share_text.dart` + the call sites |
| Levels (CEFR/JLPT/HSK/TOPIK) of cards | `domain/card_levels.dart`; tag set in `widgets/word_packs_sheet.dart` |
| Share picture / received deck file | `presentation/game_share_card.dart`; `IncomingFile.kt` + `application/incoming_deck.dart` |
| Deck side panel entries | `presentation/deck_screen/deck_menu.dart` |

## Game variants (no new board needed)
Listening and Timed challenge are the drill board with `listenOnly` / `timeLimit`; the daily round is the drill with
`deckId: null`. Medals: `GameLevel` in `card_game.dart`. Phone-only checks: `docs/DEVICE_CHECK.md`.

## Add a game (4 steps; the compiler lists the rest)
1. Add a value to `GameKind` (`card_game.dart`).
2. Write `card_game_screen/<name>_board.dart` (a StatefulWidget that calls `onFinished(_GameResult)`;
   cancel Timers and stop speech in `dispose`).
3. Add its case to `_board` (`card_game_screen.dart`), `gameTitle` and `gameIcon` (`game_meta.dart`).
4. Add its title text (see below). The deck menu lists `GameKind.values` by itself.
Games never write FSRS or the review log. They call `recordGame` once, when a round ends.

## Add texts (cheapest way)
1. Write a spec: `{"key": {"meta": {"description": "..."}, "en": "..."}}`.
2. `python3 tool/l10n_reuse.py spec.json` fills every language from identical existing texts and lists the rest.
3. Fill only the listed languages in the spec, then `python3 tool/l10n_add_keys.py spec.json`.
Reuse an existing key when the English is the same (`grep -n '"..."' lib/l10n/app_en.arb`).

## Habits that save tokens
- Check `docs/ui_map.txt` and this file first; open only the files named there.
- Never read `*.g.dart` or `lib/l10n/gen/*`. Keep files under 400 lines; split before they reach 380.
- One batch per push; wait for the owner's green-CI confirmation before the next.
