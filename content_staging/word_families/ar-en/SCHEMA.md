# word_families schema v1 (proposed, pending Amal approval)

Status: `proposed_v1_pending_aml_approval`. No original word_families
schema or 200-family core (WF0001-WF0200) exists in claude-dev, so this
schema is defined explicitly and must not be treated as Amal's original
schema. Root overlap with the original core is **UNKNOWN** until Amal
compares it with her first batch; roots in this expansion are editorially
chosen derivational families (A2-B2) to reduce probable overlap.

## Batch
- IDs: `WF0201`-`WF0400` (200 families, no gaps/duplicates).
- Members per family: 3-5 real standard derivations of the root
  (inflections -ed/-ing/-s do not count as members; agent nouns and
  standard negative prefixes do). The root itself is the first member.
  The same form may appear twice with different parts of speech
  (conversion, e.g. `challenge` verb/noun); duplicate (form, pos)
  pairs are rejected by QA.
- Levels: A2/B1/B2 (editorial judgment, no corpus frequency claim).

## Record fields
| field | type | notes |
|---|---|---|
| id | string | WF#### |
| section | string | `word_families` |
| lang_pair | string | `ar-en` |
| root_en / root_ar | string | base word and Arabic equivalent |
| level | string | A2/B1/B2 |
| register | string | `neutral` |
| members | array[3-5] | `{en, pos, ar}`; pos in verb/noun/adjective/adverb |
| example_en / example_ar | string | original example using root or a member, with Arabic translation |
| tags | array[1-3] | topic tags only; no invented vocabulary IDs |
| vocabulary_links | array | always `[]` (links UNKNOWN) |
| proprietary_safe | bool | always true (original content) |
| native_reviewed | bool | always false (no native reviewer yet) |

## Payload fields
`schema_version`, `schema_status`, `section`, `lang_pair`, `agent`,
`range`, `overlap_with_original` (=UNKNOWN), `overlap_note`,
`proprietary_safe`, `native_reviewed`, `count`, `records`.

## Filters applied
Zero religious connotation, zero prohibited topics (alcohol, pork,
gambling, music/singing, dating, interest loans, smoking, magic/astrology/
luck), zero IPA/transliteration, Arabic «حضرتك» banned, tanwin-on-alif
ordering, script-leakage checks, U+FFFD check. QA includes a literal-root
negative test and innocent-lookalike zero-hit test.
