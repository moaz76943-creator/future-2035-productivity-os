# Schema v1 — es_419 mistakes / phrases / prepositions (awaiting Amal approval)

Same muse-agent3 schema v1 and sq/bs/mk/be/is/eu/gl/sw/af/id/en_GB
counts (mistakes 50, phrases 60, prepositions 40), awaiting Amal's
approval; not claimed to be her schema. No approved shared schema
exists (agent1 states SCHEMA_UNKNOWN_PENDING_AMAL), so group
consistency is kept.

Delta for es_419: Latin American Spanish, Latin script (Latn).
ustedes is the only second-person plural in correct forms, examples
and phrases; vosotros forms (vosotros, tenéis, queréis, podéis) and
Spain vocabulary (coche, ordenador, móvil, zumo, patata) appear only
inside wrong_es_419 where they are the taught error, and QA checks
that mechanically with an intruder-form list. Latin American
vocabulary: carro, computadora, celular, jugo, papa, manejar,
boleto, departamento for a flat in many countries (regional
variation documented: the word is not uniform across the region),
qué plus noun for exclamation. In everyday speech the pretérito
dominates for a recent finished event (ya comí); the perfecto is
understood and is not an error in Spanish as a whole, so that record
is a preference record and says so. Seseo and yeísmo are documented
spoken features in the language card, with no IPA and no written
pronunciation. Contractions al and del. No voseo in the content
(documented in the card as not covered). Register: usted formal,
tú informal. The greeting/farewell forms with a religious root and
the luck wish are excluded by design under the filter; hasta luego
is used instead. Preposition delta: Spanish governs no nominal
case, so `governed_case` carries the construction type
(preposition_simple / preposition_compound), declared here rather
than inventing case government. Field names use the _es_419 suffix.

Common fields (every record): `id` sequential unique
(ES419-MIS/ES419-PHR/ES419-PREP), `section`, `lang` = "es_419",
`script` = "Latn", `register` (neutral/formal/informal),
`ar_meaning`, `en_meaning`, `example_es_419` (original),
`example_ar`, `note_ar`, `native_reviewed` = false,
`proprietary_safe` = true, `source` = "original_authored_v1".
- mistakes adds: `wrong_es_419`, `correct_es_419`, `error_type`.
- phrases adds: `phrase_es_419`, `category`.
- prepositions adds: `preposition_es_419`, `governed_case` (construction).

Arabic fields contain Arabic script only. Spanish fields contain
standard Spanish letters only (a-z, áéíóúüñ, ¡¿; no Arabic, no IPA).
Frequency is editorial judgement, not a corpus statistic.
