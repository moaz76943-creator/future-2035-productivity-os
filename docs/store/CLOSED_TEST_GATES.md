# Deep Focus — closed-test gates, up to the Play door

Prepared 2026-12-31 (Asia/Amman) against `claude-dev`
`1a27ed9f2632737b2544c49291639f2895da342c`, verified live before this
file was written. **Preparation only: nothing is uploaded, published,
paid for, or messaged.** Companion drafts: `STORE_LISTING.md`,
`PRIVACY_POLICY.md`, `DATA_SAFETY.md` in this folder; the Arabic
tester pack (plan, ready messages, tracker) lives outside the repo
with the owner.

## Verified ready (measured, not assumed)

| Item | State | Evidence |
|---|---|---|
| Store icon | PASS | `icon_512.png` 512×512 RGB, 262,995 bytes (Play limit 1024 KB) |
| Feature graphic | PASS | `feature_graphic.png` 1024×500 RGB, no alpha, 272,769 bytes |
| Phone screenshots | PASS | en 8 + ar 8, each 1080×1920 RGB, no alpha, 311,675–1,490,363 bytes; `python3 tool/store_assets.py check` → `STORE ASSETS OK` (18/18) |
| Listing text en/ar | PASS draft | Title 10/30 chars; short en 70/80, ar 67/80; 81 languages/dialects; no guard/black-clock claims |
| Privacy + data safety drafts | PASS draft | Corrected 2026-12-31; no AccessibilityService claims; FGS/DND/content downloads declared |
| applicationId | PASS | `com.deepfocus.study` (`android/app/build.gradle.kts`) |
| targetSdk | PASS by source | `maxOf(36, flutter.targetSdkVersion)`, compileSdk ≥37; Play requires API 36+ for new apps since 2026-08-31 — re-confirm from the merged AAB |
| Ads declaration | PASS draft | One AdMob banner (`google_mobile_ads`, `BottomBannerAdWidget`, UMP consent before any request, suppressed in lessons/focus/cards); Console answer: contains ads = **Yes** |
| App access | PASS draft | No account, no sign-in, nothing behind credentials |
| In-app purchases / payments | PASS by source | No billing dependency or purchase code in `pubspec.yaml`/`lib` |
| Health features | PASS draft | No health-data access; habits/insights are the user's own records (sleep timer is a playback timer) |

Screenshot caveat: the sample content shows a fixed test date
(2026-11-16) from the screenshot harness; the screens themselves are
the current UI. Compare against a real-device capture before
submission (owner step; device behaviour is UNKNOWN until then).

## Manifest / permissions audit (source manifest, 2026-12-31)

Declared: `INTERNET`, `AD_ID`, `ACCESS_NOTIFICATION_POLICY` (optional
Do Not Disturb, granted in system settings), `POST_NOTIFICATIONS`
(runtime, after a user action), `VIBRATE`, `RECORD_AUDIO` (only on
Record tap, stays on device), `FOREGROUND_SERVICE` +
`FOREGROUND_SERVICE_MEDIA_PLAYBACK` (user-started nature sounds),
`RECEIVE_BOOT_COMPLETED`, `SCHEDULE_EXACT_ALARM` capped at API 32
(no `USE_EXACT_ALARM`). Queries: TTS, launcher, process-text.
`allowBackup=false`. One exported activity (launcher + JSON
view/send), widgets and tile exported as their APIs require,
`SoundscapeService` not exported, type `mediaPlayback`.

Absent, so **not** to be declared: AccessibilityService, location,
contacts, camera, broad storage, `QUERY_ALL_PACKAGES`, SMS/call log.
Final Console answers must be re-derived from the **merged AAB
manifest** — SDKs (AdMob and others) can add permissions the source
manifest does not show. That check happens on the signed bundle,
before upload, and any difference updates `DATA_SAFETY.md` first.

