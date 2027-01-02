# Schema v1 — tg-TJ mistakes / phrases / prepositions (awaiting Amal approval)

Same muse-agent3 schema v1 and counts (mistakes 50, phrases 60,
prepositions 40), awaiting Amal's approval; not claimed to be her schema.
No approved shared schema exists (PR #630 agent1 states
SCHEMA_UNKNOWN_PENDING_AMAL), so group consistency is kept.

Delta for tg-TJ: standard Tajik Cyrillic of Tajikistan only, incl.
ғ/ӣ/қ/ӯ/ҳ/ҷ and ъ; no Persian Arabic script, no romanization, no
Russian ы/щ. Tajik has no nominal case; `governed_case` carries the
construction type (preposition_simple / preposition_compound /
izafa_postposition). Field names use the _tg suffix.

Common fields (every record): `id` sequential unique (TGTJ-MIS/
TGTJ-PHR/TGTJ-PREP), `section`, `lang` = "tg-TJ", `script` = "Cyrl",
`register` (neutral/formal/informal), `ar_meaning`, `en_meaning`,
`example_tg` (original), `example_ar`, `note_ar`,
`native_reviewed` = false, `proprietary_safe` = true,
`source` = "original_authored_v1".
- mistakes adds: `wrong_tg`, `correct_tg`, `error_type`.
- phrases adds: `phrase_tg`, `category`.
- prepositions adds: `preposition_tg`, `governed_case`.

Arabic fields contain Arabic script only. Tajik fields contain standard
Tajik Cyrillic only (no Arabic, no Latin, no IPA/romanization).
wrong_tg quotes the error. Frequency is editorial judgement, not a
corpus statistic.
