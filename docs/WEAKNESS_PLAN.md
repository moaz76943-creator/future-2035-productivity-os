# Remaining weaknesses and the plan to close them (measured 2026-12-09)

Measured with `python3 tool/taxonomy/coverage.py <content-packs>/packs`: 5275 shared concepts, 72 sections, 128 packs.

## Where we stand
| Group | State |
|---|---|
| 71 UI languages | all now 2449–2731 words (47–52%); before this work 48 (zh_Hant) to 2349 |
| English / Hindi / Arabic | 5235 / 4922 / 3880 (the reference ceiling) |
| 58 packs that are not UI languages (am, cy, ga, jv, km, ug, bo, ...) | flat 720 (14%), never enriched |
| Regional UI variants en_GB, es_419, fr_CA, pt_PT | no pack of their own (they use `base`) |
| Stray files `pt-BR` (0 words), `zh-CN` (339) | duplicates of `pt` / `zh`; delete or alias |
| Weakest 10 UI languages, before → now | zh_Hant 48→2459, pl 2178→2666, ur 2178→2626, bg 2183→2630, sv 2188→2449, zh 2189→2624, el 2210→2470, ru 2220→2674, tr 2236→2674, fa 2349→2645 |

## Root causes
1. **AI path is blocked, not slow.** `packs/log/*.md` on `content-packs` (about 470 shard runs): Gemini answers
   `HTTP 429 (daily quota)` (about 200 each per model) or 503, NVIDIA 429/503/timeouts, one OpenRouter model
   returns 404. So every shard ends with "every model is resting" and adds nothing; only hand CSVs (`packs/hand/*.csv`)
   landed words. `pick.py` is therefore verified by unit tests only, never by a real run.
2. **Uneven sections everywhere.** Mean share per section across all packs: feelings 8%, opposites 8%, adjectives 8%,
   routine 8%, directions 15%, verbs_work 15%, greet 19%, adverbs 20%, asking 21%, shades 22%, calendar 22%.
3. **~2600 allowed concepts still open per UI language** (`tool/taxonomy/gaps.py`).
4. All new hand words were written without native review; zh_Hant is machine-converted from zh (OpenCC s2twp).

## Plan (in order; each step ships as its own PR to `claude-dev`)
**A. Unblock the AI line (cheap, biggest lever).**
- A1. Rotate quota: run `df-packs.yml` once per day after the Gemini quota reset instead of the hourly chain; lower
  `--shards` to 2 so each shard gets more calls per key.
- A2. Remove dead models (404) from the router and keep 429-daily models off until the next day (health.json).
- A3. After the first run that adds words, check `packs/log` for `accepted` lines to confirm `pick.py` (no repeats of hand words).

**B. Even out sections for the 71 UI languages (hand batches, mechanical).**
- B1. `python3 tool/taxonomy/gaps.py <packs> /tmp/todo --top 150` writes the thinnest-section-first list per language.
- B2. Per language, fill the 8 weakest sections to ≥ 40 words (feelings, opposites, adjectives, routine, directions,
  verbs_work, greet, adverbs) using the batch builders `core1_build.py` / `core9_build.py` (dry-run through `hand.run`).
- B3. Order: big languages first (pl, ru, tr, ur, bg, sv, el, zh, fa), then the 40 second-tier ones.

**C. Whole-language gaps.**
- C1. Regional variants: confirm the app falls back to `base` for en_GB / es_419 / fr_CA / pt_PT; add small override
  packs only for words that really differ (colour/colour, ordenador/computadora, ...).
- C2. Delete or alias `pt-BR` and `zh-CN` (stray, 0 and 339 words).
- C3. Non-UI packs (58 at 720): only after B. Do the natural, widely spoken ones first (jv, su, cy, ga, eo, km, my, lo, ha,
  yo, ig, zu, xh, so, mg); the rare ones (bo, ug, dv, ...) only with a native reviewer.

**D. Quality.**
- D1. Native review of zh_Hant first (UI language, `reviewed: false`), then the 8 big languages' hand words.
- D2. Run `python3 tool/ai/packs/audit.py` after each batch; `check_l10n`, `check_data_safety`, `fast_check` stay mandatory.
- D3. Track progress with `coverage.py --md docs/COVERAGE.md` after each content-packs update.

Targets: every UI language ≥ 3000 words (57%) and every section ≥ 40 words after A+B; ≥ 4000 after C/D.