Known stale comment (app-code owner's fix, not a store blocker): the
manifest comment says the network is used "only" by the optional
assistant; language content packs and word media also download over
HTTPS from the project's GitHub repository. The privacy policy and
data-safety draft already declare those downloads.

## Declarations to enter in Play Console (draft answers)

- Contains ads: **Yes**. Data safety: per `DATA_SAFETY.md` (AdMob
  device IDs / approximate location / interactions / diagnostics;
  optional assistant and content downloads as written there).
- Privacy policy URL: **missing** — owner hosts `PRIVACY_POLICY.md`
  on a public HTTPS page (not a PDF, no login), sets effective date
  and contact email, and the same URL is linked inside the app
  (Settings currently shows a privacy statement but no hosted URL;
  adding the link is an app-code change once the URL exists).
- Target audience: owner decision; draft recommendation 18+ only,
  not directed at children (selecting children triggers Families
  policy and ads restrictions).
- Content rating: truthful questionnaire in Console; resulting
  rating UNKNOWN until completed.
- Health apps: "doesn't provide any health features" (confirm).
- Financial features: none. Government app: no. News app: no.
- Foreground service `mediaPlayback`: declaration + demo video
  showing the user starting nature sounds, playback continuing with
  the screen off, pause/stop from the notification. Draft impact
  text is in `STORE_LISTING.md`. Video is the owner's to record on
  a real device; no video exists yet.
- Exact alarm: only ≤API 32; confirm Console asks for no
  declaration on the AAB.
- Category (Productivity recommended vs Education), tags (≤5, from
  Console's list), price (free drafted), countries, developer name,
  public contact email: owner decisions, not invented here.
- Tablet screenshots: none; optional, 4+ recommended only if
  tablets are targeted (owner decision). Preview video: optional,
  none prepared (if added: no music, project rule).

## The 12 testers / 14 days rule — applicability UNKNOWN

Official rule (Play Console Help, re-checked 2026-12-31):
**personal** developer accounts **created after 2023-11-13** must run
a closed test with at least **12 testers opted in continuously for
the preceding 14 days** before applying for production access;
leaving breaks a tester's streak, internal testing does not count,
and Google reviews the application (usually ≤7 days).
https://support.google.com/googleplay/android-developer/answer/14151465

Whether this applies to the owner's account is **UNKNOWN** until he
checks Play Console (account type + creation date). Plan as if it
applies: recruit 18–20 real testers (dropout buffer), real devices
and Google accounts, no fake accounts, no paid tester services.

## Ordered gates before any upload

1. Owner confirms the Play account: exists? personal or
   organization? created when? identity verified? If none: the
   one-time USD 25 registration fee and identity check are his
   alone, only on his explicit order (spending gate).
2. Owner decisions: category, audience, price, countries, developer
   name, public contact email, tablet targeting.
3. Owner hosts the privacy policy (HTTPS, effective date, contact)
   and approves listing/privacy/data-safety text as final.
4. App-code owner adds the hosted privacy URL inside the app
   (Settings), fixes the stale manifest network comment; CI green.
5. Owner records the FGS `mediaPlayback` demo video on a real
   device and compares store screenshots against the real device.
6. Signed APK + AAB are built on GitHub by the existing
   `android-release.yml` workflow (owner order 2027-01-01), which
   uses the same upload key from repository secrets and fails if
   the certificate fingerprint differs from the expected one.
   versionName comes from `pubspec.yaml` (`668.0.0+41477`); the
   workflow stamps versionCode 41402 + run number, higher than
   any previous release build. targetSdk ≥36 is confirmed from
   the built bundle before upload.
7. Merged-manifest audit of that AAB; update `DATA_SAFETY.md` and
   declarations if SDKs added anything; only then upload.
8. Complete App content declarations (list above), store listing
   with the assets in this folder, then create the closed track
   with the tester list (emails or Google Group, with consent).
9. Send opt-in invites only after the closed track is accepted and
   the link is live; keep ≥12 testers opted in continuously for
   14 days with daily use and feedback; read the pre-launch report
   and fix blockers with a new build (updates do not reset opt-in).
10. Apply for production access with the testing evidence
    (continuity, feedback themes, changes made). Production stays
    locked until Google approves, if the rule applies.

## Owner-only steps (nobody else can do these)

Play account and any fee; identity verification; category/audience/
price/countries/developer-name/contact decisions; privacy hosting,
effective date and contact email; FGS demo video; real-device
screenshot comparison; the upload itself
(or explicit delegation of the upload); recruiting testers and
sending invites; production-access application.

## Explicitly not done here

No Play upload, no track created, no account created, no spending,
no tester contacted, no `main` / `release/play-store` touched.
`android-release.yml` is dispatched (not edited) on the owner's
2027-01-01 order to build the signed APK + AAB on GitHub. Naturalness of translations,
TalkBack, and real-device behaviour remain UNKNOWN.
