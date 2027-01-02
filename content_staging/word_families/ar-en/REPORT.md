# REPORT — word_families ar/en WF0201-WF0400 (muse-agent4)

Date: 2026-12-17 (Asia/Amman). Status: **منجز بانتظار فحص أمل المستقل**
(done, pending Amal's independent review). Local staging only; no GitHub
touched in this step.

## Numbers (VERIFIED by actual runs)
- 200 families WF0201-WF0400, no gaps/duplicates; roots unique (checked
  automatically). One root substitution: `remind` → `structure` at WF0359
  (remind yields only two standard members; see ERRORS.md WF-ERR-001).
- Members: 766 total (3-5 per family), POS: noun 293, adjective 217,
  verb 201, adverb 55. Same form with different POS (conversion) allowed
  and documented; duplicate (form, pos) pairs rejected by QA.
- Levels: A2 60 / B1 100 / B2 40. Register: neutral 200.
- Every record: Arabic equivalent for root and each member, original
  English example using root/member with Arabic translation, 1-3 topic
  tags, `vocabulary_links=[]`, `proprietary_safe=true`,
  `native_reviewed=false`.
- Builder deterministic: rebuild produces identical SHA-256.
- QA: **QA PASSED: 0 errors** — literal-root negative test 37/37 caught,
  innocent lookalikes 0 hits. Checks: counts/IDs/root uniqueness, member
  count/POS/root-first, levels, flags, U+FFFD, script leakage,
  tanwin-on-alif ordering, banned-root filter, example uses root/member.
- Filter exclusions from final batch: 0. Pre-authoring candidates not
  counted (UNKNOWN).

## Dual-Pass
Four authors each second-passed their 50; then an independent reviewer
checked all 200 records semantically: 192 clean, 8 records with confirmed
errors (wrong-POS Arabic equivalents, sense drift, invented gloss),
all fixed in source_parts and rebuilt to QA 0. Coordinator spot-check
caught 1 more (WF0283). Details in ERRORS.md WF-ERR-003. No religious
connotation or prohibited content found in any record.

## Schema and UNKNOWN limits
- Schema **word_families v1 proposed, pending Amal approval**
  (`proposed_v1_pending_aml_approval`); no original schema/core in
  claude-dev, so this is not claimed as Amal's schema.
- **Overlap with the original 200-family core: UNKNOWN** (core absent
  from claude-dev); roots chosen as A2-B2 derivational families to reduce
  probable overlap. Total of 400 is conditional on Amal's comparison.
- Vocabulary links UNKNOWN (tags only). No native review; levels are
  editorial judgment without corpus statistics. QA proves form/filter/
  counts/IDs, not full semantic correctness.

## Files and SHA-256
- `word_families_WF0201-WF0400.json` (187,439 bytes) —
  `d83de11114fada7eb29beb2e8ebd0a85d3196c6f607364f7ce6f3a06fe182c5d`
- `build_word_families.py` —
  `ebef5ad67270bc2ef071f62cf4c2d548ca3883405061f77599f506708f2c86c2`
- `qa_word_families.py` —
  `fdf5c4914444b8d7b4321f52b34f95fdc3e9f6d169c5f8ada4042fc11b30bbb8`
- `SCHEMA.md` —
  `3bc0a531d1f06efc2fbfa680e516d95fd57a09deb6816dc40899d9a6eb463cb1`
- `PRIVACY-CARD.md` —
  `d4445b2afb9c65e25beb8b07cf045b35bf010dd581f28dd3d1d2e200314edc0e`
- `ERRORS.md` —
  `9abe54ecad53471db810db45f6ef3b6242aad0fd3d001d5275a923ef1f6250c8`
- `source_parts/part1_WF0201-WF0250.json` —
  `21626e95f42312019e1175316917ccd230ba2c3b849af0672a74420d2da2c6d1`
- `source_parts/part2_WF0251-WF0300.json` —
  `cd8823718162b73e7a58dcc96959df90cdb89104ca0a1d43a1ca285718732460`
- `source_parts/part3_WF0301-WF0350.json` —
  `ef17b4037c57ef4014aea23db041a8f97e9caec459dd526e737fcece61a6a313`
- `source_parts/part4_WF0351-WF0400.json` —
  `6e2f3b93673832b20fa48914636b78a21802fbc24ea18fa8c0bdd761f4a66c15`
