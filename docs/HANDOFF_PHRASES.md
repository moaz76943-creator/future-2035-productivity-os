# Phrase & sentence sections (plan and status)

Same idea as the word sections: a few main groups, a few clear sections under each, no crowding.

## Done (PR 1, no UI)
- `tool/taxonomy/phrase_spec.py` defines 10 groups and 40 sections. Its English rows live in
  `tool/taxonomy/phrase_rows.json`. Each phrase has one section and one CEFR level (A1-C2).
- Run `python3 -m unittest discover -s tool/handwork -p test_phrase_catalog.py` to compare the
  source modules with the published CSVs, including their section, English keys and hint alignment.
  Preserve published row order. The two historical wave 5 layouts have different starting points.
  Groups: greet, polite, shop, eat, travel, work, health, phone, feelings, daily.
- `tool/taxonomy/phrase_build.py [PACKS_DIR]`: checks the rules (8-12 groups, 3-6 sections per group, one section per phrase, levels, owner screen
  `rules.screen`) and writes `tool/taxonomy/phrase_sections.json`. With a content-packs checkout it links the 180 existing phrase concepts
  (`study.polite_phrases`, `basics.greetings`, `life.restaurant`, `world.directions`, ...) to their section through `keys`; no key is renamed and
  `alias.json` is untouched. Current result: 555 phrases, 180 already exist as shared concepts, 375 are new English seeds.
- `tool/taxonomy/test_phrases.py`: structure, uniqueness, levels, ordering (easier first), screen.

## Open (in this order, small PRs)
1. Model + tests (Dart): read `phrase_sections.json` next to `sections.json`; assignment by concept key; user edits (move, hide, pin, rename) stored in
   `key_values` / card tags on top of the default, like the word sections (`lib/features/flashcards/sections/`). Do not change tables (CLAUDE.md section 6).
2. UI: only the group cards on the first screen, then the sections; fixed "Study this section / Study all" button; default order = level, then commonness;
   a light words/phrases switch; search; one quiet progress line. Files under 400 lines, `EdgeInsetsDirectional`, ARB strings translated in all 71 languages.
3. Section titles per language (only languages where the title is certain; the rest show English).
4. Translations of the 375 new seed phrases: through `tool/handwork` batches (phrase concepts get ids `phrases.<section>.<id>`; A-level languages first).
   Seeds are not concepts yet: they only become concepts when a batch translates them, so no empty cards reach users.

## Translation batches (2026-12-09)
- Builder: `python3 -W ignore tool/handwork/phrases_build.py <content-packs>/packs phrasesNN_data phrases_NN.csv` (data file: `en=ar|lang1|..|langN` per phrase section;
  each English text must be a seed of `phrase_sections.json`; the concept lands in branch `phrases.<section>`, the Arabic meaning also feeds the `ar` pack).
  Phrase branches are skipped by `tool/taxonomy/build.py` (their tree is `phrase_sections.json`, levels A1-C2 live there).
- Seeds changed for the owner filter: removed wedding, card payment, allergy phrases; shortened 5 seeds over 40 characters; near-duplicates of existing concepts are skipped.
- Batch 1 (`phrases_01.csv`, de fr es it pt nl + ar): greet, polite, shop, eat, travel (dir_ask, transport, airport), 157 phrases, 1093 accepted cells.
  Blank on purpose: pt cells where Brazil and Portugal differ (bus, train, menu, bag). Still open: work, health, phone, feelings, daily seeds and the 20 other level-A languages.
- Batch 2 (`phrases_02.csv`, same 6 languages + ar): work, health, phone, feelings, daily; 171 phrases, 1186 accepted cells. With batch 1: all 328 new seeds written so far
  for de fr es it pt nl (+ ar) = 2279 cells. Seeds changed again for the filter (concept screen refused "spell" and "dead": now "how do you write it", "my phone has no battery").
  Skipped on purpose as near-duplicates of existing concepts: how far is it, my luggage is lost, please stay calm, please leave a message, the line is busy, speak slowly variants,
  less salt / no sugar / not too spicy please, water please, the bill please, I look forward to your reply, please accept my sincere thanks, if you do not mind,
  I would be grateful if you could, can I have, can I have it without, I like / I do not like (fragments), the battery is low, there is no signal.
