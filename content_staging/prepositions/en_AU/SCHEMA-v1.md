# Schema v1 — en_AU mistakes / phrases / prepositions (awaiting Amal approval)

Same muse-agent3 schema v1 and prior counts (mistakes 50, phrases 60,
prepositions 40), awaiting Amal's approval; not claimed to be her
schema. No approved shared schema exists (agent1 states
SCHEMA_UNKNOWN_PENDING_AMAL), so group consistency is kept.

Delta for en_AU: Australian English, Latin script (Latn), fourth
English variant produced here. English-variant rule: a shared core plus
a documented delta per variant, never an invented difference. Shared
core reused from en_GB/en_US/en_CA: mistakes 26-50 (core grammar),
general phrases, and the preposition set, with Australian spelling and
places in examples. Australian delta on top: mistakes 1-25 (spelling
colour/favourite/centre/organise/travelled/grey with program for
computing and schedules; vocabulary mum, holiday, unit bounded as a
preference, lift, footpath, ute, thongs in the Australian footwear
sense with a context caution; informal arvo, servo and brekky taught
with register limits, footy bounded because the code varies by state;
have got, at the weekend, present perfect with yet, at school,
collective nouns usually singular for the group as a unit, in hospital
without the article, licence noun and practise verb), Australian
phrases (how are you going, thanks heaps, no worries, return ticket,
keep left, queue, change rooms, chemist, rug up, fortnight), and
preposition notes (at the weekend, in hospital, towards). Later
variants (en_NZ, en_IE, en_ZA) reuse the shared core and replace this
delta with their own documented one; they are not produced yet, so
their exact overlap is UNKNOWN.

Fields: id (ENAU-MIS/PHR/PREP-NNN), section, lang=en_AU, script=Latn,
register (neutral/formal/informal), ar_meaning, en_meaning,
example_en_au, example_ar, note_ar, native_reviewed=false,
proprietary_safe=true, source=original_authored_v1. Mistakes add
wrong_en_au, correct_en_au, error_type (au_* delta, core_* shared).
Phrases add phrase_en_au, category. Prepositions add
preposition_en_au and governed_case carrying construction type
(preposition_simple / preposition_compound) because English governs no
nominal case; the delta is declared, not an invented case.

Non-Australian spellings/vocabulary appear only in wrong_en_au, where
they are the error taught; QA bans a documented intruder list from
every other English field, with a negative test and Australian
innocent forms.
