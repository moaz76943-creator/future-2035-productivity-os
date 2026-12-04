# Deep Focus — Project Constitution for AI Agents

Follow these mandatory rules before editing any file in this repository:

## 1. File Size & Modularity
- Manually written Dart, Kotlin, and Java files MUST stay at or under **400 lines** (ideal target: 150-350 lines).
- Generated files (`*.g.dart`, `*.freezed.dart`, `*/gen/*`) are excluded from the 400-line cap.
- Split large screens using `part` / `part of` files and `State` extensions.
- Keep `initState` and `dispose` centralized in the main State class.
- Always preserve existing public APIs and required imports.

## 2. UI & Visual Standards
- **Light Futuristic UI ONLY:** Keep the interface calm, bright, clean, and effortless for long study sessions. Never introduce dark/black themes or dark backgrounds.
- **Natural Sound Imagery:** Must be 1:1 cinematic photorealistic imagery with NO embedded text, NO collages, NO human faces, and NO animals.

## 3. Localization & Vocabulary Packs
- Localization is dynamic RTL/LTR driven by `lib/l10n/*.arb` and `lib/l10n/languages.json`. Never hardcode language allowlists.
- Vocabulary packs load dynamically from the `content-packs` branch (`packs/<lang>.json`).
- **STRICTLY FORBIDDEN:** Never display written phonetic pronunciation beneath translations.

## 4. Templates & Verification
- Before creating new screens, `part` files, or tests, follow `docs/templates/AI_TEMPLATES.md`.
- Work on branch `claude-dev`. Do NOT modify `release/play-store` or `android-release.yml` unless explicitly requested.
- Always run `bash tool/fast_check.sh` before committing.
- If a GitHub Actions run fails, inspect it with `bash tool/last_error.sh`.
- Check `docs/ui_map.txt` first to locate existing screens and modules quickly.