- Next: translate the same 328 phrases for the other level-A languages (ru pl tr uk cs sv ... ko ja bn hi fa ur zh th sr sl nb fil), then add new phrases to `phrase_spec.py` (about 1,200 more to reach ~40 per topic).
- Batch 3 (`phrases_03.csv`, ru pl tr uk cs sv): the 157 phrases of batch 1, 1097 accepted cells. Builder now takes lines without the Arabic column (it reuses `phrases01/02_data.py`)
  and keeps working after the phrase concepts land in content-packs (do not rerun `phrase_build.py <packs>` for batches: it would add `keys`; the builder tolerates `phrases.*` keys anyway).
  Blank on purpose: tr "I am from", "I live in". Next: the 171 phrases of batch 2 for ru pl tr uk cs sv.
- Batch 4 (`phrases_04.csv`, ru pl tr uk cs sv): the 171 phrases of batch 2, 1195 accepted cells. Now all 328 written seeds exist in 12 languages + ar.
  Running total of phrase cells (batches 1-4): 1093 + 1186 + 1097 + 1195 = 4571 accepted (sum of `phrases_build.py` TOTAL lines, before the df-packs screen).
  Still open: the other 25 level-A languages (ro hu fi el bg da id ms vi ca hr sk ko ja bn hi fa ur zh th sr sl nb fil) and level B for these 328 phrases; ~220 seeds not yet written
  (the ones skipped as near-duplicates stay skipped) and about 1,200 new phrases still to be added to `phrase_spec.py`.
- Batch 5 (`phrases_05.csv`, ro hu fi el bg da): the 157 phrases of batch 1, 1096 accepted cells. Next: the 171 phrases of batch 2 for the same languages (batch 6).
- Batch 6 (`phrases_06.csv`, ro hu fi el bg da): the 171 phrases of batch 2, 1196 accepted cells. Next: batches 7-8 (id ms vi ca hr sk).
Batch 7: id ms vi ca hr sk, batch-1 phrases, 1099 cells accepted.
Batch 8: id ms vi ca hr sk, batch-2 phrases, 1197 cells accepted.
Batch 9: ko ja bn hi fa ur, batch-1 phrases, 1099 cells accepted.
Batch 10: ko ja bn hi fa ur, batch-2 phrases, 1194 cells accepted.
  Running total (batches 1-10): 4571 + 1096 + 1196 + 1099 + 1199 + 1099 + 1193 = 11453 accepted (before the df-packs screen).
Batch 11: zh th sr sl nb fil, batch-1 phrases, 1096 cells accepted.
Batch 12: zh th sr sl nb fil, batch-2 phrases, 1195 cells accepted.
Batch 13: zh_Hant generated from zh (OpenCC s2twp), 326 cells accepted.
Batch 14 (Tier B): lt lv et is sq mk, 76 short common phrases, 530 cells accepted.
Batch 15 (Tier B): be hy ka az kk uz, 76 short common phrases, 521 cells accepted.
Batch 16 (Tier B): ta te ml kn mr gu, 63 short common phrases, 437 cells accepted.
Batch 17 (Tier B): pa ne sw af gl eu bs mn ky, 63 short common phrases, 627 cells accepted.
  Final running total (batches 1-17): 11453 + 1096 + 1193 + 326 + 530 + 521 + 437 + 627 = 16183 accepted (before the df-packs screen).