## Status update (2026-12-09)
- A1 done: `df-packs.yml` now runs 3x daily at 09:07, 15:07 and 21:07 UTC (after the Gemini quota reset) instead of every 30 minutes.
- C1 verified in code: `packCode()` in `word_packs.dart` maps en-GB, es-419, fr-CA and pt-PT/pt-BR to their base pack, so no extra packs are needed.
- C2: `pt-BR` and `zh-CN` pack files are never requested by the app (`packCode` maps them to `pt` and `zh`); they are harmless leftovers.
- B (batch 11): 189 everyday basics (opposites, adjectives, pronouns, greetings, food, bedroom/bath, kitchen, school) for zh ur bg sv el pl ru tr fa.
- C3 started: `no` and `tl` (non-UI packs) reuse the reviewed `nb` / `fil` hand words (+1886 / +1885 words, `core_12.csv`); `eo`, `cy`, `ga`, `jv` got greetings, numbers, feelings, adjectives, opposites (`core_13.csv`, 126–128 words each, no native review yet). Remaining non-UI packs stay at 720; rare ones only with a native reviewer.
- B3 (2026-12-09): `tool/handwork/xbranch.py` reuses a word already translated in one branch for the same concept in another branch when English, note and Arabic meaning are identical (same sense). `packs/hand/xbranch.csv`: 25,249 offered words across 124 languages (about 35–140 accepted per language after `hand.run` filters; Arabic is the reference so it gets none).
- C3 (cont.): numbers for la, mt, lb, fy, gd, ht, mi, mg, so, ha, yo, zu, xh (`core_14.csv`, only cells we are sure of). The other ~40 non-UI packs stay at 720 until a native reviewer is available.
- B2 (2026-12-09): feelings, adjectives, opposites, routine and routine_rest (117 words each) for the 39 second-tier UI languages that had none (`core_15a.csv`, `core_15b.csv`); zh_Hant already had them from the zh conversion. Written without native review.

