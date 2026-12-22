# Schema v1 — nn mistakes / phrases / prepositions (awaiting Amal approval)

Same muse-agent3 schema v1 and earlier counts (mistakes 50, phrases 60,
prepositions 40), awaiting Amal's approval; not claimed to be her schema.
No approved shared schema exists (agent1 states
SCHEMA_UNKNOWN_PENDING_AMAL), so group consistency is kept.

Delta for nn: standard Norwegian Nynorsk, Latin script (Latn) with
æ/ø/å, not Bokmaal (eg/ikkje/kva/kvar/kvifor/korleis, skule, morgon,
veke, pengar, heim, vatn, mjølk, kaffi, sjølv, saman). Infinitive endings -a and -e are both standard options;
the writer must stay consistent, and this delivery uses the -a forms
(å lesa, å skriva, å vera, å gjera) throughout. Three genders
(masculine ein, feminine ei, neuter eit) with documented variation:
some nouns allow feminine or masculine treatment in the standard, and
this delivery uses the feminine forms where the card notes them.
Norwegian nouns have no case government, so `governed_case` carries the
construction type (`preposition_simple` / `preposition_compound`), not
an invented case. Field names use the _nn suffix.

Common fields (every record): `id` sequential unique (NN-MIS/NN-PHR/
NN-PREP), `section`, `lang` = "nn", `script` = "Latn", `register`
(neutral/formal/informal), `ar_meaning`, `en_meaning`, `example_nn`
(original), `example_ar`, `note_ar`, `native_reviewed` = false,
`proprietary_safe` = true, `source` = "original_authored_v1".
- mistakes adds: `wrong_nn`, `correct_nn`, `error_type`.
- phrases adds: `phrase_nn`, `category`.
- prepositions adds: `preposition_nn`, `governed_case`.

Arabic fields contain Arabic script only. Nynorsk fields contain
standard Nynorsk letters only (incl. æ/ø/å; no Arabic, no
IPA/romanization). Bokmaal intruder forms may appear only in
`wrong_nn`, where they are the taught error. Frequency is editorial
judgement, not a corpus statistic.
