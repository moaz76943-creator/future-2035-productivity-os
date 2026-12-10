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
| batch | branch | concepts | languages | state |
|---|---|---:|---|---|
| freq_pilot_1 | world.common_01 | 109 | ar, es, fr | written, NOT wired to the catalog (new topic) |
| gap_es_fr_1 | existing branches (home.*, life.*...) | 181 | es 175, fr 177 | live in existing topics, no wiring needed |

Gap-fill (preferred, safest): `wordindex.py plan . es 100000 p_es.tsv` and the same for `fr`; 832 concepts lack both.
Done: first 181 of them (alphabetical by branch: home.* and the start of life.*). Continue from `life.shopping` onward.
Fill rows as `en<TAB>ar<TAB>lang1<TAB>lang2<TAB>branch` (the plan prints en, ar, branch) and run `freq_build.py`.
Rejections so far: es 6 (not a short term 5, content rule 1), fr 4 (not a short term). Left empty, never guessed.

## Next
1. Finish the remaining ~650 es/fr gap concepts, then show the 50-word sample (done once for batch 1, 49 fine, 1 fixed).
2. Run `wordindex.py plan` for de it pt ru tr zh ja ko hi id vi fa pl nl uk sv, fill the gaps (same existing branches).
3. Only after gaps: new frequency concepts (`freq_candidates.py`) in a new topic; wire catalog.json, alias.json, sections.json, names/*.json.
4. Known data issues (report only, do not delete): `wordindex.py audit . si|pa|sr|kn|uz|bn` shows words outside their script.
