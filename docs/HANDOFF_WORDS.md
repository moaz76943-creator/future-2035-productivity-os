# Handoff: 20,000-word expansion (written words, own-knowledge source)

Source policy: words are written by Claude from its own knowledge of each language (packs/PROVENANCE.md).
No dictionary, PanLex or Wikidata data is copied. The frequency list (wordfreq) is used only to rank English concepts.
No native speaker has reviewed any word. Unsure words are left empty, never guessed.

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
