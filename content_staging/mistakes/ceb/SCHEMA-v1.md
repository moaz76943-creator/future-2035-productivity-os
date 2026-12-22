# Schema v1 — ceb mistakes / phrases / prepositions (awaiting Amal approval)

Same muse-agent3 schema v1 and the 50/60/40 counts of the previous
24 languages, awaiting Amal's approval; not claimed to be her
schema. No approved shared schema exists (agent1 states
SCHEMA_UNKNOWN_PENDING_AMAL), so group consistency is kept.

Delta for ceb: Cebuano (standard), Latin script (Latn). Cebuano is
not Tagalog: balay house, pagkaon food, kan-on cooked rice, bugas
uncooked rice, utanon vegetables, merkado market, eskwelahan
school, higala friend, igsoon sibling, lingkuranan chair, sinina
clothes, lamesa table, dalan road, kwarta money, babaye woman,
magtutudlo teacher, tinun-an student, karon now or today, ugma
tomorrow, gahapon yesterday, asa where, ngano why, kanus-a when,
giunsa how, tagpila how much; Tagalog po is not Cebuano, palihug
is please. Case markers: ang common topic, si personal topic, ni
personal genitive and agent, kang personal oblique, sa common
oblique, og indefinite object, ug and, mga plural. kami excludes
the listener, kita includes them; siya is gender-neutral. Negation:
dili future and non-past, wala past, ayaw prohibition, walay none.
Aspect, actor voice: mo- contemplated, mi- perfective, nag-
imperfective (mokaon, mikaon, nagkaon); mag- verbs take mag- and
nag- (magsulat, nagsulat). Object voice -on with gi- perfective
(kaonon, gikaon), locative -an (ablihan), instrumental i-
(isulat), causative pa- (gipakaon fed, against gikaon ate),
ability maka- (makabasa can read, against mabasa can be read),
accidental na- (nahulog fell). Linker nga, contracted -ng after
vowels (bag-ong libro); numbers take ka and drop mga (duha ka
libro). Demonstratives kini near speaker, kana near listener,
kadto far; diri here, diha there near listener, didto far there.
naa marks location, adunay or dunay existence. Particles follow
the predicate: na already, pa still or not yet, ra only, kaayo
very. Reciprocal -ay (nagtabangay), kaugalingon for oneself.
Preposition delta: Cebuano governs no nominal case, so
`governed_case` carries the construction type
(preposition_simple / preposition_compound), declared here rather
than inventing case government; most relators are sa-compounds
(8 simple, 32 compound in this delivery). Field names use the
_ceb suffix.

Common fields (every record): `id` sequential unique
(CEB-MIS/CEB-PHR/CEB-PREP), `section`, `lang` = "ceb", `script` =
"Latn", `register` (neutral/formal/informal), `ar_meaning`,
`en_meaning`, `example_ceb` (original), `example_ar`, `note_ar`,
`native_reviewed` = false, `proprietary_safe` = true, `source` =
"original_authored_v1".
- mistakes adds: `wrong_ceb`, `correct_ceb`, `error_type`.
- phrases adds: `phrase_ceb`, `category`.
- prepositions adds: `preposition_ceb`, `governed_case` (construction).

Arabic fields contain Arabic script only, with tanwin al-fath on
the alef. Cebuano fields contain standard Cebuano Latin letters
only (a-z plus n-tilde in loans, no Arabic, no IPA — Cebuano is
natively written in Latin script). Frequency is editorial
judgement, not a corpus statistic.
