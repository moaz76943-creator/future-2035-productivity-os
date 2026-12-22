# Schema v1 — mk mistakes / phrases / prepositions (awaiting Amal approval)

Same muse-agent3 schema v1 and sq/bs counts (mistakes 50, phrases 60,
prepositions 40), awaiting Amal's approval; not claimed to be her schema.
No approved shared schema exists (PR #630 agent1 states
SCHEMA_UNKNOWN_PENDING_AMAL), so group consistency is kept.

Delta for mk: Macedonian nouns have no case declension, so the
`governed_case` field is "none" on every preposition record instead of a
case name. Pronouns keep case forms, but prepositions do not govern a
nominal case ending. Field names use the _mk suffix.

Common fields (every record): `id` sequential unique (MK-MIS/MK-PHR/
MK-PREP), `section`, `lang` = "mk", `script` = "Cyrl", `register`
(neutral/formal/informal), `ar_meaning`, `en_meaning`, `example_mk`
(original), `example_ar`, `note_ar`, `native_reviewed` = false,
`proprietary_safe` = true, `source` = "original_authored_v1".
- mistakes adds: `wrong_mk`, `correct_mk`, `error_type`.
- phrases adds: `phrase_mk`, `category`.
- prepositions adds: `preposition_mk`, `governed_case` = "none".

Arabic fields contain Arabic script only. Macedonian fields contain
Macedonian Cyrillic only (no Arabic, no Latin, no IPA/romanization).
Frequency is editorial judgement, not a corpus statistic.
