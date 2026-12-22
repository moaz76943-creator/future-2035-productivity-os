# Schema v1 — en_GB mistakes / phrases / prepositions (awaiting Amal approval)

Same muse-agent3 schema v1 and sq/bs/mk/be/is/eu/gl/sw/af/id counts
(mistakes 50, phrases 60, prepositions 40), awaiting Amal's
approval; not claimed to be her schema. No approved shared schema
exists (agent1 states SCHEMA_UNKNOWN_PENDING_AMAL), so group
consistency is kept.

Delta for en_GB: British English, Latin script (Latn), first English
variant produced here. English-variant rule: a shared core plus a
documented delta per variant, never an invented difference. Shared
core in this delivery: mistakes 26-50 (core grammar: agree, third
person negative, past participle, comparatives, did plus base form,
bored/boring, for/since, look forward to, discuss, married to,
depend on, good at, arrive in, uncountables, irregular plurals,
modals, suggest, past simple with yesterday, first conditional,
despite, between you and me, fewer, lend/borrow), general phrases,
and the preposition set. British delta on top: mistakes 1-25
(spelling -our favourite/colour, -ise organise, -re centre, doubled
l travelled, grey; vocabulary mum, holiday, flat, lift, pavement,
football, maths, trousers, bill; have got not gotten; at the
weekend; present perfect with yet and just; shall for offers;
collective nouns with plural verbs for members; in hospital and
at school without the article; cheque; licence noun against
practise verb), British phrases (how do you do, ta, after you,
return ticket, single or return, queue, chemist's, high street,
pouring with rain, a bit chilly, wrap up warm, fortnight, gone
six, half past, fancy, fair enough, brilliant), and preposition
notes (at the weekend, in hospital, towards with final s).
Later variants (en_US, en_CA, en_AU, en_NZ, en_IE, en_ZA) reuse the
shared core and replace this delta with their own documented one;
they are not produced yet, so their exact overlap is UNKNOWN.
Variant-preference records (yet/just, collective plural) teach the
British standard form and say in the note that the American form is
understood; they are not claimed to be ungrammatical English.
American spellings appear only in the wrong field of mistakes, where
they are the error taught; QA bans a documented American-spelling
list from correct/example/phrase/preposition/gloss fields.
Preposition delta: English governs no nominal case, so
`governed_case` carries the construction type
(preposition_simple / preposition_compound), declared here rather
than inventing case government. Field names use the _en_gb suffix.
Expressions with a transparent banned root are excluded by design
and documented in ERRORS.md.

Common fields (every record): `id` sequential unique
(ENGB-MIS/ENGB-PHR/ENGB-PREP), `section`, `lang` = "en_GB",
`script` = "Latn", `register` (neutral/formal/informal),
`ar_meaning`, `en_meaning`, `example_en_gb` (original), `example_ar`,
`note_ar`, `native_reviewed` = false, `proprietary_safe` = true,
`source` = "original_authored_v1".
- mistakes adds: `wrong_en_gb`, `correct_en_gb`, `error_type`
  (gb_* for the British delta, core_* for the shared core).
- phrases adds: `phrase_en_gb`, `category`.
- prepositions adds: `preposition_en_gb`, `governed_case`
  (construction).

Arabic fields contain Arabic script only. English fields contain
standard British English letters only (a-z, no Arabic, no IPA).
Frequency is editorial judgement, not a corpus statistic.
