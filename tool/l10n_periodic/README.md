# Periodic localization review (81/81)

One command reviews every Deep Focus locale for mechanical
localization integrity. It is designed to be called by the existing
app cycle and by CI exactly as-is; it owns no schedule and changes
none. Free, offline, pure Python stdlib, read-only unless a report
path is given.

## Run it

```bash
# Pilot first (measured subset), then the full 81:
python3 tool/l10n_periodic/review.py --langs ar,de,zh_Hant \
    --content-dir <content-packs checkout>/content-v2

# Full periodic run: ARB + packs/hand + shipped content packs
python3 tool/l10n_periodic/review.py \
    --content-dir <content-packs checkout>/content-v2 \
    --report <report.md> --json <report.json>

# CI form (no content checkout there): ARB + packs/hand, still 81/81
python3 tool/l10n_periodic/review.py
python3 -m unittest discover -s tool/l10n_periodic -p 'test_*.py'
```

## How it is gated without touching any schedule

- `test/unit/languages/l10n_periodic_gate_test.dart` runs the CI
  form inside the unit-test shards CI already runs on every PR; a
  BLOCKER in any locale fails the shard with the report attached.
- `tool/check_all.sh` (and therefore `tool/fast_check.sh`) runs it
  locally before a commit.
- The existing periodic app cycle calls the full form with
  `--content-dir` and appends the ledger entry; its timing is the
  cycle's own and is not changed here.
- Adding the same two commands as a step in
  `.github/workflows/df-muse-ci.yml` is BLOCKED for the GitHub App
  integration (verified 2026-12-31: pushing that path returns
  `403 Resource not accessible by integration`). Whoever next
  pushes with workflow permission may add, after the native-review
  lines: `python3 tool/l10n_periodic/review.py` and the unittest
  discover line above. Until then the Dart gate above is the CI
  enforcement, and it is sufficient.

Exit code is 1 exactly when a BLOCKER exists; the last line prints
`L10N_PERIODIC_OK` or `L10N_PERIODIC_BLOCKED <n>`.

## What it checks, per language, with denominators

- `lib/l10n/languages.json` is the only source of language, dialect,
  script and direction (RTL derives from the Arab script). Exactly
  81 locales, no banned language live, every script known.
- Every `app_*.arb`: present, parsable, no missing key in a full
  locale, no key outside the English template, placeholder/ICU
  argument sets identical to English, balanced ICU braces, no empty
  value, no control character, zero حضرتك, zero IPA/transliteration
  (Azerbaijani schwa is orthography, allowed for `az` only).
- `packs/hand` only. Archive folders (`backup/`, `held/`, `seed/`,
  `built/`, `candidates`, `auto_batches`, `vmap`, `metadata`) are
  never opened, and any `rule=pronunciation` row is skipped. Empty
  hand cells are an owner decision, counted as KNOWN-LEFT, not work.
- Shipped `content-v2` packs when `--content-dir` is given: all 81
  folders (`pa_Arab` ships as `pa-Arab-PK`, `tg` as `tg-TJ`), every
  section file present (`letters` only for the 33 non-Latin
  scripts), every `.jsonl.gz` parsable, no duplicate ids, sentence
  ids exactly `S0001`–`S5000` per language (1:1 across 81), every
  sentence non-empty with register in {formal, informal, neutral},
  verb links counted, and every string in every record scanned for
  حضرتك, IPA and control characters.

## Severity ceiling (owner rule, do not widen)

- **BLOCKER** — a learner-visible error, a banned item, a loss, or a
  broken guard. Fails the run; fix immediately, with evidence, then
  re-run the same command and record before/after numbers.
- **R2** — quality/consistency (e.g. a value identical to English
  that may be a cognate, an empty word value). Recorded for the next
  round. No new layers, no generated items.
- **UNKNOWN** — doubtful with no evidence (e.g. an English banned
  term appearing as a word itself, a Latin-only string in a
  non-Latin locale that may be a brand). Named and counted, never
  rewritten by guessing; a native reviewer or the owner decides.
- **KNOWN-LEFT** — owner-decided state (empty hand cells).

Naturalness is **UNKNOWN in 81/81**: no native speaker has reviewed
these strings. This tool proves mechanical integrity only, and a
clean result for one language says nothing about another.

## Ledger

Append one entry per full run to `LEDGER.md` beside this file: date
(Asia/Amman), base commit, content-packs commit, denominators,
BLOCKER/R2/UNKNOWN/KNOWN-LEFT counts, fixes landed, and what stays
UNKNOWN by name. Never edit a past entry; add a new one.
