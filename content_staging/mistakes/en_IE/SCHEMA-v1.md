# Schema v1 — en_IE mistakes / phrases / prepositions (awaiting Amal approval)

Same muse-agent3 schema v1 and prior counts (mistakes 50, phrases 60,
prepositions 40), awaiting Amal's approval; not claimed to be her
schema. No approved shared schema exists (agent1 states
SCHEMA_UNKNOWN_PENDING_AMAL), so group consistency is kept.

Delta for en_IE: Irish English, Latin script (Latn), sixth English
variant produced here. English-variant rule: a shared core plus a
documented delta per variant, never an invented difference. Shared
core reused from en_GB/en_US/en_CA/en_AU/en_NZ: mistakes 26-50 (core
grammar), general phrases, and the preposition set, with Irish
spelling and places in examples. Irish delta on top: mistakes 1-25
(spelling colour/favourite/centre/organise/travelled/grey; programme
for an event schedule but program for computing; vocabulary mam,
holiday, press for the household cupboard, hot press, grand meaning
fine, messages meaning shopping, bold meaning naughty of a child,
jumper, trousers, lift, footpath; after + gerund for recent
completion with the standard present perfect also correct; ye as
informal plural you; have got, at the weekend, present perfect with
yet, in hospital without the article, licence noun and practise
verb), Irish phrases (how are you keeping, thanks a million, no
bother, return ticket, keep left, queue, changing rooms, chemist,
wrap up warm, fortnight, mind yourself, and the informal it will be
grand, fair play to you and grand thanks with register limits), and
preposition notes (at the weekend, in hospital, towards). Later
variant en_ZA reuses the shared core and replaces this delta with its
own documented one; it is not produced yet, so its exact overlap is
UNKNOWN.

Fields: id (ENIE-MIS/PHR/PREP-NNN), section, lang=en_IE, script=Latn,
register (neutral/formal/informal), ar_meaning, en_meaning,
example_en_ie, example_ar, note_ar, native_reviewed=false,
proprietary_safe=true, source=original_authored_v1. Mistakes add
wrong_en_ie, correct_en_ie, error_type (ie_* delta, core_* shared).
Phrases add phrase_en_ie, category. Prepositions add
preposition_en_ie and governed_case carrying construction type
(preposition_simple / preposition_compound) because English governs no
nominal case; the delta is declared, not an invented case.

Non-Irish spellings/vocabulary appear only in wrong_en_ie, where they
are the error taught; QA bans a documented intruder list from every
other English field, with a negative test and Irish innocent forms.
