# Working on Deep Focus (for AI agents and people)

Flutter app for Android (package `com.deepfocus.study`). Read this before changing anything.
Any AI agent (any company): read `docs/AGENT_GUIDE.md` first; it makes your work continue ours.
Fast maintenance recipes: `docs/MAINTAIN.md` (use `bash tool/dev.sh`).
Details: `docs/REPO_MAP.md` (where things are), `docs/ADR.md` (why), `docs/FLASHCARDS.md`.

## Cloud session rules (permanent, never break them)

1. The chat session is temporary and wiped each time. It has no Flutter or Dart: never look for,
   download, install, build or assume them anywhere (including `/tmp`).
2. Run no command that needs Flutter or Dart in the session, and do not list one as a verification
   step. Run only light Python/Bash checks (`python3 tool/check_file_size.py`, `python3 tool/check_l10n.py`).
3. Analyze, tests, `gen-l10n`, goldens and the APK build belong to GitHub Actions only
   (`.github/workflows/`).
4. Push ONE batch to `claude-dev`, then stop and ask the owner to confirm GitHub Actions passed before
   starting the next batch. Never stack features or batches without a green CI.
5. If CI fails the owner sends only the error line; fix exactly that, with no side changes.
6. The final reply is always short: 4 lines, in Arabic.

## Before every commit

Light checks only (see the rules above); CI (`.github/workflows/`) runs analyze, tests, licenses,
the APK build and an emulator test.
Never push with a failing check. Never weaken or delete a test to make it pass: fix the code.

## Rules that the checks enforce

1. **400 lines per file at most** (`tool/check_file_size.py`, Dart, Kotlin, Java). Split a big
   screen into `part` files in a folder named after it (example:
   `lib/features/notes/presentation/note_editor_screen/`). Code in a part that changes state
   lives in an `extension` on the State class (see `note_editor_actions.dart`).
2. **Every text in every app language** (the list: `lib/l10n/languages.json`, one
   `lib/l10n/app_<code>.arb` each; target list `tool/data/language_order.txt`). Add texts only
   with `python3 tool/l10n_add_keys.py spec.json` (or `--pending` plus one batch through
   `python3 tool/l10n_lines.py missing` / `import-all`), then
   `python3 tool/gen_languages.py`; CI runs the Flutter generators (`gen-l10n` and the custom one).
   Never type a text directly in a widget. No Hebrew. Western digits (0-9) only.
   `tool/check_l10n.py` fails on missing, untranslated or unused texts and on a language
   missing anywhere else (plural rules, date data, fonts, Android strings). Bottom sheets use
   `useRootNavigator: true`. Everything else: `docs/localization/localization_guide.md`.
3. **Help stays true** (`test/unit/help/feature_guide_test.dart`): every screen in the router
   needs an entry in `lib/features/help/domain/feature_guide.dart` (question, answer, route).
   When a feature changes, update its answer texts too.
4. **Files in and out stay compatible** (`test/unit/transfer/`): each section has ONE schema
   (`taskSchema`, `noteSchema`, `cardSchema`) used for both export and import. Add a column
   there, never in the export or import alone. Column ids never change; labels may.
5. **Database changes**: bump `schemaVersion` in `lib/core/database/app_database.dart`, add one
   `if (from < N)` step that only adds (never drops user data), add new tables to
   `tablesAddedIn`, and extend `test/unit/database/migration_v2_test.dart`. The generated `.g.dart`
   comes from CI's `build_runner` step, not from the session.
6. **Every button does something** (`test/widget/inventory/`): no dead controls. At most 3-4
   main buttons per screen; the rest goes in a menu or sheet.
7. **Licenses**: only packages and assets free for commercial use; run
   `python3 tool/third_party_licenses.py` after changing dependencies.

## Product rules

- No music anywhere and no bells (nature recordings and soft tones only).
- Calm design: white luxury in light mode, true black (AMOLED) in dark mode. Use the tokens in
  `lib/core/design_system/` (`Space`, `Radii`, `ModuleHue`, `context.lux`), never raw values.
- Right-to-left must work: test Arabic (`localeTag: 'ar'`) in widget tests.
- Data stays on the phone; the internet is used only by features the user turns on, plus the
  AdMob banner (consent first where required; it never sees user content).

## How the code is built

- `lib/features/<feature>/{domain,data,application,presentation}`: domain is pure Dart,
  data talks to the database (Drift), application holds Riverpod providers.
- Phone features (speech, sounds, shortcuts, Do Not Disturb, widget, PDF, pictures) go through
  a small Kotlin bridge in `android/app/src/main/kotlin/...` and a Dart interface with an
  in-memory version for tests (`Platform.isAndroid ? Channel… : Memory…`). Kotlin compiles
  only in CI, so keep it simple and check the CI build.
- Tests: `test/helpers.dart` (`TestEnv`: in-memory database, fixed clock) and
  `test/widget/widget_helpers.dart` (`pumpScreen`, `settle`, `closeEnv`).

## Git

- `claude-dev` is the one permanent branch for Claude's work. Do not create a branch per task;
  only for a real need (a risky experiment, a release fix), and say why. `hermes/*` belongs to
  Hermes; never merge it automatically. Old work lives under `archive/`, builds under `release/`.
- Helper models (Gemini, OpenRouter, Groq, NVIDIA) only write drafts through `ai/` and the
  `DF AI draft` workflow, onto `ai-drafts/*` branches that Claude reviews (see `ai/README.md`).
- Never remove or hide the bottom banner ad (`lib/core/ads/`, shown in `app_shell.dart`), its unit
  IDs, consent flow, AD_ID permission or R8 keep rules.
- Never change the signing setup: release builds use only the `FUTURE_UPLOAD_*` upload key and the
  release workflow checks its certificate. No new keystore, no debug signing, no new package name.
  Raise the build number in `pubspec.yaml` above every build already uploaded.

- Work on the `claude-dev` branch (or a branch from it). The owner merges into `main`.
- Never force-push, never rewrite history, never commit keystores, passwords or keys.
- Keep formatting to the files you changed; never reformat whole folders.
