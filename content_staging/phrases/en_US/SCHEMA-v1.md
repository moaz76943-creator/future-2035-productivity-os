# Schema v1 — en_US mistakes / phrases / prepositions (awaiting Amal approval)

Same muse-agent3 schema v1 and sq/bs/mk/be/is/eu/gl/sw/af/id/en_GB/
es_419/pt_PT/zh_Hant/fr_CA counts (mistakes 50, phrases 60,
prepositions 40), awaiting Amal's approval; not claimed to be her
schema. No approved shared schema exists (agent1 states
SCHEMA_UNKNOWN_PENDING_AMAL), so group consistency is kept.

Delta for en_US: American English, Latin script (Latn), second English
variant produced here. English-variant rule: a shared core plus a
documented delta per variant, never an invented difference. Shared core
reused from en_GB: mistakes 26-50 (core grammar: agree, third person
negative, past participle, comparatives, did plus base form,
bored/boring, for/since, look forward to, discuss, married to, depend
on, good at, arrive in, uncountables, irregular plurals, modals,
suggest, past simple with yesterday, first conditional, despite,
between you and me, fewer, lend/borrow), general phrases, and the
preposition set. American delta on top: mistakes 1-25 (spelling -or
favorite/color, -ize organize, -er center, single l traveled, gray;
vocabulary mom, vacation, apartment, elevator, sidewalk, soccer, math,
pants, check, fall; gotten; on the weekend; simple past with yet and
just in everyday speech; in the hospital with the article; license and
practice with no noun/verb spelling split; collective nouns usually
singular; different than; on the team), American phrases (thanks a
lot, round-trip ticket, one way or round trip, track, line for tickets,
pharmacy, pouring rain, bundle up, in two weeks, after six, six thirty,
should we, want to go for a walk, great job, fitting rooms, reserve a
table, around the corner, keep right, exit, watch your head), and
preposition notes (on the weekend, in the hospital, toward without
final s). Later variants (en_CA, en_AU, en_NZ, en_IE, en_ZA) reuse the
shared core and replace this delta with their own documented one; they
are not produced yet, so their exact overlap is UNKNOWN.
Variant-preference records (yet/just simple past, collective singular,
in the hospital, different than, on the team, on the weekend) teach the
American standard form and say in the note that the British form is
understood; they are not claimed to be ungrammatical English.
British spellings/vocabulary appear only in the wrong field of
mistakes, where they are the error taught; QA bans a documented
British-spelling list from correct/example/phrase/preposition/gloss
fields. Preposition delta: English governs no nominal case, so
`governed_case` carries the construction type
(preposition_simple / preposition_compound), declared here rather than
inventing case government. Field names use the _en_us suffix.
Expressions with a transparent banned root are excluded by design and
documented in ERRORS.md.

Common fields (every record): `id` sequential unique
(ENUS-MIS/ENUS-PHR/ENUS-PREP), `section`, `lang` = "en_US",
`script` = "Latn", `register` (neutral/formal/informal),
`ar_meaning`, `en_meaning`, `example_en_us` (original), `example_ar`,
`note_ar`, `native_reviewed` = false, `proprietary_safe` = true,
`source` = "original_authored_v1".
- mistakes adds: `wrong_en_us`, `correct_en_us`, `error_type`
  (us_* for the American delta, core_* for the shared core).
- phrases adds: `phrase_en_us`, `category`.
- prepositions adds: `preposition_en_us`, `governed_case`
  (construction).

Arabic fields contain Arabic script only. English fields contain
standard American English letters only (a-z, no Arabic, no IPA).
Frequency is editorial judgement, not a corpus statistic.
