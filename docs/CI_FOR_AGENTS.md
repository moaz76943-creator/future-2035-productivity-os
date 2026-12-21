# CI for agents: build, test and screenshots from GitHub alone

You do not need a local Flutter or Android install. Pushing a `muse-*` branch
runs `.github/workflows/df-muse-ci.yml`, which analyzes the app, runs the unit
and widget tests, builds a QA APK, renders the main screens in four languages,
and compares the golden images. Nothing in that workflow can write to the
repository, publish a release, or touch another branch.

## The short version

1. Work on a branch whose name starts with `muse-`.
2. Commit a change under `lib/`, `test/`, `android/`, `assets/`, `tool/`, or to
   `pubspec.yaml`, `pubspec.lock`, `analysis_options.yaml`, `l10n.yaml`, or the
   workflow file itself, and push the branch. A documentation-only push starts
   nothing, on purpose.
3. Add `[emulator]` to the commit message when you also want the Android
   emulator integration tests. They are the slow job, so they are opt-in.
4. Read the run, fix what is red, push again. A newer push cancels the older
   run for the same branch.

`workflow_dispatch` is declared in the file but GitHub only offers it once the
file exists on the default branch (`claude-dev`). Until this branch is merged,
a push is the only way to start a run, and that is fine.

## What each job tells you

- **Analyze and test (0..3).** Shard 0 runs `flutter analyze`, then
  `tool/check_l10n.py`, `tool/third_party_licenses.py --check`,
  `tool/check_file_size.py` and `tool/check_data_safety.py`, then `test/unit`.
  All four shards split `test/widget` between them. A red shard names the
  failing test in its log; the other shards still finish, so you see the whole
  picture in one run.
- **Build QA APK.** A profile (AOT) APK signed with the shared CI QA key, so it
  installs over an earlier QA build. It is uploaded as the
  `muse-qa-apk-<branch>` artifact and kept for 14 days. It is never a release
  and never a store build.
- **Screens (ar, en, de, hi-IN).** The main tabs on a 412dp phone. Arabic
  covers RTL, German covers long words, Hindi covers a tall script. An
  overflowing or cut-off layout fails the job, and the pictures are attached
  either way as `screens-<tag>`, so you can look before you guess.
- **Goldens compare (ar, en).** A pixel comparison against
  `test/golden/goldens/`. Red here means a screen changed. That is often the
  point of your change, so read the `golden-diff-<tag>` artifact and decide
  whether the change is the one you meant. Don't silence it by deleting a test
  or loosening a tolerance. Reference images are rewritten on `claude-dev`
  only.
- **Integration tests.** The real app on an Android 14 emulator: encrypted
  database, platform channels, notifications. Opt-in with `[emulator]`.

## Reading a run without the web UI

The token lives in the Secure Vault and reaches GitHub through the
`custom.github-push` connection, which is registered for `api.github.com`.
That means plain `git push` over HTTPS and an unauthenticated `gh` won't carry
the credential; agents talk to the REST API through the connector helper
instead, and the credential itself is never printed, stored in a file, or put
in a command argument. If you do have an authenticated `gh`, the equivalent
commands are:

```bash
gh run list --branch muse-ci --limit 5
gh run watch <run-id> --exit-status
gh run view <run-id> --log-failed
gh run download <run-id> --name screens-ar --dir ./screens-ar
```

Through the API, the same reads are
`GET /repos/{owner}/{repo}/actions/runs?branch=<branch>`,
`.../actions/runs/{id}/jobs`, `.../actions/jobs/{id}/logs` and
`.../actions/runs/{id}/artifacts`, with the artifact zip at
`.../actions/artifacts/{id}/zip`. Pushes go through the Git Data API
(blobs, tree, commit, ref), which is how the earlier `muse-l10n` commits
reached GitHub.

## Why a separate workflow, and not wider triggers

Widening the existing triggers looked cheaper and wasn't safe:

- `df-goldens.yml` checks out a hard-coded `ref: claude-dev`, asks for
  `contents: write`, and pushes rewritten reference images back to
  `claude-dev`. A `muse-*` trigger there would have built `claude-dev` instead
  of the pushed branch, and could have written to it.
- `android-apk-ci.yml` can publish a QA pre-release, and every existing
  workflow ends with an alert job that opens or closes a GitHub issue. Agent
  branches shouldn't publish anything or notify anybody.
- `android-apk-ci.yml` ignores `**/*.md` and `.github/workflows/df-*.yml`, and
  `df-screens.yml` requires `lib/**` or `test/_preview/**`, so pushing a
  workflow file alone wouldn't reliably have started anything.

So `df-muse-ci.yml` mirrors their steps, versions and checks, keeps
`contents: read` for every job, lists its own file among the paths that start
a run, and leaves the originals untouched.

## What not to touch

- `android-release.yml`, `main`, `claude-dev` and any `release/*` branch.
  Releases come from Omran's device, and `claude-dev` belongs to Codex/Astra.
- The golden reference images, from an agent branch. Compare here, rewrite
  there.
- A failing check, by weakening it. Fix the code, or prove the failure is
  older than your work and say so with the run that shows it.

## Known state when this was written (2026-12-21)

CI was already red on the base commit, before any of this work. Android APK CI
failed on `claude-dev` at `7ffe45d` (run 49456400639, 2026-12-15) and again at
`0e7fc01` (run 50422415471, 2026-12-19), both times in the same place: shard 0
on the unit tests, shards 1 and 3 on the widget tests, with shard 2 and the
APK build green. The screens and goldens runs on `7ffe45d` were green
(49456400744 and 49456400582). Treat a red test shard as something to read,
not as proof that you broke it, and don't claim green you haven't seen.