Docs: totals after batch 17 (16183 cells); Tier C (si, rare packs) and he not written.
Wave 2 batch 18: 74 new seeds added to phrase_spec.py, de fr es it pt nl + ar, 493 cells accepted.
Batch 19: the 74 new seeds for ru pl tr uk cs sv (516 cells; pl/cs 'proud of you' left blank, gender uncertain). Needs native review: ru/uk register of 'ты' vs 'вы', cs/pl tykání.
Batch 20: the 74 new seeds for ro hu fi el bg da. Gendered forms (bg/el/ro) reworded neutrally. Needs native review: hu formal/informal mix, el diacritics, fi register.
Batch 21: the 74 new seeds for id ms vi ca hr sk (515 cells; gendered hr/sk/ca forms reworded neutrally or left blank). Needs native review: ms vs id register, vi pronouns, ca informal/formal.
Batch 22: the 74 new seeds for ko ja bn hi fa ur. hi/ur gendered forms reworded neutrally (permission/habit phrasings). Needs native review: ko/ja politeness level, bn tum/apni mix, fa colloquial vs formal, ur/hi neutral rewrites.
Batch 23: the 74 new seeds for zh th sr sl nb fil. sl 'proud of you' left blank (gendered). Needs native review: th particles (neutral, no khrap/kha), sr Cyrillic ekavian/ijekavian mix, fil po/opo politeness.
Batch 24: zh_Hant for the 74 new seeds, converted from the zh cells with OpenCC s2twp (74 cells). Needs native review: Taiwan wording.
Batch 25 (wave 3): 106 new seeds added to existing sections (116 rows, 10 already existed); ar de fr es it nl ru, 728 cells. Left out for all languages: 'you are a good friend' (gendered), 'I walk my neighbor's dog on weekends' (over 48 chars). Checked with tool/handwork/phrase_lint.py (vocabulary coverage; catches typos only) plus a second read of every cell. Needs native review: fr/es/it/nl tu-vous register, es billete vs boleto, ar masculine generic address.
Batch 26 (wave 3): the 104 new seeds for pl tr uk cs sv (624 cells). Gendered pl/cs/uk past forms reworded neutrally. Needs native review: pl Pan/ty mix, cs tykání/vykání mix, uk ти/ви mix, sv du/ni mix, tr formal sen/siz mix.
Batch 27 (wave 3): the 104 new seeds for ko ja zh th (520 cells). th without gendered particles (hello, who is this reworded). ja uses katakana for wifi and avoids the repeat mark. Needs native review: ko 해요/합니다 mix, ja polite level, th particle-free register.
Batch 28: zh_Hant for the 104 wave-3 seeds, converted from the zh cells with OpenCC s2twp (104 cells). Needs native review: Taiwan wording.
Batch 29 (wave 3): the 104 new seeds for ro hu fi el bg da (624 cells besides ar). Gendered forms avoided (ro/bg/el); el uses 'wireless network' because Latin 'Wi-Fi' fails the Greek script check. Needs native review: hu/fi (agglutinative, lint coverage weak), ro/da formal-informal mix, el check-in wording.
Batch 30 (wave 3): the 104 new seeds for id ms vi ca hr sk (624 cells besides ar). Gendered hr/sk/ca forms reworded neutrally. Needs native review: id vs ms register (kamu/awak/Anda), vi pronoun choice (bạn/tôi), ca vosaltres/tu mix, hr/sk polite forms.
Batch 31 (wave 3): the 104 new seeds for sr sl nb fil (416 cells besides ar). sr Cyrillic ekavian, gender-neutral rewrites for sr/sl. Needs native review: sr ekavian/ijekavian, sl dual forms avoided, nb bokmal du/dere mix, fil po/opo politeness mix.
Batch 32 (wave 3): the 104 new seeds for bn hi fa ur (416 cells besides ar). hi/ur gender-neutral by permission/habit/obligation constructions; fa mixes formal and informal as the seed implies. Needs native review: bn apni/tumi mix, hi/ur neutral rewrites sound natural?, fa colloquial vs formal, ur Nastaliq spelling conventions (e.g. wifi, ambulance).
Batch 33 (wave 3, Tier B): 29 short common seeds for lt lv et af gl bs sq mk be (261 cells besides ar). Only simple certain phrases; ka hy az kk uz ta te ml kn mr gu pa ne sw eu is mn ky not written (not certain enough without native review). Needs native review: be (Belarusian orthography, lint coverage weak), sq/mk, lt/lv/et inflections.

## Waves 2 and 3 (batches 18-33)
- Wave 2 (74 seeds, batches 18-24) and wave 3 (104 more seeds, batches 25-33) were appended to existing sections of `tool/taxonomy/phrase_spec.py`
  (`phrase_sections.json` has 725 phrases). Wave 3 data files build their rows from `tool/handwork/w3.py` (one translation per line, same order as
  `phrases25_data.py`), so a new language only needs a 104-line block.
- Covered: all Tier A languages for waves 2 and 3 (pt only for wave 2, mostly blank where BR/PT differ); zh_Hant via OpenCC (batches 24, 28);
  Tier B only lt lv et af gl bs sq mk be with 29 short phrases (batch 33). Not written: Tier C, he, and the other Tier B languages for waves 2-3.
- No native reviewer: `tool/handwork/phrase_lint.py PACKS_DIR phrasesNN_data ...` flags words that appear nowhere in the language's other pack items or ARB
  strings (typos / invented words only; weak for agglutinative languages ko hu fi). Every cell was also re-read against the English seed. Neither is a
  substitute for native review (see docs/NEEDS_NATIVE_REVIEW.md).
- Left blank or omitted for all languages: "you are a good friend" (gendered), "I walk my neighbor's dog on weekends" (over 48 chars).
- Open: the Dart model/UI above (steps 1-2), the remaining ~1000 seeds of the 1200 request, Tier B waves 2-3, native review.
Batch 34 (docs only): HANDOFF_PHRASES.md summary of waves 2-3, lint tool and open work.

