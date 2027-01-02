# Native-speaker review packs (preparation, all 81 locales)

Deep Focus ships 81 languages/dialects and **no native speaker has
reviewed them yet**; naturalness is UNKNOWN. This tool makes the day a
speaker is available a same-day job instead of a new project: export a
prioritised pack for their locale, hand them `REVIEWER_GUIDE.md`, import
their decisions through mechanical guards, and read coverage per locale.
It contacts nobody, sends nothing, and costs nothing.

## Flow

```bash
# 1. Export (all 81, or --lang ar,pt_PT). --doubtful points at a
#    DOUBTFUL_WORDS.md when one exists; its rows become priority 1.
python3 tool/native_review/export_pack.py --out /tmp/review-packs \
    --cap 200 --doubtful path/to/DOUBTFUL_WORDS.md --base <commit>

# 2. The reviewer fills decision/replacement/note in <code>.csv
#    (or the JSON) following REVIEWER_GUIDE.md.

# 3. Validate + patch plan (dry run). Any invalid row fails everything.
python3 tool/native_review/import_decisions.py \
    --pack /tmp/review-packs/ar.json --decisions filled-ar.csv \
    --report /tmp/review-reports/ar.json

# 4. Apply UI replacements to the ARB (delta file for variants).
python3 tool/native_review/import_decisions.py \
    --pack /tmp/review-packs/ar.json --decisions filled-ar.csv \
    --apply-arb --report /tmp/review-reports/ar.json

# 5. Coverage for all 81, before and after.
python3 tool/native_review/coverage_report.py \
    --packs /tmp/review-packs --reports /tmp/review-reports
```

## Priority inside a pack

1. **Doubtful words** — variants that disagree; the reviewer picks one
   or writes a better word. Rows for non-live languages and the
   religious-concepts section of DOUBTFUL_WORDS are skipped, not guessed.
2. **{placeholder} strings** — word order and grammar around variables
   is where machine translation breaks first.
3. **Identical to English** — real translation or silent fallback?
4. **Deterministic stratified sample** of the rest (same pack every
   export, so two reviewers can split it without overlap).

The cap is split by quota (40% / 30% / 15% / rest) so the 237
placeholder keys cannot crowd out the sample; unused quota flows down.

Variant locales (en_GB, es_419, pt_PT, fr_CA, …) review their delta
keys plus inherited base text, marked `inherited from <base>`, so a
Portugal reviewer judges European Portuguese, not Brazilian: `pt` is
Brazilian (`pt-BR`) and `pt_PT` is European, per `lib/l10n/languages.json`.
Language, dialect, script and direction always come from that file.

## Import guards (mechanical, not linguistic)

A `replace` decision is refused when it drops/invents a `{placeholder}`,
unbalances ICU braces, contains IPA/transliteration characters
(Azerbaijani `ə` excepted — it is orthography there), has no character
of the locale's own script, repeats the English source (fallback), or
hits the clean-content filter (including Arabic `حضرتك`, banned 100%).
`reject`/`note` need a reason. Unknown items, duplicate rows, edited or
stale packs (digest/current-text mismatch) fail the whole import —
nothing is half-applied. Doubtful-word decisions are never auto-applied;
they land in the patch plan for the content owner, because word packs
rebuild from their own sources.

## Gate

```bash
python3 tool/native_review/check_native_review.py
python3 -m unittest discover -s tool/native_review -p 'test_*.py'
```

Both run in DF Muse CI beside the language-candidate gate. The gate
builds a pack for every locale and probes every guard; it fails if a
pack ever arrives pre-filled or claims a review happened.

## Highest-priority pack (periodic-review items)

`priority_pack.py` re-extracts every item behind the periodic
localization review counts (2026-12-31: 719 identical-to-English + 308
UNKNOWN) into one ranked pack per locale (81/81, CSV+JSON), each row
with a specific accept/replace/reject/note question. Shipped-content
clean-filter flags rank first, then sentence-like identical-to-English,
then short labels; non-live hand items go to a separate owner file, not
to a reviewer. It contacts nobody; sending is the owner's later call.

```bash
python3 tool/native_review/priority_pack.py \
    --content-dir <content-v2 checkout> --out <dir> \
    --base-label <commit> --expect-periodic
```

## Limits, stated plainly

- Guards prove form, not correctness. A fluent but wrong replacement
  passes; only the speaker's judgement and a second reader catch that.
- The clean-content list is a backstop of explicit terms, not a meaning
  review. Borderline cases stay an owner decision.
- UI strings are covered from ARB. Word/sentence content enters through
  the doubtful file today; a content export can reuse the same item
  shape (`kind`, `key`, `source_en`, `current`) when packs are rebuilt.
- Until decisions are imported for a locale, its naturalness is
  UNKNOWN and coverage says so. No pack, probe or synthetic test in
  this folder is a native review.
