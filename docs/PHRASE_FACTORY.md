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
