# ERRORS — word_families ar/en WF0201-WF0400 (accumulated)

Each card: section/language, description, literal evidence, class,
permanent fix applied and its measured effect, Amal verdict column.

## WF-ERR-001 — Root substitution (remind → structure)
- Section/lang: word_families / ar-en, record WF0359.
- Description: assigned root `remind` yields only two standard members
  (remind/reminder); a third would be an -ing inflection or archaic form.
- Evidence: authoring check, part 4.
- Class: coverage/derivation.
- Fix: substituted reserve root `structure` (verb/noun/structural/
  structured/structurally), documented in REPORT.md. Effect: family keeps
  5 real members; no invented form.
- Amal verdict: (pending)

## WF-ERR-002 — Conversion members flagged as duplicates; tag format
- Section/lang: word_families / ar-en, 34 records + 4 records.
- Description: first QA run reported 39 errors: same form with different
  POS (e.g. `challenge` verb/noun) counted as duplicate members; tags
  `daily-life` with hyphen; example with irregular past `forgave` missed
  by 5-char stem check.
- Evidence: QA output 2026-12-17 (39 errors), records WF0213/WF0214/
  WF0222/WF0249 (tags), WF0302 (stem), 34 conversion records.
- Class: QA rule too strict / tag convention.
- Fix: QA now rejects duplicate (form, pos) pairs only and documents
  conversion in SCHEMA.md; tags normalized to `daily_life` in source
  part 1; example stem check uses 4 chars. Effect: QA 39 → 0 errors
  without weakening banned-root filter (negative test still 37/37).
- Amal verdict: (pending)

## WF-ERR-003 — Dual-Pass semantic errors (independent review, 200/200)
- Section/lang: word_families / ar-en.
- Description: independent reviewer found 8 records with confirmed errors
  (192/200 clean): Arabic equivalent with wrong part of speech copied
  from the root (WF0258 challenge verb = «تحدي», WF0290 estimate noun =
  «يقدّر», WF0297 finance noun = «يموّل»); misleading equivalent
  (WF0276 demonstrative = «توضيحي»); sense drift inside family (WF0336
  order «يطلب» vs orderly/disorder from «نظام»); invented gloss
  (WF0346 raiser); identical spelling for agent/patient (WF0384
  signer/signed both «موقّع»); narrowed meaning (WF0386 solver =
  «أداة حلّ»). Coordinator spot-check additionally caught WF0283
  direct (adjective) = «يوجّه» instead of «مباشر».
- Evidence: reviewer report 2026-12-17; literal values above.
- Class: semantic accuracy.
- Fix: all corrected in source_parts (not in output), plus 6 reviewer
  improvement notes applied (requisite→required, examination «فحص؛
  امتحان», believe «يعتقد؛ يصدّق», generation «جيل؛ توليد»,
  identification «تحديد؛ إثبات الهوية», reoccur→recur); WF0346 raiser
  replaced by raised (adjective) to keep ≥3 members; WF0336 gained
  order (noun, «نظام») member and dual root gloss. Rebuilt, QA 0 errors.
- Amal verdict: (pending)

## WF-ERR-004 — Tanwin-on-alif ordering in authoring
- Section/lang: word_families / ar-en, parts 1 and 3.
- Description: 24 instances (14 + 10) of tanwin written before the alif
  during authoring.
- Evidence: authors' second-pass checks; QA rule `\u064b\u0627` now
  guards the whole batch.
- Class: Arabic orthography.
- Fix: corrected in source parts before delivery; QA enforces ordering
  on all 200 records (0 hits in final data).
- Amal verdict: (pending)
