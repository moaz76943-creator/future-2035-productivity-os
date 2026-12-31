# Periodic localization review — ledger

Append one entry per full run; never edit a past entry. Recipe and
severity ceiling: `README.md` beside this file.

## 2026-12-31 Asia/Amman — first full run, 81/81

- Base: `claude-dev` at `aeda8de7371fdc8ebca6d72670955230d4b11d59`
  (verified live before work). Content packs: `content-packs` at
  `36318899c48c427f2461178625421ee8d321dce3` (`content-v2`).
- Pilot first: ar + de + zh_Hant (+ en template) with content,
  BLOCKER 0 after fixing three tool defects the pilot exposed
  (ICU branch bodies read as placeholders, `letters` required of
  Latin scripts, Hausa/Lingala orthography in non-live hand columns
  read as IPA). No app data was changed by the pilot.
- Full run: `review.py --content-dir <content-v2>`, 3m23s wall,
  exit 0, `L10N_PERIODIC_OK`.
- Denominators: 81 locales; 81 ARB files, 1,714 template keys,
  122,469 stored ARB strings; `packs/hand` 728 files, 313,930 rows,
  1,275,662 strings (archive folders unopened, pronunciation rows
  excluded); content 1,815 pack files, 4,723,165 records,
  65,828,023 strings scanned — words 1,183,307, sentences 405,000
  (ids exactly S0001–S5000 in each of 81), verbs_index 121,322,
  verb_links 59,933 with 0 unresolved, levels 2,035,466.
- Result: **BLOCKER 0** in 81/81 (no missing/extra ARB key, no
  placeholder or ICU break, no empty value, zero حضرتك, zero IPA,
  no duplicate id, no missing pack file). No blocker existed to
  fix, so no content or ARB value was changed in this round.
- R2 719: ARB values identical to English (cognates/format strings
  included; a reader decides, next round). Empty word values: 0.
- UNKNOWN 308, named not guessed: 48 Latin-only ARB values in
  non-Latin locales (brand `Deep Focus` among them), 91 banned-term
  hits inside content (e.g. pt `romance` as a word itself), 29 in
  `packs/hand` (e.g. `Ramadan` as a translated word), 140 IPA-range
  letters that are the orthography of non-live hand columns
  (ha/ln/gn). Religious-root and romance-word decisions stay with
  the owner/native reviewer; nothing was rewritten.
- KNOWN-LEFT 325,426: empty `packs/hand` cells, left empty by
  owner decision.
- Naturalness: **UNKNOWN in 81/81** — no native speaker reviewed
  anything. Mechanical integrity only; one language's clean result
  says nothing about another.
- Guard: 14 negative-mutation tests pass (`test_review.py`); the
  ARB + hand form runs in CI through
  `test/unit/languages/l10n_periodic_gate_test.dart` and locally
  through `tool/check_all.sh`. A direct step in `df-muse-ci.yml`
  is BLOCKED for the GitHub App integration (403 on the workflows
  path, verified); the exact two lines are in `README.md`. No
  existing cycle or schedule was touched.
