# Agent task recipes (for any agent, not only Claude)

Rules that always apply: manual `.dart` files <= 400 lines, no Hebrew, Western digits only,
calm light emerald theme, 6 tabs untouched. Locate files with `docs/ui_map.txt` and `rg`, never
by scanning the repo. Never read generated files (`*.g.dart`, `lib/l10n/gen/*`, `build/`).

Before every push run `bash tool/check_all.sh` (seconds). In a cloud session there is no Flutter:
analyzer, tests, goldens and builds are CI's job. One batch per push, then wait for CI.

## Add a user-facing text
1. Write `spec.json` (English; see `docs/localization/localization_guide.md`).
2. `python3 tool/l10n_reuse.py spec.json` fills languages that already have identical text.
3. Translate only what it lists, then `python3 tool/l10n_add_keys.py spec.json`.
4. Use it as `context.l10n.<key>`. Never edit `lib/l10n/app_*.arb` by hand.

## Add a Home banner
Banners live in `lib/features/dashboard/presentation/dashboard_screen/home_banners.dart`
(`banner(key, asset, title, subtitle, route)`). Add the asset to `DeepFocusAssets`, the route to
`Routes`, then extend `test/widget/dashboard/home_banners_test.dart` with the new key.

## Change navigation
Tabs: `lib/app/shell/app_shell.dart` (5 destinations, Cards in the centre) and
`lib/app/routing/app_router.dart`. Update `test/widget/routing/shell_nav_test.dart`.

## Add a colour option
`Palette.swatches` in `lib/core/design_system/tokens.dart`; every entry must be unique
(`test/unit/core/palette_swatches_test.dart`).

## Split a file that is near 400 lines
Use a `part` file in a folder named after the host, with `part of '../host.dart';` and a
`part '...';` line in the host. A private method called across two extensions must be written
`_OtherExt(this)._method()`; `python3 tool/check_parts.py` verifies this.

## Release
`bash tool/release.sh` (merges `claude-dev` into `release/play-store`, runs checks, pushes,
triggers `android-release.yml`). Run only after CI on `claude-dev` is green.

## When CI fails
Fetch only the failing lines (grep `error •`, tail 30), fix only that line, push once.
Never weaken or delete a test.
