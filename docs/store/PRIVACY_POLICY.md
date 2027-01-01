# Deep Focus — Privacy Policy

_Draft, not published. Before publication the owner must set the effective
date and a public contact email, host this on a public HTTPS page (not a
PDF, no login, worldwide), link it in Play Console and inside the app, and
re-check every line against the final AAB merged manifest. Corrected
2026-12-31 against claude-dev ecc011fa: app name Deep Focus (not FUTURE
2035), no AccessibilityService / installed-apps claims (absent from the
current manifest), foreground service, Do Not Disturb and content downloads added._

Effective date: [OWNER: set on release]
Contact: [OWNER: public contact email]

Deep Focus is a local-first productivity and language-learning app. This
policy describes what the app does with your data.

## Data you enter stays on your device
Tasks, projects, calendar events, notes, flashcards, voice recordings you
make for your cards, review history, goals, habits, focus sessions and
settings are stored in a database on your device, encrypted at rest; its
key is kept in Android secure storage. There is no account, no sign-in and
no cloud sync. Android cloud auto-backup of app data is disabled.

## Advertising (Google AdMob)
The app shows one banner ad served by Google AdMob (Google Mobile Ads
SDK). To show and measure ads and prevent fraud, Google may collect device
identifiers (such as the Android advertising ID), IP address, approximate
location derived from it, and ad interactions, under Google's privacy
policy (https://policies.google.com/privacy) and how Google uses
information from apps (https://policies.google.com/technologies/partner-sites).
- Where the law requires it (for example the EEA, UK and Switzerland),
  Google's consent form is shown before any ad is requested.
- You can reset or delete your advertising ID, or opt out of personalized
  ads, in Android settings.
- The ads SDK never receives your tasks, notes, flashcards or other content.
The app contains no analytics, crash-reporting or tracking SDKs of its own.

## Optional AI assistant (off by default)
On-device assistant tools run locally. The optional cloud summary works
only if you enable it and enter your own HTTPS endpoint and API key. Only
https:// endpoints are accepted. Before a note's text is sent, the app asks
for your consent; declining sends nothing. Your API key is stored in
Android secure storage, never in backups or logs. The provider you choose
processes the text under its own privacy policy.

## Language content downloads
Language packs, word media and similar learning content are downloaded
over HTTPS from the project's public GitHub repository when you open or
refresh that content. The request carries no account, no identifier we
assign, and none of your tasks, notes or cards; like any web request,
the hosting service sees your IP address and standard request details
under its own privacy policy. Downloaded content is stored on your
device and can be removed in the app.

## Backups you create
Backups are files you export yourself, encrypted with a password you
choose. The app cannot recover a lost backup password. You decide where
the file is saved or shared.

## Permissions and why
- Notifications: task, event, habit, review and focus alerts, requested
  only after you start a focus session or enable reminders.
- Exact alarms (Android 12 and older only): on-time reminders; newer
  Android versions use inexact reminders.
- Run at startup: restores scheduled reminders after a restart.
- Vibration: focus and reminder alerts.
- Do Not Disturb access (optional, granted by you in system settings):
  sets priority-only mode during focus sessions and restores your
  previous mode.
- Foreground service (media playback): nature sounds you start keep
  playing with the screen off, with pause/stop in the notification. The
  built-in sounds are nature recordings and generated noise. If you pick
  your own audio file to play under them, the file stays on your phone
  and is never copied or uploaded.
- Microphone (only when you tap Record on a flashcard): recordings are
  stored only in the app's encrypted database and in backups you create;
  never uploaded.
- Internet: banner ads, language content downloads, and the optional
  cloud assistant described above.
- Advertising ID (added by the Google Mobile Ads SDK): ads, measurement,
  fraud prevention by Google.
- Text-to-speech: flashcards can be read aloud by the speech engine
  already installed on your device.

## Deleting your data
Settings → data management lets you erase all data in the app.
Uninstalling the app removes its database and keys. There is no account
to delete.

## Children
The app is a general productivity and learning tool and is not directed at
children.

## Changes
Changes to this policy will be published with the app update that
introduces them, with a new effective date above.
