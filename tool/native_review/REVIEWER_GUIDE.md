# Reviewer guide — Deep Focus native-speaker review

Thank you for reviewing. You will get one file for your language
(a spreadsheet `.csv`, or `.json` if you prefer). Each row is one piece
of text from the app: the English source, the current translation, and
where it appears. Your job is simple: **does this sound like something
a native speaker would actually write in this app?**

## The three columns you fill

| Column | What to write |
|---|---|
| `decision` | `accept`, `replace`, `reject`, or `note` |
| `replacement` | your better text — only for `replace` |
| `note` | why — required for `reject` and `note`, welcome always |

- **accept** — correct and natural as it is.
- **replace** — wrong, awkward, wrong register, or wrong dialect.
  Write the text you would ship.
- **reject** — should not be in the app at all. Say why in `note`.
- **note** — you are unsure, or it depends on context we did not give.
  Say what you need. Unsure is a valuable answer; never guess.
- Leave `decision` empty for rows you did not reach. Partial packs are
  welcome and import cleanly.

## Rules that keep the app working

1. **Keep every `{placeholder}` exactly as written** — `{count}`,
   `{name}` and friends are filled in by the app. You may move them to
   wherever your grammar wants them; do not translate, rename or drop
   them. Example: `{count} cards` → `{count} Karten`. In plural forms
   like `{count, plural, =1{1 card} other{{count} cards}}`, translate
   only the text inside each branch; never translate `plural`, `other`
   or the branch labels.
2. **Write in your language's own script.** No pronunciation guides,
   no transliteration, no IPA — the app never shows written
   pronunciation, by design.
3. **Your dialect, your register.** The pack header names the exact
   variant (for example Portuguese (Portugal), not Brazilian; Spanish
   (Latin America), not Spain). Judge for that audience, in the polite
   everyday register the app uses — formal where the app is formal,
   friendly where it is friendly, never slangy, never stiff.
4. **Clean content.** The app is family-safe: no religious, romantic,
   alcohol, gambling or similar content. If a row or your replacement
   drifts there, `reject` it with a note instead of rewording around it.
5. **Identical to English** rows are flagged on purpose: if the word
   truly is the same in your language, `accept` and write
   `identical-ok` in the note; otherwise `replace` it.
6. Do not edit the `item_id`, `source_en` or `current` columns. The
   importer checks them and refuses a pack that was altered, so your
   work cannot be applied to the wrong text.

## Priority

Rows are already ordered: doubtful words first (variants disagree —
pick the right one in `replacement`, or write a better word), then
placeholder strings, then identical-to-English, then a sample of the
rest. If time is short, do the top rows; they matter most.

## What happens with your file

Your decisions are validated mechanically (placeholders, script,
fallback, clean-content), applied to the app text, and counted in a
per-language coverage report. `reject` and `note` rows go to the owner
with your reasoning attached. Nothing is published from your file
without that validation step.

## Example rows (German, illustrative)

| source_en | current | decision | replacement | note |
|---|---|---|---|---|
| Home | Start | accept | | natural for a tab |
| {count} cards due | {count} Karten fällig | replace | {count} Karten sind fällig | verb needed |
| Thanks | Danke / Vielen Dank | replace | Vielen Dank | polite register fits |
| (flagged row) | … | reject | | not family-safe, owner rule |
