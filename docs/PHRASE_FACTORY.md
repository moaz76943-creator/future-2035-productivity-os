# Independent 40-language phrase factory (milestone 1)

Code: `tool/phrasefactory/` (registry, schema, store, ranking, models, release, cli, tests). Run tests: `python3 tool/phrasefactory/test_factory.py`.

## What exists (verified by tests)
- 40-language registry (ISO 639-1/3, BCP-47, script, target variant). Variants are defaults the owner must confirm.
- Source/license registry: every source starts unverified, so every phrase from it is `BLOCKED_LICENSE`. Restrictive sources (Tatoeba, OpenSubtitles, Wikipedia, Leipzig, FLORES, wordfreq data) stay blocked even if listed as verified. A person must fill `SOURCES_VERIFIED` (who, date, url, license text) before a source can be used.
- Record schema, 8 statuses with a legal-transition table. `APPROVED` needs: verified license, grammar/naturalness/semantic/variant checks passed, naturalness confirmed by a native reviewer, no duplicate, evidence kind in corpus_count / aggregate_stat / original. A model-estimated frequency is rejected.
- Ranking (35/25/15/15/10, initial weights, unvalidated), near-duplicate detection, selection by CEFR 500/400/300 and 12 categories that reports shortfalls and never pads.
- SQLite durable queue (960 tasks = 40 x 24 x 50), leases, checkpoints, stale-worker protection, approved records never overwritten, single-writer release lock.
- Release gate: exactly 1,200 approved, no duplicates, all checks passed, licenses OK, schema valid; writes manifest, phrases.jsonl, phrases.sqlite, quality-report, provenance-audit, checksums.
- Tiered model interface (cheap first, escalate when unsure, cost logged per call). The project router is wrapped; no provider is hard-coded.

## Honest status
- Approved phrases: **0 of 48,000**. No corpus has been ingested (the earlier download from downloads.tatoeba.org was refused and not worked around; Tatoeba is attribution-licensed anyway), no source license is verified, and no native reviewer has checked anything.
- Not built yet: corpus ingestion adapters, candidate extraction, language QA prompts, human-review import/export, the five-language pilot, measured cost numbers.
- The 1,200-seed hand-written work (tool/handwork, waves 1-4) is separate: those cells are translations of one English list, not independent per-language discovery, and none is native-reviewed.

## Milestone 2: fast, token-free pipeline (what runs today)
Pronunciation is dropped (the app has TTS; CLAUDE.md forbids written phonetics). No second AI model is used.
1. `python3 tool/phrasefactory/ingest.py OUT` turns every cell in `packs/hand/phrases_NN.csv` (+ `phrase_sections.json` for category and CEFR) into per-language records (`OUT/<lang>/records.jsonl`, `OUT/factory.sqlite`): about 22,000 records in 65 languages, B2+ seeds left out. 0 model tokens.
2. `python3 tool/phrasefactory/lt_check.py OUT LT_LIB LANG...` runs LanguageTool in one Java process (de: 536 phrases in about 15 s; 19 languages in about 75 s). Rules that contradict project cell rules (inverted question mark, end punctuation, tashkeel) are ignored. Only flagged cells need a human or Claude look, so reading effort goes to about 1% of cells.
3. Setup of LT_LIB (LGPL checker, not shipped): Maven `org.languagetool:languagetool-core` and `language-<code>` version 6.6, `mvn dependency:copy-dependencies`. Languages covered: de fr es it pt nl ru pl uk sv ca el ro sk sl ja zh ar fa. Not covered: ko hi bn tr vi id th ur cs hu fi da nb bg hr sr ms fil sw ta te mr (no module used here).
4. `python3 tool/phrasefactory/report.py OUT docs/PHRASE_FACTORY_REPORT.md` writes the per-language table.
- First real result: 3 confirmed errors fixed in `corrections.py` (de `Enthaelt das Milch`, sk `poblizku`, sl `Boli`). These cells are still wrong in the already merged content packs and need replacing (listed in NEEDS_NATIVE_REVIEW.md). Remaining flags are mostly false positives (loanwords, fragments); uk `Давай/Давайте`, uk `Доставка`, ca `Sóc` (IEC accent rule) and ar flags need a native view.
- Gaps (real): about 540 A1-B1 records per language vs 1,200 target; CEFR is skewed to A2/B1 (A1 about 90 vs 500). Frequency evidence: none (no licensed corpus ingested), so no phrase may claim to be among the most frequent. License of `own_generation` is unverified, so every release is blocked by the gate.
