# Schema v1 \u2014 en_ZA mistakes / phrases / prepositions (awaiting Amal approval)

Same muse-agent3 schema v1 and prior counts (mistakes 50, phrases 60,
prepositions 40), awaiting Amal's approval; not claimed to be her
schema. No approved shared schema exists (agent1 states
SCHEMA_UNKNOWN_PENDING_AMAL), so group consistency is kept.

Delta for en_ZA: South African English, Latin script (Latn), seventh
English variant produced here. English-variant rule: a shared core plus
a documented delta per variant, never an invented difference. Shared
core reused from en_GB/en_US/en_CA/en_AU/en_NZ/en_IE: mistakes 26-50
(core grammar), general phrases, and the preposition set, with South
African spelling and places in examples. South African delta on top:
mistakes 1-25 (spelling colour/favourite/centre/organise/travelled/
grey; programme for an event schedule but program for computing;
vocabulary robot, bakkie, takkies, braai with its ethical caution,
slap chips, holiday, lift, pavement, jersey, cool drink, traffic
circle, matric; just now meaning soon and now now meaning in a few
moments; informal howzit, lekker and eish with register limits;
licence noun and practise verb), South African phrases (howzit, sharp
thanks, return ticket, keep left, turn left at the robot, pharmacy,
dress warmly, see you just now, that is lekker, well done, fortnight),
and preposition notes (at the weekend, in hospital, towards). Later
languages nn, pa-Arab-PK, tg-TJ and ceb are not English variants.

Fields: id (ENZA-MIS/PHR/PREP-NNN), section, lang=en_ZA, script=Latn,
register (neutral/formal/informal), ar_meaning, en_meaning,
example_en_za, example_ar, note_ar, native_reviewed=false,
proprietary_safe=true, source=original_authored_v1. Mistakes add
wrong_en_za, correct_en_za, error_type (za_* delta, core_* shared).
Phrases add phrase_en_za, category. Prepositions add
preposition_en_za and governed_case carrying construction type
(preposition_simple / preposition_compound) because English governs no
nominal case; the delta is declared, not an invented case.

Non-South-African spellings/vocabulary appear only in wrong_en_za,
where they are the error taught; QA bans a documented intruder list
from every other English field, with a negative test and South African
innocent forms.
