# Schema v1 — gl mistakes / phrases / prepositions (awaiting Amal approval)

Same muse-agent3 schema v1 and sq/bs/mk/be/is/eu counts (mistakes 50,
phrases 60, prepositions 40), awaiting Amal's approval; not claimed to
be her schema. No approved shared schema exists (agent1 states
SCHEMA_UNKNOWN_PENDING_AMAL), so group consistency is kept.

Delta for gl: Galician (Galego), standard norm, Latin script (Latn),
not Portuguese and not Spanish. Articles o/a/os/as contract with
prepositions (ao/aos, á/ás, do/da/dos/das, no/na/nos/nas, polo/pola,
co/coa, nun/nunha). Clitics follow the verb in affirmative main
clauses (chámome, díxome, gustaríame), precede it under negation and
after question words (non o sei, como te chamas), and attach to
infinitives with form change (velo). Ser: son/es/é/somos/sodes/son.
Ter: teño/tes/ten/temos/tedes/teñen. Galician prepositions govern no
nominal case, so `governed_case` carries the construction type
(preposition_simple or preposition_compound), declared here rather
than inventing case government. Field names use the _gl suffix.

Common fields (every record): `id` sequential unique (GL-MIS/GL-PHR/
GL-PREP), `section`, `lang` = "gl", `script` = "Latn", `register`
(neutral/formal/informal), `ar_meaning`, `en_meaning`, `example_gl`
(original), `example_ar`, `note_ar`, `native_reviewed` = false,
`proprietary_safe` = true, `source` = "original_authored_v1".
- mistakes adds: `wrong_gl`, `correct_gl`, `error_type`.
- phrases adds: `phrase_gl`, `category`.
- prepositions adds: `preposition_gl`, `governed_case` (construction).

Arabic fields contain Arabic script only. Galician fields contain
standard Galician letters only (a-z, á é í ó ú ü ñ; no Arabic, no
IPA/romanization). Frequency is editorial judgement, not a corpus
statistic.
