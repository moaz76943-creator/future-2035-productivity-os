# Start here (any agent, any size)

1. Read `AGENTS.md` (rules) once. Then ONLY the recipe you need in `docs/AGENT_TASKS.md`.
2. Find files with `rg -n "<word>" lib` or `docs/ui_map.txt` (path, lines, main classes).
   Never open generated files (`*.g.dart`, `lib/l10n/gen/*`, `build/`).
3. Change the smallest number of files. Copy an existing, similar widget or provider instead of
   inventing a new pattern. Reuse `DeepFocusAssets`, `DeepFocusVisuals`, `Palette`, `Space`.
4. Texts: only through `tool/l10n_add_keys.py` (never edit `lib/l10n/app_*.arb` by hand).
5. Add or update one fast test next to the feature (`test/unit/...` or `test/widget/...`).
6. Run `bash tool/check_all.sh`. If it says `ui_map.txt` is out of date, run
   `python3 tool/gen_ui_map.py`. Then commit and push once.
7. Cloud sessions have no Flutter: wait for CI, fix only the failing line, never weaken a test.

Hard limits: files <= 400 lines, calm light emerald theme, 6 tabs kept, RTL and LTR both work,
no Hebrew, Western digits only.
