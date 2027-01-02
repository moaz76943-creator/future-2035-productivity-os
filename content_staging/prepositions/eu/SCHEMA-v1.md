# Schema v1 — eu mistakes / phrases / prepositions (awaiting Amal approval)

Same muse-agent3 schema v1 and sq/bs/mk/be/is counts (mistakes 50,
phrases 60, prepositions 40), awaiting Amal's approval; not claimed to
be her schema. No approved shared schema exists (agent1 states
SCHEMA_UNKNOWN_PENDING_AMAL), so group consistency is kept.

Delta for eu: Basque (Euskara), unified Batua, Latin script (Latn).
Basque is agglutinative and ergative-absolutive: nominal cases are
suffixes on the noun phrase, and spatial relations are carried by
case suffixes (inessive -an, allative -ra, ablative -tik, terminative
-raino, directional -rantz, locative genitive -ko, comitative -rekin,
benefactive -arentzat, causal -gatik, instrumental -z) and by
postpositions after a genitive (gainean, azpian, aurrean, atzean,
ondoan, inguruan, artean, barruan, aurka, alde, bila, ordez, truke,
zain, menpe, arabera, aurretik, ondoren, bitartean, bidez, gainetik,
azpitik), a dative (buruz, esker), a partitive (gabe), an inessive
(zehar) or an allative (gora). There are no separate prepositions to
list, so the prepositions section records these functional
equivalents; `preposition_eu` carries the suffix or postposition form
and `governed_case` carries its attachment type (case_suffix_* or
postposition_*), declared here rather than inventing prepositions.
Field names use the _eu suffix.

Common fields (every record): `id` sequential unique (EU-MIS/EU-PHR/
EU-PREP), `section`, `lang` = "eu", `script` = "Latn", `register`
(neutral/formal/informal), `ar_meaning`, `en_meaning`, `example_eu`
(original), `example_ar`, `note_ar`, `native_reviewed` = false,
`proprietary_safe` = true, `source` = "original_authored_v1".
- mistakes adds: `wrong_eu`, `correct_eu`, `error_type`.
- phrases adds: `phrase_eu`, `category`.
- prepositions adds: `preposition_eu`, `governed_case` (attachment type).

Arabic fields contain Arabic script only. Basque fields contain
standard Batua letters only (a b d e f g h i j k l m n ñ o p r s t u x z
and digraphs dd ll rr ts tt tx tz; no Arabic, no IPA/romanization;
c/q/v/w/y occur only in foreign words and names and are not used).
Frequency is editorial judgement, not a corpus statistic.
