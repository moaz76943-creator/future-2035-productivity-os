# Schema v1 — en_CA mistakes / phrases / prepositions (awaiting Amal approval)

Same muse-agent3 schema v1 and prior counts (mistakes 50, phrases 60,
prepositions 40), awaiting Amal's approval; not claimed to be her
schema. No approved shared schema exists (agent1 states
SCHEMA_UNKNOWN_PENDING_AMAL), so group consistency is kept.

Delta for en_CA: Canadian English, Latin script (Latn), third English
variant produced here. English-variant rule: a shared core plus a
documented delta per variant, never an invented difference. Shared core
reused from en_GB/en_US: mistakes 26-50 (core grammar), general phrases,
and the preposition set, with Canadian spelling in examples. Canadian
delta on top: mistakes 1-25 (mixed spelling colour/favourite/centre/
travelled/grey/cheque/licence noun beside organize/tire/practice;
vocabulary washroom, toque, runners, chesterfield bounded as older or
regional with couch also common, grade five, mom, vacation, apartment,
elevator, sidewalk, soccer, math, zed; in hospital and in university
without the article; tag eh for informal agreement, not overused),
Canadian phrases (sorry about that, washroom, bundle up, cottage, for
sure, bill, drugstore), and preposition notes (toward/towards both used,
below freezing). Later variants (en_AU, en_NZ, en_IE, en_ZA) reuse the
shared core and replace this delta with their own documented one; they
are not produced yet, so their exact overlap is UNKNOWN.

Fields: id (ENCA-MIS/PHR/PREP-NNN), section, lang=en_CA, script=Latn,
register (neutral/formal/informal), ar_meaning, en_meaning,
example_en_ca, example_ar, note_ar, native_reviewed=false,
proprietary_safe=true, source=original_authored_v1. Mistakes add
wrong_en_ca, correct_en_ca, error_type (ca_* delta, core_* shared).
Phrases add phrase_en_ca, category. Prepositions add preposition_en_ca
and governed_case carrying construction type (preposition_simple /
preposition_compound) because English governs no nominal case; the
delta is declared, not an invented case.

Non-Canadian spellings/vocabulary appear only in wrong_en_ca, where they
are the error taught; QA bans a documented intruder list from every
other English field, with a negative test and Canadian innocent forms.
