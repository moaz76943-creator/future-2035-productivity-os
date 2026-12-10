# Handoff: 20,000-word expansion (written words, own-knowledge source)

Source policy: words are written by Claude from its own knowledge of each language (packs/PROVENANCE.md).
No dictionary, PanLex or Wikidata data is copied. The frequency list (wordfreq) is used only to rank English concepts.
No native speaker has reviewed any word. Unsure words are left empty, never guessed.

## FIRST STEP of every session: the word index (saves reading 200k CSV lines)
`python3 tool/ai/packs/wordindex.py build .` (3.5 s, writes git-ignored build/wordindex.sqlite), then:
- `has . es casa` exit 0 = exists (prints where), exit 1 = absent.   - `find . lamp [lang]` search words/English.
- `new . es list.txt` keep only words not yet in `es`.             - `gaps . es 50` English concepts with no `es` word.
- `stats .` unique words per language. Rebuild after every merge. Never read packs/hand/*.csv whole.

## Tools (tool/ai/packs/)
- `freq_candidates.py <root> <count> <out.txt> [skip]` picks new English concepts by rank; skips existing, inflected, excluded-topic words.
- `freq_build.py <root> <branch> <name> <langs> rows.tsv...` validates TSV rows (en, ar, langs...) and writes `packs/hand/<name>.csv`; prints added/rejected.
- Tests: `test_freq_candidates.py`, `test_freq_build.py`.

## Status
| batch | branch | concepts | languages | state |
|---|---|---:|---|---|
| freq_pilot_1 | world.common_01 | 109 | ar, es, fr | written, not yet wired to the app catalog |

## Next
1. Finish pilot to 2,000 concepts (es, fr + ar pivot); show 50 random words for review.
2. Wire the topic: tool/ai/packs/catalog.json, assets/taxonomy/alias.json + sections.json, names in assets/taxonomy/names/<lang>.json (67 files).
3. Add more languages (de it pt ru tr ... ) as extra columns.
