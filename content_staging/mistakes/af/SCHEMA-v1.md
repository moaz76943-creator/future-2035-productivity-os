# Schema v1 — af mistakes / phrases / prepositions (awaiting Amal approval)

Same muse-agent3 schema v1 and sq/bs/mk/be/is/eu/gl/sw counts
(mistakes 50, phrases 60, prepositions 40), awaiting Amal's
approval; not claimed to be her schema. No approved shared schema
exists (agent1 states SCHEMA_UNKNOWN_PENDING_AMAL), so group
consistency is kept.

Delta for af: Afrikaans (standard), Latin script (Latn). Afrikaans
is not Dutch. Verbs do not conjugate for person (ek/jy/hy/sy/ons/
julle/hulle praat); common irregular present forms are is/was,
het, sal/sou, kan/kon, wil/wou, moet/moes, mag and weet. Negation
is double (nie ... nie), the second nie closing the clause; nog
nie = not yet. Main clauses are verb-second, so a fronted adverbial
inverts subject and verb (Vandag werk ek; Môre gaan ek skool toe);
subordinate clauses (dat, omdat, wat) are verb-final. Perfect het
+ ge-participle clause-finally (gelees, geskryf); be-/ge-/er-/her-/
ont-/ver- verbs take no ge- (begin, verkoop). Separable verbs split
in main clauses (ek staan vroeg op; ek maak die deur toe) and take
ge- inside the participle (opgestaan). Modals and sal send the
infinitive to the end (ek kan Afrikaans praat; ek sal môre werk);
om ... te + infinitive (om Afrikaans te praat); progressive besig
om te / aan die + infinitive. Hunger, thirst and tiredness take is,
not het (ek is honger). Articles die (definite, invariant) and 'n
(indefinite). Attributive adjectives often take -e, with changed
forms goed/goeie, oud/ou, nuut/nuwe, hoog/hoë, laag/lae, lank/lang,
jonk/jong; comparison -er ... as, superlative die -ste; meer for
more with nouns. Plurals -e/-s (boeke, tafels, kinders, mense);
diminutives -ie/-tjie/-pie/-kie (boekie, huisie, boompie).
Possession: se after a name (Jan se boek), my/jou/sy/haar/ons/
julle/hulle before a noun; object pronouns my/jou/hom/haar/ons/
julle/hulle; reflexives myself/jouself/homself/haarself; formal
you u. Verb-governed prepositions: hou van, wag vir, kyk na,
luister na, dink aan, gee aan (a person) versus gaan na (a place).

Preposition delta: Afrikaans governs no nominal case, so
`governed_case` carries the construction type
(preposition_simple / preposition_compound), declared here rather
than inventing case government. Field names use the _af suffix.

Common fields (every record): `id` sequential unique (AF-MIS/AF-PHR/
AF-PREP), `section`, `lang` = "af", `script` = "Latn", `register`
(neutral/formal/informal), `ar_meaning`, `en_meaning`, `example_af`
(original), `example_ar`, `note_ar`, `native_reviewed` = false,
`proprietary_safe` = true, `source` = "original_authored_v1".
- mistakes adds: `wrong_af`, `correct_af`, `error_type`.
- phrases adds: `phrase_af`, `category`.
- prepositions adds: `preposition_af`, `governed_case` (construction).

Arabic fields contain Arabic script only. Afrikaans fields contain
standard Afrikaans letters only (a-z plus ê ë î ô û ä ö ü é è and
their capitals; no Arabic, no IPA/romanization — Afrikaans is
natively written in Latin script). Frequency is editorial
judgement, not a corpus statistic.