## Wave 4 (batches 35-41)
- 122 new seeds appended to `tool/taxonomy/phrase_spec.py` (about 3 per section; `phrase_sections.json` now 847 phrases). Source lists live in `tool/handwork/w4_seeds.py`; `tool/handwork/w4.py` builds the data files from one numbered line per seed (`NNN translation`, index-checked, an index alone = blank cell).
- Batch 35: ar de fr es it nl ru pt (951 cells). Batch 36: pl tr uk cs sv (725). Batch 37: ko ja zh th (601). Batch 38: ro hu fi el bg da (845). Batch 39: id ms vi ca hr sk (843). Batch 40: sr sl nb fil (602). Batch 41: bn hi fa ur (606). Total 5173 accepted cells. zh_Hant still to convert (`tool/handwork/zh_hant_convert.py`) once zh cells land in content-packs.
- Progress against the 1,200-seed goal: 180 + 122 = 302 written, about 898 still to add (about 3 per section so far; sections need about 30 more each).

## Wave 5 (seeds imported from the owner's two pasted English/Arabic batches)
- `tool/handwork/w5_import_src.py` (raw English, topics 1-40 minus banking 15 and grooming 34) -> `w5_import.py` (normalise, deny list, dedupe vs existing seeds, topic->section map, HEURISTIC CEFR by length) -> `w5_seeds.json` + `phrase_spec.py`. Idioms/gendered/fragments were pruned by hand; 598 seeds remain, 6 of them are vocabulary concepts (skipped by `w5.py`).
- `w5.py` (sorted A1..B2, batch = slice A:B, index-checked blocks like w4). Batch 42-48: slice 0:74, ar + 38 Tier-A languages (pt neutral wording). No native review of any cell.
- Batch 49-55: slice 74:154 (80 seeds), ar + 38 Tier-A languages, 3,367 accepted cells (before df-packs screen).
- Batch 56-62: slice 154:234 (80 seeds), ar + 38 Tier-A languages, 3,342 accepted cells (before df-packs screen).
- Batch 63-69: slice 234:314 (80 seeds), ar + 38 Tier-A languages, 3,405 accepted cells (before df-packs screen). Cumulative w5: 314 of 592 seeds translated.
- Batch 70-76: slice 314:394 (80 seeds), ar + 38 Tier-A languages, about 3,400 accepted cells (before df-packs screen). Cumulative w5: 394 of 592 seeds translated. No native speaker reviewed any cell.
- Batch 77-83: slice 394:474 (80 seeds), ar + 38 Tier-A languages, about 3,400 accepted cells (before df-packs screen). Cumulative w5: 474 of 592 seeds translated. No native speaker reviewed any cell.
- Batch 84-90: slice 474:554 (80 seeds), ar + 38 Tier-A languages, about 3,400 accepted cells (before df-packs screen). Cumulative w5: 554 of 592 seeds translated. No native speaker reviewed any cell.
- Batch 91-97: slice 554:592 (38 seeds, the last of the imported pool), ar + 38 Tier-A languages, about 1,550 accepted cells (before df-packs screen). Cumulative w5: 592 of 592 imported seeds translated; about 306 more seeds are still needed for the 1200 target. No native speaker reviewed any cell.
- Wave 6 seeds (2026-12-09): the imported pool (592) was translated in full, so 345 more English seeds were written by hand for the 40 sections (`tool/handwork/w6_src.py` -> `w6_import.py --write` -> `w6_seeds.json` + `phrase_spec.py`; `phrase_build.py` rebuilt `phrase_sections.json`: 1792 phrases). `w6.py` mirrors `w5.py` (listing/build over `w6_seeds.json`). Translation batches 98+ use slices of `w6.ALL`. Heuristic CEFR (mostly A2), no native review.
- Batches 70-97 CSVs (`packs/hand/phrases_70..97.csv`) were generated by `phrases_build.py` dry-runs and are committed together with this note (they were left out of PRs 322-325 by mistake).
- Batch 98-104 (wave 6, `w6` slice 0:80): 80 seeds, ar + 38 Tier-A languages, about 3,350 accepted cells (before df-packs screen). Cumulative: 894 seeds from waves 1-5 plus 80 of the 345 wave-6 seeds. No native speaker reviewed any cell.
- Batch 105-111 (wave 6, `w6` slice 80:160): 80 more seeds, ar + 38 Tier-A languages, 3,312 accepted cells (before df-packs screen). Cumulative: 894 + 160 of the 345 wave-6 seeds = 1,054 of 1,200. No native speaker reviewed any cell.
- Batch 112-118 (wave 6, `w6` slice 160:240): 80 more seeds, ar + 38 Tier-A languages, 3,353 accepted cells (before df-packs screen). Cumulative: 894 + 240 of the 345 wave-6 seeds = 1,134 of 1,200. No native speaker reviewed any cell.
- Batch 119-125 (wave 6, `w6` slice 240:320): 80 more seeds, ar + 38 Tier-A languages, about 3,350 accepted cells (before df-packs screen). Cumulative: 894 + 320 of the 345 wave-6 seeds = 1,214 of 1,200 (target reached). No native speaker reviewed any cell.
- Batch 126-129 (Tier B, wave 6 `w6` slices 0:80, 80:160, 160:240, 240:320): 320 seeds into lt lv et af gl bs sq mk be (no ar column, gender-neutral wording, ambiguous cells blank), 2,842 accepted cells (before df-packs screen). Tier B now covers those 9 languages for 320 of the 345 wave-6 seeds plus the earlier short seeds. Not native-reviewed: Tier B is the weakest tier (et, sq, be, lv in particular need a native view). No native speaker reviewed any cell.
- Batch 130 (Tier B + ar, wave 6 slice 320:345): the last 25 wave-6 seeds, ar + lt lv et af gl bs sq mk be, 250 accepted cells. All 345 wave-6 seeds are now done for Tier B. Not covered for Tier B: the 894 seeds of waves 1-5 (only about 29 short ones). No native speaker reviewed any cell.
- Batch 131 (Tier B, wave 5 `w5` slice 0:80, the A1 seeds): lt lv et af gl bs sq mk be, 697 accepted cells. Also fixed mk `сè` (Latin è inside Cyrillic) to `сѐ` in batches 126-128. Tier B w5 progress: 80 of 598. No native speaker reviewed any cell.
- Batch 132-133 (Tier B, wave 5 `w5` slices 80:160, 160:240): lt lv et af gl bs sq mk be, 711 + 721 accepted cells. Tier B w5 progress: 240 of 598. No native speaker reviewed any cell.
- Batch 134-135 (Tier B, wave 5 `w5` slices 240:320, 320:400): lt lv et af gl bs sq mk be, 716 + 718 accepted cells. Tier B w5 progress: 400 of 598. No native speaker reviewed any cell.
- Batch 136-138 (Tier B, wave 5 `w5` slices 400:480, 480:592, 592:598): lt lv et af gl bs sq mk be, 720 + 1,009 + 54 accepted cells; batch 138 also carries Arabic for the last six w5 seeds. All 598 wave-5 seeds are now done for Tier B. Tier B so far: 345 wave-6 seeds + 598 wave-5 seeds + the earlier short ones. Not covered for Tier B: the wave 1-4 seeds. No native speaker reviewed any cell.

