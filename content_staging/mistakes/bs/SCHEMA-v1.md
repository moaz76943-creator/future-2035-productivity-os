# Schema v1 — bs mistakes / phrases / prepositions (awaiting Amal approval)

Schema decision (2026-12-17): PR #630 (muse-agent1, pt-BR) was inspected
read-only. It explicitly states `SCHEMA_UNKNOWN_PENDING_AMAL`: its schema
is designed, not approved or shared, with section names
common_errors/idioms/prepositions and counts 100/200/67. Therefore no
approved shared schema exists to align to. muse-agent3 keeps its schema v1
and sq counts (mistakes 50, phrases 60, prepositions 40) for group
consistency, awaiting Amal's approval; not claimed to be her schema.

Delta vs agent1 pt (mechanically convertible): our sections are
mistakes/phrases (not common_errors/idioms; phrases are everyday phrases,
not idiom-only), ids BS-MIS/BS-PHR/BS-PREP (theirs pt-ce/pt-id/pt-pr),
flat payload header (theirs meta wrapper), en_meaning included (theirs
Arabic only), governed_case per preposition record (theirs uses list),
no arabic_equivalent_ar field (phrases carry ar_meaning only, no
equivalent claimed).

Common fields (every record): `id` sequential unique, `section`,
`lang` = "bs", `script` = "Latn", `register` (neutral/formal/informal),
`ar_meaning`, `en_meaning`, `example_bs` (original), `example_ar`,
`note_ar`, `native_reviewed` = false, `proprietary_safe` = true,
`source` = "original_authored_v1".
- mistakes adds: `wrong_bs`, `correct_bs`, `error_type`.
- phrases adds: `phrase_bs`, `category`.
- prepositions adds: `preposition_bs`, `governed_case` (genitive / dative /
  accusative / instrumental / locative as used with the cited sense;
  u/na appear twice for place vs motion senses).

Arabic fields contain Arabic script only. Bosnian fields contain Bosnian
Latin script only (no Arabic, no IPA). Frequency is editorial judgement,
not a corpus statistic.
