# Deep Focus Micro-Recipes (Follow Strictly)

## 1. Zero-Regression Edit Rule
- Edit ONLY files listed in `tool/task_context.md` unless updating a caller in `USED_BY`.
- Never remove or rename a class, provider, or public method used by other files.
- Keep every manual file <= 400 lines (target 150-350). Split UI sections into `part` / `part of` files.

## 2. State + Part File Pattern
- Main file (`foo_screen.dart`): `part 'foo_screen_sections.dart';` + `State` class holding `initState` and `dispose`.
- Part file (`foo_screen_sections.dart`): `part of 'foo_screen.dart';` + `extension _FooScreenSections on _FooScreenState`.

## 3. Light Futuristic UI Only
- Use `Theme.of(context).colorScheme` (light surface). Never add `Colors.black`, `Brightness.dark`, or `ThemeMode.dark`.

## 4. Localization & Content
- Use `AppLocalizations.of(context)` (71 locales). Never hardcode locale lists or render written phonetics under translations.
