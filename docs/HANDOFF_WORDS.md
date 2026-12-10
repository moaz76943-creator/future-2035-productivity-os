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
| freq_pilot_1 | world.common_01 | 109 | ar, es, fr | written, not yet wired to the app catalog |

## Next
1. Finish pilot to 2,000 concepts (es, fr + ar pivot); show 50 random words for review.
2. Wire the topic: tool/ai/packs/catalog.json, assets/taxonomy/alias.json + sections.json, names in assets/taxonomy/names/<lang>.json (67 files).
3. Add more languages (de it pt ru tr ... ) as extra columns.
