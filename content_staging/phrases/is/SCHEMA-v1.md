# Schema v1 — is mistakes / phrases / prepositions (awaiting Amal approval)

Same muse-agent3 schema v1 and sq/bs/mk/be counts (mistakes 50,
phrases 60, prepositions 40), awaiting Amal's approval; not claimed to
be her schema. No approved shared schema exists (agent1 states
SCHEMA_UNKNOWN_PENDING_AMAL), so group consistency is kept.

Delta for is: standard Icelandic, Latin script (Latn) with þ/ð/æ/ö and
acute vowels á/é/í/ó/ú/ý. No c/q/w/z in native words. Nouns decline for
four cases (nominative/accusative/dative/genitive), so `governed_case`
carries the real governed case; `accusative_or_dative` marks the
motion (accusative) vs location (dative) distinction. Field names use
the _is suffix.

Common fields (every record): `id` sequential unique (IS-MIS/IS-PHR/
IS-PREP), `section`, `lang` = "is", `script` = "Latn", `register`
(neutral/formal/informal), `ar_meaning`, `en_meaning`, `example_is`
(original), `example_ar`, `note_ar`, `native_reviewed` = false,
`proprietary_safe` = true, `source` = "original_authored_v1".
- mistakes adds: `wrong_is`, `correct_is`, `error_type`.
- phrases adds: `phrase_is`, `category`.
- prepositions adds: `preposition_is`, `governed_case`.

Arabic fields contain Arabic script only. Icelandic fields contain
standard Icelandic letters only (incl. þ/ð/æ/ö and acute vowels; no
Arabic, no IPA/romanization; ð is an Icelandic letter, not IPA here).
Frequency is editorial judgement, not a corpus statistic.