## Execution log (2026-12-09)
- Step 3 (automatic check): `tool/handwork/quality_scan.py` + `docs/QUALITY_SCAN.md` (phrases over 6 words, Latin letters in non-Latin scripts, brackets/digits, one word reused for 6+ concepts). Current packs show only a few dozen hints per language.
- Step 4 (human review): `docs/review/<code>.csv` for 126 languages (150 sampled hand-written words each) with `docs/review/README.md`.
- Scheduled re-runs: a recurring scheduled task re-measures, checks `df-packs` and ships the next gap batch.
- Batch 16 (recurring plan): links_time, time_words, verbs_work, polite_end for zh ur bg sv el pl ru tr fa (core_16.csv, 67 concepts).
- Batch 17: directions, work verbs, character, feelings, polite phrases for fa th vi id (core_17.csv); zh_Hant +380 from the newly hand-written zh words (zh_hant_from_zh_2.csv).
- Target definition (2026-12-09): only 25 of 5355 concepts are archaic/legal function words (`tool/taxonomy/advanced.py`: hereby, whereby, whither, naught, ...). They stay in the packs but are excluded from the target with `coverage.py --core` (target 5330). The earlier guess of ~3500 everyday words was too low: the long tail is legitimate vocabulary.
- Open: 1470 concepts have no Arabic meaning (5355 − 3885), mostly everyday words added later (fresh, shy, instead, ...). Filling them needs a concepts-patch step in the pipeline (`hand.run` only adds translations); until then `xbranch.py` cannot reuse them.
- Batch 18: soup/salad/etc., calendar, shopping, character and direction basics (44 concepts) for the 39 second-tier UI languages (core_18.csv).
- Owner's filter extended (2026-12-09): tax, banks, banking, credit cards, interest, mortgage, loan, insurance, investment (and Arabic ضريبة، بنك، تأمين، ...) are not taught. `tool/ai/packs/purge.py` removes such concepts from `concepts.json`, `en.json` and every pack at the next `df-packs` run (words go to `packs/quarantine/<lang>.json`, nothing is lost); `hand.run` rejects them. Homonyms stay (taxi, river bank, power bank). User cards in the app are never touched.
- Batch 19: work verbs and polite-ending words for the 39 second-tier UI languages (core_19.csv). Per-language needs: docs/LANGUAGE_NEEDS.md.
- Batch 25 (2026-12-09): work verbs and polite phrases for de fr es it pt nl (core_25.csv, 69-73 accepted per language). Measured before it: median 2751 of 5371 (51%), weakest UI language zh_Hant 2624; all 58 non-UI packs still 720 (13%). Completion targets (median >= 90%, every UI language >= 75%, non-UI >= 40%) need roughly 2000 more reviewed words per UI language; hand batches add 70-120 per language per PR, so the gap is far larger than what hand batches can close. Next steps: unblock the AI line (A1-A3) and use native reviewers for rare languages.
- Batches 26-28 (2026-12-09): character, colors, shades, links, math, language_learning, routine_rest; feelings, opposites, adjectives; directions, clothing, restaurant, calendar, time_words for de fr es it pt nl (core_26..28.csv, 150-210 accepted per language per batch, ~800 per language in total since batch 25, about +15 points of share). Still open for these six: pantry, produce, family, shopping, greet, asking, and the long tail (about 1700 concepts each). The other 65 UI languages and 58 packs are untouched by these batches. The same rows can be reused as a template: one data file per language group, `core9_build.py` dry-run, `ship.sh`-style PR and merge.
- Batches 29-35 (2026-12-09, request "5000 words"): feelings, opposites, adjectives, character, directions, clothing, colors, shades, links, calendar, time words for ru pl tr uk cs sv (29-31), ro hu fi el bg da (32-33) and id ms vi ca hr sk (34-35). Accepted words (sum of the per-language lines of core9_build.py): 629 + 680 + 719 + 945 + 875 + 774 + 553 = 5175. Written without native review; doubtful cells are listed in docs/NEEDS_NATIVE_REVIEW.md.
- Batches 36-41 (request "15,000 words", running total): 36 ar fa ur th sr sl 1024, 37 same 1173, 38 lt lv et is sq mk 1043, 39 same 720, 40 same 1225, 41 be hy ka az kk uz 976 = 6161 of 15,000 accepted (sum of core9_build.py lines). No native review. (he is not a UI language here, so it was skipped.)
- Batches 42-46 (running total): 42 be hy ka az kk uz 670, 43 same 1208, 44 ta te ml kn mr gu 1016, 45 same 682, 46 same 1123; cumulative 10,860 of 15,000 accepted. No native review.
- Batches 47-49 (running total): 47 pa ne si sw af gl 983, 48 same 687, 49 same 1134; cumulative 13,664 of 15,000 accepted. No native review.
- Batches 50-51 (final, request "15,000 words"): 50 eu zh bs mn ky fil 920, 51 same 744; cumulative 15,328 of 15,000 accepted (target reached). Written by hand with no native review; see docs/NEEDS_NATIVE_REVIEW.md.
- Batches 52-55 (request "20,000 real words", running total): cleanup first (docs/CLEANUP_REPORT.md: 1,428 doubtful cells quarantined via packs/hand/remove.csv; new groups `colors` and `verbs`), then 53 uk sl nb ca hr sk 1085, 54 de fr es it pt nl 1025, 55 ru pl tr cs sv ro 857 (many were already present in those larger packs); cumulative 2,967 of 20,000 accepted after 55; batch 56 (hu fi el bg da id) adds 890 = 3,857 of 20,000 (sum of core9_build.py lines). No native review; cells not known for sure are left blank.
- Batches 57-62 (request "20,000 real words", running total): 57 ms vi ko ja bn 1448, 58 ar fa ur zh th sr 1238 (+195 zh_Hant by OpenCC), 59 lt lv et sq mk be 756, 60 af gl eu bs az uz 673, 61 ms vi ko ja bn 560, 62 ar fa ur zh th sr 400, 63 ms vi ko ja bn ar fa ur zh th sr (city, transport, weather, wild animals) 812 (zh_Hant converted too); cumulative 3857 + 5887 = 9,744 of 20,000 accepted (sum of core9_build.py lines; zh_Hant not counted). Not covered yet: hy ka kk ta te ml kn mr gu pa ne sw mn ky and the other level-B languages, plus the long tail of every language. The target of 20,000 was not reached; the rest needs more batches or native reviewers. No native review; cells not known for sure are blank.
- Batches 64-72 (running total, unverified in content-packs until df-packs finishes): 64 ms vi ko ja bn ar fa ur zh th sr (cumulative 11,299 after 64), 65 1604, 66 986, 67 1241, 68 804 (same 11 languages), 69 1435, 70 1467, 71 1357, 72 1157 (de fr es it pt nl ru pl tr uk cs); cumulative 21,350 by core9_build.py lines (counts before the df-packs screen; real accepted total to be measured with coverage.py). No native review; blank cells where unsure; no religious-meaning words.
- Phrases section (2026-12-09, request "phrases for all topics"): batches 1-33 in total about 23400 accepted cells (wave 3: 104 more seeds in batches 25-33: all Tier A languages plus 29 of them for lt lv et af gl bs sq mk be; the builder total re-counts the ar column, so the sum is approximate) (wave 2: 74 new seeds, batches 18-21 cover de fr es it pt nl ru pl tr uk cs sv ro hu fi el bg da id ms vi ca hr sk ko ja bn hi fa ur zh th sr sl nb fil zh_Hant) (docs/HANDOFF_PHRASES.md). Tier A (de fr es it pt nl ru pl tr uk cs sv ro hu fi el bg da id ms vi ca hr sk ko ja bn hi fa ur zh th sr sl nb fil + zh_Hant): the first 328 phrase seeds, hand-written; Tier B (lt lv et is sq mk be hy ka az kk uz ta te ml kn mr gu pa ne sw af gl eu bs mn ky): 63-76 short common seeds each; Tier C (si and rare packs) and he intentionally not written. No native review anywhere. The ~1200 additional seeds (~40 per topic) are still to be added to phrase_spec.py and translated. Wave 4 (batches 35-41, 122 more seeds, ar + 37 Tier A languages; zh_Hant pending the packs merge): 5173 more cells, so the running total is about 28,570 cells (approximate, ar re-counted per batch). Wave 5 (batches 42-83, imported seed pool, all 592 imported seeds done, ar + 38 Tier A languages, about 3,400 cells per 80 seeds): roughly 24,000 more cells, running total about 52,500 (approximate). Wave 6 (hand-written seeds, w6, batches 98-125 so far = 320 of 345 seeds, 3,300 to 3,400 cells per 80 seeds): about 13,400 more cells, running total about 65,900 (approximate). No native review.
