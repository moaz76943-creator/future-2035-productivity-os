# Handoff: word expansion to each language's own cap (NOT 20,000) (written words, own-knowledge source)

Source policy: words are written by Claude from its own knowledge of each language (packs/PROVENANCE.md).
Provenance (accurate): words come from three sources. (1) Gemini translations of numbered request files, (2) the AI agent's own knowledge for languages it knows well (files `c_own_<lang>_<n>.csv`), and (3) the hand CSVs of earlier batches. Local dictionary and frequency lists (Hunspell, wordfreq) are used only to check spelling and to rank English concepts; no dictionary, PanLex or Wikidata entries are bulk-copied. No native speaker has reviewed any word. Words held by the filters stay in `packs/held/`.
No native speaker has reviewed any word. Unsure words are left empty, never guessed.

## SIMPLE MODE (owner, 2026-12-10) - read this first
Write words you know, up to each language's cap; one single word per cell; filter with `wordindex.py plan`.
Bigger batches (400-600 words, many languages at once), then `bash tool/ship_words.sh "title"` = one merge into claude-dev.
Data-only batches run only the data-safety check (full tests only when tools/code change). NO app build, NO APK CI.
Held/doubtful cells go to packs/held. Never delete. No translator key. After the words: PHASE 2 regrouping.

## THE TARGETS (owner, 2026-12-10): a ceiling per language, 2,500 to 6,000, by how reliably Claude writes it
ONE rules file for everything: `packs/language_rules.json` (it replaced LANGUAGE_RULES.md, AGENT_EXPANSION_GUIDE.md,
expansion_config.json, expansion_plan.json). It holds the policy, ability classes and caps, filters (hold, never delete),
the word-index documentation, the priority ladder, scales and the specifics of every one of the 71 app languages.
Classes: A 6,000 (19 languages) | B 5,500 (25) | C 5,000 (21) | D 4,000 (mn ky) | V 2,500 (en_GB es_419 pt_PT fr_CA, variants).
The class is Claude's own honest assessment of its ability, not a measured accuracy. A cap is a ceiling: stop at it or earlier.
A language already above its cap is left exactly as is (27 are: e.g. ru 10,421, el 10,084, pl 9,992). Never delete to reduce.
Real counts: branch `content-packs` (`git show origin/content-packs:packs/<lang>.json`, `items`). wordindex.py only sees
claude-dev sources, so it reads lower. Still below cap on 2026-12-10 (about 36,500 words in all): C class si 56%, eu 66%, pa ta gu ne kn ka hy ml
~67%, is uz az mr te kk sw 68-85%; B class nb fil sk hr ca hu da gl af lt sl et lv 82-93%; D class ky 79%; A class id 94%, pt 98%, zh_Hant 99%.
Work on the language furthest below its cap first. Filters: anything doubtful is HELD in `packs/held/*.csv` (and by purge.py in
`packs/quarantine/<lang>.json` on content-packs), never deleted by a filter; `wordindex.py held .` summarises it.

## FIRST STEP of every session: the word index (never read packs/hand/*.csv whole)
It refreshes itself: every command re-reads only source files whose size/mtime changed, so any word added by any
tool or `git pull` is searchable at once, with zero tokens. Run from the repo root:
- `python3 tool/ai/packs/wordindex.py has . es casa` exit 0 = exists (`~` = same word without accents), 1 = absent
- `... plan . es 300 /tmp/x.tsv` English<TAB>Arabic concepts `es` still lacks (uses the Arabic bridge of old lists): fill the `es` column only
- `... new . es list.txt` | `find . lamp [lang]` | `gaps` is now `plan`
- `... coverage .` all 71 languages: words, concepts, remaining to each language's own cap | `stats .`
- `... audit . es` project word checks on every word | `dupes . es` | `sample . es 50 7` random review words
Languages and scripts come from lib/l10n/languages.json, never from a hand-written list.

## Tools (tool/ai/packs/)
- `freq_candidates.py <root> <count> <out.txt> [skip]` picks new English concepts by rank; skips existing, inflected, excluded-topic words.
- `freq_build.py <root> <branch> <name> <langs> rows.tsv...` validates TSV rows (en, ar, langs...) and writes `packs/hand/<name>.csv`; prints added/rejected.
- `wordindex.py` (+ `wordindex_rows.py`, `wordindex_reports.py`): the index above.
- Tests: `test_freq_candidates.py`, `test_freq_build.py`, `test_wordindex.py`.

## Verification + cheap commands (no data-file reading)
- `wordindex.py real .` real counts vs caps; `rules . <lang>` that language's rules; `held .`; `plan . <lang> N` skips held concepts.
- `freq_build.py fill <root> <name> <langs> plan.tsv fill.tsv` (writer gives only `english<TAB>word`; Arabic+branch joined) and `--verify` (cells that fail go to packs/held, never deleted).
- `verify.py check . <lang> w1 w2` / `audit . <lang>`; policy in language_rules.json policy.verification. Translator needs key host translation.googleapis.com (owner saves it via credential form); without it C/D/noisy-doubt cells are held as unverified.
- 400-line rule: only hand-written Dart/Kotlin/Java (tool/check_file_size.py); word CSV/JSON not limited; keep Python tools <400.

