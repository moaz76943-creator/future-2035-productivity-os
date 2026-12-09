# Phrase & sentence sections (plan and status)

Same idea as the word sections: a few main groups, a few clear sections under each, no crowding.

## Done (PR 1, no UI)
- `tool/taxonomy/phrase_spec.py`: source of truth, English only. 10 groups, 40 sections, each phrase has one section and one CEFR level (A1-C2).
  Groups: greet, polite, shop, eat, travel, work, health, phone, feelings, daily.
- `tool/taxonomy/phrase_build.py [PACKS_DIR]`: checks the rules (8-12 groups, 3-6 sections per group, one section per phrase, levels, owner screen
  `rules.screen`) and writes `tool/taxonomy/phrase_sections.json`. With a content-packs checkout it links the 180 existing phrase concepts
  (`study.polite_phrases`, `basics.greetings`, `life.restaurant`, `world.directions`, ...) to their section through `keys`; no key is renamed and
  `alias.json` is untouched. Current result: 555 phrases, 180 already exist as shared concepts, 375 are new English seeds.
- `tool/taxonomy/test_phrases.py`: structure, uniqueness, levels, ordering (easier first), screen.

## Open (in this order, small PRs)
1. Model + tests (Dart): read `phrase_sections.json` next to `sections.json`; assignment by concept key; user edits (move, hide, pin, rename) stored in
   `key_values` / card tags on top of the default, like the word sections (`lib/features/flashcards/sections/`). Do not change tables (CLAUDE.md section 6).
2. UI: only the group cards on the first screen, then the sections; fixed "Study this section / Study all" button; default order = level, then commonness;
   a light words/phrases switch; search; one quiet progress line. Files under 400 lines, `EdgeInsetsDirectional`, ARB strings translated in all 71 languages.
3. Section titles per language (only languages where the title is certain; the rest show English).
4. Translations of the 375 new seed phrases: through `tool/handwork` batches (phrase concepts get ids `phrases.<section>.<id>`; A-level languages first).
   Seeds are not concepts yet: they only become concepts when a batch translates them, so no empty cards reach users.
