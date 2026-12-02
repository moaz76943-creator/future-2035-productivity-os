# Flashcards — what is implemented

Status against the owner's flashcards specification (2026-11-19). "Device check" means it is
implemented and covered by automated tests, but sound or files on a real phone still need a look.

| Area | Status |
|---|---|
| Create, edit, delete (with undo), copy, move between decks | Done |
| Several meanings / translations | Done — one per line or `;` in the answer, and custom fields such as "Second translation" with their own language |
| Original text separated from translation | Done — front/back plus optional and custom fields |
| Examples, notes, pronunciation, explanation, tags | Done |
| Images and audio | Done — one image and one recording per side, attached from a file or recorded in the app (microphone, up to 5 minutes), stored encrypted in the database and included in backups (device check) |
| Multi-face cards | Done as step-by-step reveal: back, then each field one tap at a time; custom fields can sit on the front |
| Several languages in one card | Done — speech language per side, per built-in field and per custom field |
| Bulk editing | Done — multi-select: favourite, suspend, tag, move, delete (undo) |
| Duplicate detection | Done — on save (ask) and on import (skip), case/accent/Arabic-diacritic insensitive |
| Custom fields, rename/hide/reorder, templates | Done — per deck; content never changes when the layout or template changes |
| FSRS-4.5 with Again/Hard/Good/Easy | Done — stability, difficulty, recall probability, interval; review log kept |
| TTS: device voices, voice per language, rate 0.5–2, repeat 1–9, auto/manual, field-by-field, fallback, voice test | Done (device check); fallback stays within the same language and never substitutes another language |
| Decks, topics/levels, tags, favourites, hard cards, custom sessions | Done |
| Search across decks (text, translation, examples, notes, tags, language, deck, status, favourites) | Done |
| Import CSV/TSV/JSON with preview, column mapping, duplicates, incomplete rows, Unicode | Done |
| Export CSV (formula-safe, UTF-8 with BOM) and JSON | Done |
| Statistics per deck and per language/level | Done — counts, due, hard, reviews per day, correct rate, forgetting rate, FSRS recall estimate, history |
| Smart review: due first, daily new limit, relearning same session, new/hard/favourites/mistakes only, session size and order | Done |
| Table view (two columns, speak button per row, swap columns, sort A–Z / newest / due / hardest) and card view | Done |
| Hands-free listen mode: reads the list front then back with pauses; pause, next, stop | Done (device check) |
| Paste cards from the clipboard (same preview and column mapping as import) | Done |
| Any world language for a side; the phone's installed voices first; shortcut to download voices | Done (device check) |
| Pause between repeats, read the example with the answer | Done |
| Today's activity (study time and cards answered), language pair and quick study on each deck, decks grouped by language | Done |

| Games (deck side panel → Games): Match pairs, Quick drill, Type the answer, Listening, Timed challenge (60 s); Daily round (Flashcards screen, 10 hardest cards of all decks); medals Bronze/Silver/Gold at 60/80/95 % | Done — practice only: they never store a rating, so the FSRS schedule is untouched; they start with the hardest / due cards (`domain/card_game.dart`). Text direction is decided per tile, text is never cut, a spoken word needs an installed voice for its language (otherwise text only, one notice), fewer than 4 distinct cards shows a message; typing is not offered for kanji/kana answers (asked the other way round, or a message). A finished round counts as a study day for the streak, feeds "practice mistakes" with the missed cards and keeps the best score per deck and game (key-value store, no schema change) |
| Multiple choice in a deck too small for options | Done — falls back to the normal flip |

Known limits: one image and one recording per side;
custom fields per deck up to 12.

## Getting cards in
- Paste text, or pick a file: CSV/TSV, Excel `.xlsx` (first sheet), Anki `.apkg` (note fields as
  plain text; pictures and sounds are not imported), or a deck exported from this app. Every
  source goes through the same preview with column mapping (`data/card_file_import.dart`).
- "Spreadsheet template" in the import dialog saves a CSV with the column names and one example
  row, to fill on a computer.
- Starter decks (`domain/starter_decks.dart`): everyday English words with Arabic meanings, world
  capitals and chemical elements, written for the app.

### Word packs: fast open

`GithubWordPacks.loadProgressive` shows the first level (A1/N5/HSK1...) as soon as the file is parsed (off the
main thread), then swaps in the full pack; "add" stays off until the full pack is in. Each file is saved on the
phone (`word_pack_store.dart`), reopens offline and refreshes quietly after 7 days. The file is still one
download per language; splitting files per level on `content-packs` would make the first screen faster still.

## Daily study
- The Today card shows time studied, cards answered against the daily goal (Off/10/20/50/100) and
  the streak: a day counts with at least one card review or one finished focus session
  (`domain/study_streak.dart`). Tapping it opens the week: cards per day, focus time, best streak.
- The review reminder fires once a day at the chosen time, only on days with cards due; it can be
  switched off in Settings.
- Flashcard text size (Settings → Appearance) scales the review card only.

## Games (never write FSRS or the review log)
- Six games from the deck side panel: match pairs, quick drill, type the answer, listening, timed challenge and
  **complete the sentence**. The daily round (Flashcards screen) mixes the hardest cards of all decks.
- Sentence game (`domain/sentence_rules.dart`, `card_game_screen/sentence_board.dart`): takes the card's own
  Example field and hides the front word (`___`). A card is used only when the example contains that word as a whole
  word (case-insensitive); Chinese/Japanese/Thai accept the exact text only. Four choices: the word and three fronts of
  other cards. Fewer than 4 such cards: a clear message. The full sentence is read after the answer when a voice exists.
- Medals by best score: bronze 60%, silver 80%, gold 95% (colour only). Deck statistics list, per game played, the best
  score, the medal and the number of finished rounds (`games.rounds.<deck>.<kind>` in the key-value store).
- Help: "What are the games?" in the in-app guide.
- Daily round reminder (Settings → Notifications, off by default): one notification, 30 minutes after the review
  time, opens the daily round; planned only while 4 playable cards exist (`NotificationIds.dailyRound`).
- Sharing, no account or tracking, system share sheet only (`shared/share_text.dart`): Settings → About → "Invite a
  friend" (short text + releases link); game summary → Share (e.g. "I got 8 of 10 in ...; can you beat me?" + link);
  deck long-press → "Share deck with a friend" (JSON; the deck menu already had it).
- Levels: a card added from a word pack carries the pack's level (A1…C2, N5…N1, HSK1-6, TOPIK1-6) as its tag
  (`domain/card_levels.dart`). The deck side panel shows level chips above the games only when the deck has levels;
  the chosen level filters the cards (`CardGameScreen.level`). Decks added before this have no levels: no chips.
- Share picture: game summary → Share sends a PNG drawn in code (`presentation/game_share_card.dart`: calm gradient,
  medal colour, game name, score; no name, no cards) plus the challenge text; text only if the picture fails.
- Deck as a file: "Share deck with a friend" now sends a `.json` file. A received deck file opens in the app
  (Android `VIEW`/`SEND` filters for `application/json`, `IncomingFile.kt`, `application/incoming_deck.dart`): it is
  imported as a new deck and opened. Only this app's deck format is accepted.
- Not built yet: golden screens (need Flutter to generate).
