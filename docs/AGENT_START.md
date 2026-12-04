# Start here (any agent)

- Rules: `AGENTS.md`. Common jobs with exact steps: `docs/AGENT_TASKS.md`.
- Find code: `rg -n "<word>" lib` or `docs/ui_map.txt` (auto-updated by `check_all.sh`).
- Copy a similar existing widget/provider; reuse `DeepFocusAssets`, `Palette`, `Space`.
- Texts only via `python3 tool/l10n_add_keys.py spec.json`.
- Add one small test beside the feature, then run `bash tool/check_all.sh` and push.
- No Flutter in cloud sessions: CI runs analyzer/tests; fix only the failing line.

Limits: files <= 400 lines, calm light emerald theme, 6 tabs kept, RTL + LTR, Western digits.
Anything not listed here is your call: use judgment, keep changes small and reversible.
