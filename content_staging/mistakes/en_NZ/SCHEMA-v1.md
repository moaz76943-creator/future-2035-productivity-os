# Schema v1 — en_NZ mistakes / phrases / prepositions (awaiting Amal approval)

Same muse-agent3 schema v1 and prior counts (mistakes 50, phrases 60,
prepositions 40), awaiting Amal's approval; not claimed to be her
schema. No approved shared schema exists (agent1 states
SCHEMA_UNKNOWN_PENDING_AMAL), so group consistency is kept.

Delta for en_NZ: New Zealand English, Latin script (Latn), fifth
English variant produced here. English-variant rule: a shared core plus
a documented delta per variant, never an invented difference. Shared
core reused from en_GB/en_US/en_CA/en_AU: mistakes 26-50 (core
grammar), general phrases, and the preposition set, with New Zealand
spelling and places in examples. New Zealand delta on top: mistakes
1-25 (spelling colour/favourite/centre/organise/travelled/grey;
programme for an event schedule but program for computing, unlike
Australia; vocabulary mum, holiday, jandals not thongs, dairy for the
small corner shop, bach, tramping, capsicum, kūmara with its macron,
chilly bin, togs, gumboots, lift, footpath; have got, at the weekend,
present perfect with yet, in hospital without the article, licence
noun and practise verb), New Zealand phrases (how is it going, thanks
heaps, no worries, return ticket, keep left, queue, changing rooms,
chemist, rug up, fortnight, bring a plate, and the informal she'll be
right, yeah nah and sweet as with register limits), and preposition
notes (at the weekend, in hospital, towards). This is not a copy of
the Australian delta: thongs, ute, arvo, servo, brekky, esky and footy
are Australian forms taught only as the wrong form or not at all.
Later variants (en_IE, en_ZA) reuse the shared core and replace this
delta with their own documented one; they are not produced yet, so
their exact overlap is UNKNOWN.

Fields: id (ENNZ-MIS/PHR/PREP-NNN), section, lang=en_NZ, script=Latn,
register (neutral/formal/informal), ar_meaning, en_meaning,
example_en_nz, example_ar, note_ar, native_reviewed=false,
proprietary_safe=true, source=original_authored_v1. Mistakes add
wrong_en_nz, correct_en_nz, error_type (nz_* delta, core_* shared).
Phrases add phrase_en_nz, category. Prepositions add
preposition_en_nz and governed_case carrying construction type
(preposition_simple / preposition_compound) because English governs no
nominal case; the delta is declared, not an invented case.

Macrons in Māori loanwords (kūmara) are standard New Zealand written
spelling, documented in the record note; they are not IPA or
romanisation. QA allows ā ē ī ō ū in English fields and nothing else
beyond plain English letters.

Non-New Zealand spellings/vocabulary appear only in wrong_en_nz, where
they are the error taught; QA bans a documented intruder list from
every other English field, with a negative test and New Zealand
innocent forms.
