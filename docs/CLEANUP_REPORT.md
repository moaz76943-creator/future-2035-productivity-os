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
