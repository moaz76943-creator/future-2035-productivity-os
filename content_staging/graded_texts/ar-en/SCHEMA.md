# graded_texts schema v1 (proposed, pending Amal approval)

Status: `proposed_v1_pending_aml_approval`. Same schema as batch
GT002+GT021-GT050. No original graded_texts schema or texts
(GT001, GT003-GT020) exist in claude-dev, so this schema is defined
explicitly and must not be treated as Amal's original schema.
Topic/level overlap with the original batch is **UNKNOWN** until Amal
compares it with her first batch. Overlap with batch GT002+GT021-GT050
is checked automatically in QA: zero exact title/tag overlap and text
Jaccard similarity below 0.35.

## Batch
- IDs: `GT051`-`GT080` (30 texts, no gaps/duplicates).
- Levels (proposed distribution, documented): A1=8, A2=8, B1=8, B2=6.
- English word-count ranges by level: A1 50-75, A2 60-90, B1 80-100,
  B2 90-120 (measured by builder/QA, stored as `word_count_en`).

## Record fields
| field | type | notes |
|---|---|---|
| id | string | GT### |
| section | string | `graded_texts` |
| lang_pair | string | `ar-en` |
| level | string | A1/A2/B1/B2 |
| register | string | `neutral` |
| title_en / title_ar | string | original titles, new vs batch 1 |
| text_en | string | original graded English text |
| text_ar | string | natural Arabic translation |
| word_count_en | int | measured, QA-verified |
| vocabulary | array[6] | `{en, ar}` key vocabulary occurring in the text |
| questions | array[4] | `{question_en, question_ar, answer_en, answer_ar}`, answers documented from the text |
| tags | array[string] | topic tags only, no overlap with batch-1 tags; no invented vocabulary IDs |
| proprietary_safe | bool | always true (original content) |
| native_reviewed | bool | always false (no native reviewer yet) |

## Payload fields
`schema_version`, `schema_status`, `section`, `lang_pair`, `agent`, `range`,
`overlap_with_original` (=UNKNOWN), `overlap_with_batch1`
(=CHECKED_ZERO_TITLE_TAG_OVERLAP), `overlap_note`, `word_ranges_en`,
`proprietary_safe`, `native_reviewed`, `count`, `records`.

## Filters applied
Zero religious connotation, zero prohibited topics (alcohol, pork, gambling,
music/singing, dating, interest loans, smoking, magic/astrology/luck),
zero IPA/transliteration, Arabic «حضرتك» banned, tanwin-on-alif ordering,
script-leakage checks, U+FFFD check. QA includes a literal-root negative
test and innocent-lookalike zero-hit test.
