# Schema v1 — be mistakes / phrases / prepositions (awaiting Amal approval)

Same muse-agent3 schema v1 and sq/bs/mk counts (mistakes 50, phrases 60,
prepositions 40), awaiting Amal's approval; not claimed to be her schema.
No approved shared schema exists (PR #630 agent1 states
SCHEMA_UNKNOWN_PENDING_AMAL), so group consistency is kept.

Delta for be: standard (narkamauka) Cyrillic only. Tarashkevitsa
orthography (incl. the letter ґ) and the Latin alphabet are not covered.
Belarusian nouns decline for six cases, so `governed_case` carries the
real governed case (genitive/dative/accusative/instrumental/locative).
Field names use the _be suffix.

Common fields (every record): `id` sequential unique (BE-MIS/BE-PHR/
BE-PREP), `section`, `lang` = "be", `script` = "Cyrl", `register`
(neutral/formal/informal), `ar_meaning`, `en_meaning`, `example_be`
(original), `example_ar`, `note_ar`, `native_reviewed` = false,
`proprietary_safe` = true, `source` = "original_authored_v1".
- mistakes adds: `wrong_be`, `correct_be`, `error_type`.
- phrases adds: `phrase_be`, `category`.
- prepositions adds: `preposition_be`, `governed_case`.

Arabic fields contain Arabic script only. Belarusian fields contain
standard Belarusian Cyrillic only (incl. ў/і/ё; no Russian и/щ/ъ, no
ґ, no Arabic, no Latin, no IPA/romanization). wrong_be quotes the
error and may carry neighbouring Cyrillic letters.
Frequency is editorial judgement, not a corpus statistic.
