# Real-phone check (5 minutes; what tests cannot prove)

Do it on a build from GitHub Actions (`qa-<sha>` release). Tick each line; report only what fails.

Sound (needs an installed voice for the language; Settings → text-to-speech):
- [ ] Deck with Arabic cards: Quick drill and Listening read the Arabic word clearly; no voice installed → text only plus one notice.
- [ ] Hindi, Japanese, Korean, Chinese deck: the word is read (or the notice shows); no broken letters on tiles.
- [ ] Match pairs: tapping a word speaks it; wrong join flashes red then clears.

Layout:
- [ ] Arabic app language: tiles, hint, summary and the typing field run right to left; an English word inside stays left to right.
- [ ] Largest font size: long meanings wrap, nothing is cut, buttons stay reachable.
- [ ] Typing game on a phone keyboard: the Check button stays visible above the keyboard.

Behaviour:
- [ ] Timed challenge ends at 0 and counts only answered cards; leaving the screen mid-round stops the timer and sound.
- [ ] After a game, today's review queue and due counts are unchanged.
- [ ] Daily round (Flashcards screen, under the due banner) draws from several decks.
- [ ] Complete the sentence: deck whose cards have an Example containing the word; the blank (___) fills with the word after the answer and the sentence is read (voice installed) or shown as text. Arabic sentence runs right to left.
- [ ] Deck statistics → Games: best score, medal colour and round count appear after one round.
- [ ] Settings → Notifications → Daily round reminder on: a notification arrives 30 minutes after the review time and opens the round.
- [ ] Settings → About → Invite a friend, game summary → Share, deck long-press → Share: the system share sheet opens with the text and link.
- [ ] Add a word pack with levels, open the deck side panel: level chips show; a chosen level plays only its cards (4+ needed).
- [ ] Game summary → Share: a picture (medal colour, game, score) plus text goes to another app.
- [ ] Share a deck to another phone with the app: tapping the .json file opens the app, imports a new deck and opens it (also when the app was closed).

