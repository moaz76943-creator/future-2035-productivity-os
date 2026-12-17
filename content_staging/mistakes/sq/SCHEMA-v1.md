# Schema v1 — sq mistakes / phrases / prepositions (awaiting Amal approval)

No schema or `content_staging/` existed in `claude-dev` when checked, so this
explicit v1 schema was defined by muse-agent3 for this delivery. It is **not**
claimed to be Amal's schema; it awaits her independent approval.

Common fields (every record): `id` (SQ-MIS-001 / SQ-PHR-001 / SQ-PREP-001,
sequential, unique), `section`, `lang` = "sq", `script` = "Latn",
`register` (neutral/formal/informal), `ar_meaning`, `en_meaning`,
`example_sq` (original), `example_ar`, `note_ar`,
`native_reviewed` = false, `proprietary_safe` = true,
`source` = "original_authored_v1".

- mistakes adds: `wrong_sq`, `correct_sq`, `error_type`.
- phrases adds: `phrase_sq`, `category`.
- prepositions adds: `preposition_sq`, `governed_case`
  (nominative / accusative / ablative as used with the cited form).

Arabic fields contain Arabic script only (no Latin target letters).
Albanian fields contain Albanian Latin script only (no Arabic, no IPA).
English fields contain no Arabic. Counts: mistakes 50, phrases 60,
prepositions 40. Frequency/commonness is an editorial judgement, not a
corpus statistic.