## AT CAP (do not add more; real count on content-packs + merged batches)
id, pt, zh_Hant (2026-12-10). Others still below: run `wordindex.py real .` (content-packs counts, do NOT include batches merged after the last df-packs run: add them by hand: sum of non-empty cells per language in packs/hand/*_gap_*, *_new_*.csv).
Concept pool: most concrete nouns already exist; new concepts are found with `wordindex.py new . en words.txt` (English concepts the app lacks), then `mk.py`-style lines -> plan/fill -> `freq_build.py fill ... --verify`.

## Batch tools (all in tool/ai/packs, no data-file reading)
- `fill_lines.py <langs> plan.tsv in.txt <dir>`: writer lines `english|lang=word;...` -> plan/fill; `freq_build.py fill . <name> <langs> plan fill --verify`.
- `cap_status.py` (languages below cap, real + merged batches) and `cap_status.py trim <lang> <n>` (keep a language at its cap).
- `bash tool/ship_words.sh "title"`: checks + commit + PR + squash-merge + reset. Always filter the writer list by `wordindex.py plan . <lang>` first (a concept the language already has is skipped).
- PHASE 2 (after the words): regroup words into fitting sections and add new sections/branches (catalog.json, tool/taxonomy/spec_tree.py + spec_rules.py, alias.json, sections.json, names/*.json in all languages); never delete or change existing words.

## Status
| batch | branch | concepts | es words | fr words | state |
|---|---|---:|---:|---:|---|
| freq_pilot_1 | world.common_01 | 109 | 109 | 109 | NOT wired (new topic) |
| gap_es_fr_1..4 | existing branches | 690 | 641 | 648 | live in existing topics, no wiring needed |

| gap_de_it_1..2 | existing branches | 347 | de 331 | it 328 | live (merged per batch) |

es/fr gap-fill is DONE for everything translatable with confidence. Left on purpose (171 es / 155 fr): money matters, religion,
politics, long sentences (>3 words), uncertain loanwords. `freq_build.py` now also leaves a cell empty when the word already
stands for another concept in the same topic (reason: same word as another concept in the topic).

## Workflow (owner's rule, 2026-12-10): NO app build / APK CI. Each finished batch: check_all + fast_check, PR to claude-dev, squash-merge,
then `git fetch origin claude-dev && git reset --hard origin/claude-dev && git push --force-with-lease origin <branch>`.
de/it: translated so far the same concepts as es/fr batches 1-2 (home, body, food, hobbies, shopping, family...). Still to do for de/it:
the concepts of es/fr batches 3-4 (school, science, verbs, countries, farm, nature, jobs, safety, shapes, space, sports, work).
Order of languages after that: pt ru tr zh ja ko hi id vi fa pl nl uk sv, then every other language of lib/l10n/languages.json.

## Next
1. es/fr gaps done. Next language pair: de + it (same method: plan, intersect, translate, freq_build).
2. Run `wordindex.py plan` for de it pt ru tr zh ja ko hi id vi fa pl nl uk sv, fill the gaps (same existing branches).
3. Only after gaps: new frequency concepts (`freq_candidates.py`) in a new topic; wire catalog.json, alias.json, sections.json, names/*.json.
4. Known data issues (report only, do not delete): `wordindex.py audit . si|pa|sr|kn|uz|bn` shows words outside their script.

## Gemini replies: ingest checklist (mistakes seen so far, do not repeat)
1. Map `english -> word` ONLY for concepts in that language's plan file; slice plans by line ranges, never regenerate (the plan reads content-packs and re-lists unbuilt work).
2. Run `python3 tool/ai/packs/gem_check.py <lang> in.txt` before `fill_lines.py`: it flags wrong script, copies of the English word and one word given to several concepts.
3. Read the flagged lines and a sample of 30 unflagged ones. Known Gemini faults: a neighbour-concept word (mule -> giraffe, padlock -> key, hard -> expensive, abroad -> office), glued multi-word verbs, a word for the Arabic gloss instead of the English concept, a second half of the file that repeats concepts the app already has.
4. Drop wrong cells by concept name; never edit existing rows. Blank any cell with a space.
5. Build with `freq_build.py fill ... --verify`, run only `python3 tool/check_data_safety.py`, then `bash tool/ship_words.sh`.
6. Class D languages (ha yo ps om ig) are accepted without an independent check by owner decision (`policy.owner_accepts_unchecked`); say in the report that no native speaker reviewed any word.
7. Send request files with SendUserFile and a one-line caption naming the language and the count; keep long instructions inside the file, not in chat.

## PHRASE MODE (owner, 2026-12-11)
Multi-word concepts and sentences are allowed now: translate them idiomatically (natural meaning, never word-for-word), up to 9 words / 48 characters.
`freq_build.py fill|<rows> ... --phrases --verify --fresh`: `--phrases` lifts the one-word rule, `--fresh` skips a word the language already has anywhere (no duplicates). Delete the output csv before a rerun.
