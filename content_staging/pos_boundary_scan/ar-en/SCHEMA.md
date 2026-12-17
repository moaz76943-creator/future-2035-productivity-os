# pos_boundary_scan — Schema v1 (proposed, pending Amal approval)

Status: `proposed_v1_pending_aml_approval`. No original schema or original
174-concept list is visible in `claude-dev`; this schema and the concept
list are editorial proposals pending Amal's independent review. Overlap
with Amal's original list: **UNKNOWN**.

## Purpose
Boundary scan of 174 concepts that sit on the edge of the verb inventory:
each concept is classified `verb`, `not_verb`, or `forbidden` with a
documented rationale. **No new verb IDs are created** (`new_verb_ids_created: 0`);
adding any verb beyond the existing 1,451 awaits Amal's decision.

## Record fields
| field | type | notes |
|---|---|---|
| `id` | string | `POS-001`..`POS-174`, sequential, unique |
| `concept_en` | string | English concept (word or fixed phrase) |
| `concept_ar` | string | Arabic equivalent of the recorded sense |
| `classification` | enum | `verb` / `not_verb` / `forbidden` |
| `boundary_type` | string | boundary subcategory tag (modal, phrasal, conversion, ing_noun, religious, ...) |
| `rationale_ar` | string | Arabic rationale for the classification |
| `boundary_note_ar` | string | Arabic note on the specific ambiguity |
| `proprietary_safe` | bool | always `true` (original content) |
| `native_reviewed` | bool | always `false` (no native review yet) |

## Distribution (editorial, pending Amal)
- `verb`: 78 — modal 9, auxiliary 3, phrasal 10, conversion 10,
  light_verb 6, stative 8, linking 6, ditransitive 5, verb_preposition 5,
  semi_modal 4, causative 4, perception 4, aspectual 4.
- `not_verb`: 62 — ing_noun 8, ed_adjective 9, ing_adjective 5,
  noun_lookalike 8, a_adjective 7, adjective 1, adverb 8, connector 8, determiner 7, pronoun 1.
- `forbidden`: 34 — religious 5, alcohol_pork 4, gambling 3, music 4,
  dating 3, interest 3, smoking_drugs 3, magic_astrology_luck 4,
  severe_violence 4, profanity 1.

## Filter semantics
A `forbidden` record necessarily names the banned concept in order to
exclude it; banned roots are permitted only inside `forbidden` records.
Any banned root in a `verb`/`not_verb` record fails QA. Forbidden records
carry no examples and are exclusion documentation, not teaching content.
