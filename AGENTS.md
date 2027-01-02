# Deep Focus — Constitution for AI Agents (same file: AGENTS.md = CLAUDE.md = GEMINI.md)

Mandatory for every agent (Claude, Gemini flash, opencode, api_runner via OpenRouter/Groq/DeepSeek).

## 1. File Size & Modularity
- Hand-written Dart/Kotlin/Java files stay under **400 lines** (target 150-350). Generated files
  (`*.g.dart`, `*.freezed.dart`, `*/gen/*`) are excluded.
- Split big screens with `part` / `part of` and `State` extensions; keep `initState`/`dispose` in the main State.
- Preserve existing public APIs and imports.

## 2. UI & Visual Standards
- **Light Futuristic UI ONLY**: calm, bright, clean. Never dark/black themes, colors or shadows.
- **Natural Sound Imagery**: 1:1 photorealistic, NO text, NO collages, NO human faces, NO animals.

## 3. Localization & Vocabulary Packs
- RTL/LTR is dynamic (81 locales, the count `lib/l10n/languages.json` registers) from `lib/l10n/*.arb` +
  `lib/l10n/languages.json`; never hardcode language lists, and recount there rather than trusting a number
  written here, because this line still said 71 after the ten additions.
  Use `EdgeInsetsDirectional` / `AlignmentDirectional`, never left/right.
- Packs load from the `content-packs` branch (`packs/<lang>.json`).
- **FORBIDDEN**: written phonetic pronunciation under translations.

## 4. Templates & Branches
- New screens, `part` files, tests: follow `docs/templates/AI_TEMPLATES.md`.
- Never touch `release/play-store`, `main` or `android-release.yml` unless explicitly asked. Work on the session
  branch cut from the latest `claude-dev`; open PRs to `claude-dev`.

## 5. Visual Self-Check & Low-Token Protocol
1. **No blind repo scanning**: read `docs/ui_map.txt` first to find screen files; never scan the whole tree.
2. **UI changes** (do this once, after finishing the edits, not per tiny change):
   - Run `python3 tool/ui_xray.py` (<1 s, no Flutter): dark colors, left/right instead of directional
     APIs, unprotected `Text` in `Row`, files over 400 lines.
   - If `flutter` exists: `PREVIEW_TARGET=<screen> bash tool/ui_snap.sh` (`decks_screen`, `dashboard_screen`).
     It writes `/tmp/preview_rtl.png` (ar) and `/tmp/preview_ltr.png` (en) at 390x844, dpr 1.0, with the real
     app fonts (never Ahem boxes) and prints a *Geometry & Layout Audit* (overflow, clipped text, (x,y,w,h),
     overlaps). Look at the PNGs and the numbers, fix every defect, then `rm /tmp/preview_*.png` before committing.
     Without Flutter (Termux) the script falls back to `ui_xray.py`.
   - Add a new screen to `test/preview/preview_targets.dart` to make it previewable.
3. **Minimal token logs**: run only tests of the touched files, e.g.
   `flutter test test/widget/flashcards/decks_screen_test.dart | tail -n 25`. Never run the full suite locally
   (20+ min): GitHub Actions does.
4. **No app build / APK CI** unless the owner asks for it in that message (never `workflow_dispatch` on your own).
   If a build the owner asked for fails: `bash tool/last_error.sh`.
5. Code/UI changes: run `bash tool/fast_check.sh` before committing.
6. **Word-pack batches (data only, `packs/`)**: light mode. Write words you know, one single word per cell, up to
   the language's cap in `packs/language_rules.json`; run only `python3 tool/check_data_safety.py`, then
   `bash tool/ship_words.sh "title"` (merges into `claude-dev`). Big batches (400-600 words, many languages), merge each one.
- Image generation (all agents): use `python3 tool/gen_image.py "<prompt>" --layer <bg|cutout|icon> --out <assets/images/...>` (auto-applies Light UI, family-safe filters, WebP, and alpha cutout).
- Models policy (strict): ONLY strong current models (gemini-4-hydrogen, gemini-4-neon, gemini-4-carbon, gemini-3.8-flash, gemini-3.7-flash, gemini-3.6-flash); NEVER use lite, 2.5, 2.0, 1.5, argon, or exp.

7. **Growth goal (owner, 2026-12-12)**: raise the important weak languages (list and targets in `packs/language_goals.json`, progress with
   `python3 tool/ai/packs/goal_status.py`) to numbers very close to the strong languages (~7,300 of 7,357 concepts). For these languages the
   class cap in `language_rules.json` is a ceiling for agent packs only; hand/Gemini CSV batches may go past it. Writers are Gemini or native
   speakers through CSV; never guess, never write si ky jv am km my ps ig om yo ha or Hebrew. Before importing a Gemini CSV, check every row:
   the translation must follow the ENGLISH text (the Arabic hint can be wrong). Every report must say no native speaker has reviewed the words.
- **Gemini rounds**: follow `docs/GEMINI_WORDS_WORKFLOW.md` (request files via `tool/ai/packs/make_gemini_requests.py`, import via `import_gemini.py`); check numbering and the known Gemini mistakes listed there before importing.

## 6. User Data Safety (an update must NEVER cost the user data)
- Read `docs/DATA_SAFETY.md` before touching `lib/core/database`, backup/restore, word packs or `android/app/build.gradle.kts`.
- Schema change = raise `AppDatabase.currentSchemaVersion` + guarded additive `if (from < N)` step + a migration test + `python3 tool/check_data_safety.py --update`.
- Never drop/rename/recreate user tables or columns, never reset the DB to fix an error, never change `applicationId` or the signing key.
- Content updates (packs, ARB) never delete or overwrite user rows; anything that replaces/erases data calls `AutoBackup.saveNow()` first.
- `python3 tool/check_data_safety.py` must pass (it runs in `tool/check_all.sh` and CI).
