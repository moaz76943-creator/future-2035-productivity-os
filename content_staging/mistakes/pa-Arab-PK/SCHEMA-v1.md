# Schema v1 — pa-Arab-PK mistakes / phrases / prepositions (awaiting Amal approval)

Same muse-agent3 schema v1 and earlier counts (mistakes 50, phrases 60,
prepositions 40), awaiting Amal's approval; not claimed to be her schema.
No approved shared schema exists, so group consistency is kept. No paid
model, tool, or service was used.

Delta for pa-Arab-PK: Punjabi of Pakistan in Shahmukhi script only
(Arab), not Gurmukhi (pa) and not Urdu. Shahmukhi-specific letters are
used where standard (the retroflex nasal in words for water/food/own,
the retroflex flap, aspirate digraphs, final nasalisation, and the
oblique plural). Core Punjabi forms are kept distinct from Urdu:
copula and past-copula sets, pronouns and possessives, question words,
habitual/progressive/future verb forms, everyday vocabulary, and
postpositions governing the oblique case (masculine nouns in -a shift
before a postposition; plural oblique differs from Urdu). Field names
use the _pa suffix; `governed_case` carries
`postposition_simple` / `postposition_compound`, since Punjabi
postpositions follow an oblique noun rather than governing a Latin-style
case ending on the postposition itself.

Common fields (every record): `id` sequential unique
(PAPK-MIS/PAPK-PHR/PAPK-PREP), `section`, `lang` = "pa-Arab-PK",
`script` = "Arab", `register` (neutral/formal/informal), `ar_meaning`,
`en_meaning`, `example_pa` (original), `example_ar`, `note_ar`,
`native_reviewed` = false, `proprietary_safe` = true,
`source` = "original_authored_v1".
- mistakes adds: `wrong_pa`, `correct_pa`, `error_type`.
- phrases adds: `phrase_pa`, `category`.
- prepositions adds: `preposition_pa`, `governed_case`.

Arabic fields contain Arabic script only (no Shahmukhi-only letters).
Punjabi fields contain Shahmukhi Arabic-script letters only (no Latin,
no Gurmukhi, no IPA/romanization). Urdu intruder forms may appear only
in `wrong_pa`, where they are the taught error. Frequency is editorial
judgement, not a corpus statistic.