- Batches 139-142 (Tier B lt lv et af gl bs sq mk be, w7 seeds 0:320): 720+712+715+720 cells; 'w7.py' lists the 523 early seeds lacking Tier B. No native review.
- Batches 143-145 (Tier B, w7 seeds 320:523): 720+718+381 cells. All 523 w7 seeds now covered for lt lv et af gl bs sq mk be. No native review.

## App UI (steps 1-2 of "Open", done in one PR)
- Phrases are in the section tree: `tool/taxonomy/phrase_asset.py` writes `assets/taxonomy/phrases.json` (10 groups, 40 sections, ids `ph_<id>` so they never clash with word sections).
  `Taxonomy.parse(sections, alias, phrases)` appends them; pack key `phrases.<section>.<id>` belongs to `ph_<section>`; cards added from a phrase pack get tag `sec_ph_<section>`.
  A "Phrases" chip appears next to "Sections" once the deck has phrase cards. Titles: `assets/taxonomy/names/<lang>.json` for ar de fr es it pt ru tr zh ja ko; other languages show the English title (step 3 open).
- Section cards (`SectionTile`): tap the card to go in; tap its square or the arrow to slide the sub-sections down, tap one to go straight to it.
  A long press on any card picks it up (`SliverReorderableList`); the order is saved in `SectionEdits.order` (key_values `flash.sections.v1`, no table change, survives updates).
  The deck side menu has "Reorder sections" (`SectionsReorderSheet`, same store).
- Headphones on the deck screen ask which side to read: the language being learned, the own language, or both (`ListenMode`).
- Focus timer: a palette button in the corner of the timer picture (`timer_background.dart`): default picture, 10 plain colours (all >= 4.5:1 with the white clock) and the nature photos except thunder. Stored in `focus.prefs` as `timerBg`.
- New ARB keys (8) for all 67 languages: written by hand, no native speaker reviewed any of them.
