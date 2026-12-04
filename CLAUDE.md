# Instructions
Quick start for any agent: [docs/AGENT_START.md](docs/AGENT_START.md).

Read and follow [AGENTS.md](AGENTS.md): rules, product constraints and architecture.
Other AI agents: `docs/AGENT_GUIDE.md`.
New session? Read [docs/HANDOVER.md](docs/HANDOVER.md) first: the owner, his preferences and the full state.

## Validation gates (never skip)

- Cloud session rules in `AGENTS.md` are permanent: the session has no Flutter or Dart. Run only the
  light checks (`python3 tool/check_file_size.py`, `python3 tool/check_l10n.py`). Analyzer, tests, the
  control crawl, generators, goldens and the APK build are GitHub Actions' job.
- One batch per push, then stop until the owner confirms CI is green. On a CI failure fix only the error line.
- Every user-facing text in every app language (one `lib/l10n/app_<code>.arb` each), added only
  with `python3 tool/l10n_add_keys.py spec.json` CI runs the Flutter generators.
  No Hebrew; Western digits only. Guide: `docs/localization/localization_guide.md`.
- Never weaken or delete a test to make it pass: fix the code.

## Efficiency Rules

- New texts: write the English in a spec, run `python3 tool/l10n_reuse.py spec.json` (fills
  every language from identical existing texts), translate only what it lists, then
  `python3 tool/l10n_add_keys.py spec.json`. Translate only new or changed keys, never whole files.
- Translation-only changes: `python3 tool/check_l10n.py` (seconds); CI does the rest.
- Regional variants (en_GB, pt_PT, ...) hold only the texts that differ from their base.

- Never print whole logs; extract only the failing lines.
- Read only the specific files and line ranges relevant to the task; avoid scanning unrelated directories.
- For multi-file or architectural changes, outline a brief 3–5 bullet plan before editing.
- **Quality Guardrail:** Never skip validation gates, never cut corners on edge cases, and never trade correctness for brevity.

## Token savers (standing)

- Docs/agent-only pushes (`docs/`, `ai/`, `tool/ai/`, `*.md`, `.claude/`) skip the APK and emulator builds: no `qa-` link is made for them.
- Review agents with `.claude/commands/review-agents.md`; ship with `.claude/commands/ship.md`.
- One task per message; one batch per push; CI runs the tests.
- Grep/tail logs, never print them whole; edit with small replacements instead of rewriting files.

## UI Redesign & Token-Saving Rules
- NEVER use subagents or background watchers; work directly in the current session.
- NEVER read generated files (`*.g.dart`, `*.freezed.dart`, `lib/l10n/gen/*`, `build/`).
- Check `docs/ui_map.txt` first to locate exact UI files instead of broad repo scans.
- Use `DeepFocusAssets`, `DeepFocusVisuals`, and `deep_focus_glass.dart` for all UI updates; do NOT draw nature scenes with `CustomPainter`.
- Strictly preserve ALL existing tabs (6 tabs), features, Hijri date, prayer times, session planner, and RTL/LTR dynamic layout.
- Keep every manual `.dart` file <= 400 lines (split via `part` files if needed) and keep final replies <= 4 lines.
