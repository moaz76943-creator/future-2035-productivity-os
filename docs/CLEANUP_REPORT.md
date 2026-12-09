# Cleanup report (session of the 20,000-word request)

`packs/hand/remove.csv` (lang, branch, en, reason) lists 1428 hand-written cells that were removed from the packs. At the next
`df-packs` run `purge.hand_removals` moves them to `packs/quarantine/<lang>.json` (nothing is lost) and `hand.run` never re-adds them.
User rows in the app are never touched.

| Reason | Cells |
|---|---|
| guessed academic/colour term, needs native review | 649 |
| Sinhala not trusted without a native reviewer | 534 |
| explanatory construction, not one word | 202 |
| explanatory phrase | 28 |
| doubtful | 3 |
| explanatory colour phrase | 2 |
| wrong sense (normal) | 2 |
| Latin letters in Greek cell | 1 |
| construction "... diye", not one word | 1 |
| Latin letter in a Greek word | 1 |
| doubtful form | 1 |
| loanword guess | 1 |
| idiom, not one word | 1 |
| wrong grammar | 1 |
| wrong sense | 1 |

Per language: si 534, sw 227, pa 28, ne 28, af 28, gl 28, te 27, ml 27, kn 27, mr 27, gu 27, is 26, ta 26, tl 25, lt 25, lv 25, et 25, sq 25, mk 25, ka 24, be 23, hy 23, az 23, kk 23, uz 23, eu 17, bs 17, mn 17, ky 17, ur 3, th 3, el 2, tr 1, ar 1, fil 1

Why: Swahili `mwenye ...` / `ya ...` / `wa ...` are explanatory constructions, not one word; Sinhala (si) batches 47-49 are level C
(not trusted without a native reviewer; the earlier basic si cells stay); tl descriptive phrases; academic and colour loanwords flagged in
NEEDS_NATIVE_REVIEW for the tier-B languages; cells with Latin letters inside non-Latin scripts; construction cells such as tr `... diye`.

## Section regrouping
`home` (9 sections) and `language` (11) were the most branched groups. Two new groups were cut out with the same section ids, so no key,
alias or user tag changes: `colors` (Basic colors, Shades) and `verbs` (4 verb sections). Now home 7, language 7, verbs 4, colors 2.
Titles "Colors" and "Verbs" were added to the 67 name files that exist (English falls back for `en`).

## Unified owner screen (haram / religious / rude / brand-or-person)
One rule set in `tool/ai/packs/rules.py` (`screen`, `cell_screen`, `phrase_problem`) is used by `concept_problem`, `term_problem`, `purge.banned_keys`
and `purge.split_pack`. It runs silently inside `df-packs` and `hand.run`: it never fails a build, it only moves the matching words to
`packs/quarantine/<lang>.json` (nothing is lost, user rows are never touched) and lets the rest continue. Ambiguous = isolated.
- Concept level (English is the shared reference, so every language follows): haram (alcohol, gambling, drugs, pork, sexual terms, magic, idols, music, ...),
  religious (worship places, rites, scripture, names of religions and sects, religious greetings; any religion, neutral "thanks / hello / good morning" stay),
  rude (insults, slurs, hatred, extreme violence), brand/person (famous brands and real famous people). Safety cap: if the new screen flags more than 3% of the
  concepts (`purge.SCREEN_CAP`) none of its hits are applied, because a rule is then broken, not the data.
- Cell level (the same ideas in a translation): whole-word, per-script lists of unambiguous terms only (no substring tests; short polysemous words such as
  ar شراب, ar جنس, hr puta, ms salak, is gott were left out on purpose). `phrase_problem` adds the phrase checks (brackets, digits, ellipsis, script mixing, explanatory tails, more than 14 words).
- Check after writing: `python3 tool/ai/packs/purge.py report PACKS_DIR .` prints what the screen would quarantine in the packs and in `packs/hand/core_*.csv` (dry run).
- Tests: `tool/ai/packs/test_purge.py` (accepted and refused examples, cap).

First dry run on all packs (content-packs, 128 languages, about 318,000 cells): 11 concepts and about 540 cells would be quarantined at the next `df-packs` run.
Concepts: mosque, prayer mat, prayer room, pray, halal meat, Eid, Eid al-Adha, Eid al-Fitr, Ramadan, religion (religious), epicurean (its note mentions sensual enjoyment).
Cells: about 540 religious (the concepts above in every language plus a few words such as id "burung gereja" = sparrow, a harmless compound that is caught by the stem "gereja";
re-add it by hand if wanted). The only rude hit was `loser` (neutral in sports and games), so it was removed from the list: 0 rude cells.
`packs/hand/core_*.csv`: 54 religious cells (Eid, prayer mat, halal) are skipped by `hand.run`.
Decision to confirm by the owner: the screen follows the written rule "religious terms of any religion are isolated", so Islamic terms (mosque, prayer, Eid, Ramadan, halal) leave the packs too.
To keep one of them, delete it from `SCREEN['religious']` in `rules.py`.
