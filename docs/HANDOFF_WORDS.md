# Handoff: 20,000-word expansion (written words, own-knowledge source)

Source policy: words are written by Claude from its own knowledge of each language (packs/PROVENANCE.md).
No dictionary, PanLex or Wikidata data is copied. The frequency list (wordfreq) is used only to rank English concepts.
No native speaker has reviewed any word. Unsure words are left empty, never guessed.

## FIRST STEP of every session: the word index (never read packs/hand/*.csv whole)
It refreshes itself: every command re-reads only source files whose size/mtime changed, so any word added by any
tool or `git pull` is searchable at once, with zero tokens. Run from the repo root:
- `python3 tool/ai/packs/wordindex.py has . es casa` exit 0 = exists (`~` = same word without accents), 1 = absent
- `... plan . es 300 /tmp/x.tsv` English<TAB>Arabic concepts `es` still lacks (uses the Arabic bridge of old lists): fill the `es` column only
- `... new . es list.txt` | `find . lamp [lang]` | `gaps` is now `plan`
- `... coverage .` all 71 languages: words, concepts, remaining to 20,000 | `stats .`
- `... audit . es` project word checks on every word | `dupes . es` | `sample . es 50 7` random review words
Languages and scripts come from lib/l10n/languages.json, never from a hand-written list.

## Tools (tool/ai/packs/)
- `freq_candidates.py <root> <count> <out.txt> [skip]` picks new English concepts by rank; skips existing, inflected, excluded-topic words.
- `freq_build.py <root> <branch> <name> <langs> rows.tsv...` validates TSV rows (en, ar, langs...) and writes `packs/hand/<name>.csv`; prints added/rejected.
- `wordindex.py` (+ `wordindex_rows.py`, `wordindex_reports.py`): the index above.
- Tests: `test_freq_candidates.py`, `test_freq_build.py`, `test_wordindex.py`.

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
