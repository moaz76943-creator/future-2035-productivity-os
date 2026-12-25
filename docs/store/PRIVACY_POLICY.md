# FUTURE 2035 / Deep Focus — Privacy Policy

**Effective date: 25 December 2026**

FUTURE 2035 (Deep Focus) is a local-first productivity app. This policy describes what the app does with your data, based on the current source code.

## Data you enter stays on your device
Tasks, projects, calendar events, notes, flashcards, review history, goals, habits, focus sessions, voice recordings and settings are stored in a database on your device. The database is encrypted at rest (SQLCipher-compatible encryption via `sqlite3mc`); its key is kept in Android's secure storage (`flutter_secure_storage`). There is no account, no sign-in and no cloud sync by the developer.

## Advertising (Google AdMob)
The app displays banner advertisements using the Google Mobile Ads SDK (AdMob). Per Google's official disclosure, the SDK automatically collects and shares:
- Approximate location (derived from your IP address)
- App interactions (app launches, taps, video views)
- Diagnostics (performance data such as launch time, hang rate, energy usage, and related crash logs)
- Device or other IDs (Android advertising ID, app set ID)

This data is collected and shared for advertising or marketing, analytics, and fraud prevention, security and compliance. All such data is encrypted in transit. A Google UMP consent form is shown where required (EEA/UK/Switzerland) before any ad request. You can reset or limit the advertising ID in your Android system settings. The developer does not collect or control this data independently.

## Optional AI assistant (off by default)
The on-device assistant tools run locally. The optional cloud summary works only if **you** enable the assistant and enter your own HTTPS endpoint and API key:
- Only `https://` endpoints are accepted.
- Before a note's text is sent, the app asks for your consent; declining sends nothing.
- Your API key is stored in Android secure storage, never in backups or logs.
- The provider you choose processes the text under its own privacy policy. The developer does not store or access data sent to your chosen endpoint.

## Backups you create
Backups are files you export yourself. They are encrypted with a password you choose (Argon2id key derivation, AES-256-GCM). The app cannot recover a lost backup password. You decide where the file is saved or shared. Android cloud auto-backup of app data is disabled (`allowBackup=false`).

## Permissions and optional features
- **Notifications** (Android 13+, asked only when you start a focus session or turn on reminders): task, event, habit, review and focus alerts.
- **Exact alarms**: Limited to Android 12 and older; newer versions use inexact allow-while-idle alarms.
- **Run at startup**: restores scheduled reminders after a restart.
- **Vibration**: focus and reminder alerts.
- **Internet**: used by AdMob and the optional cloud assistant.
- **Microphone** (asked only when you tap Record on a flashcard): voice recordings stored only in the encrypted database on your device (and in backups you create); never uploaded.
- **Do Not Disturb**: Optional; you grant access in system settings so the app can set priority-only mode during focus and restore it afterwards.
- **Foreground service**: For nature sounds that continue playing with the screen off.
- **Accessibility service (optional distraction guard)**: Off by default. After prominent in-app disclosure and your explicit enablement in system Accessibility settings, it reads only the package name of the foreground app (and, if you enable the option, known short-video view IDs) in order to pause apps you selected. No text, screen content, or other personal data is read, stored, or transmitted.
- **Text-to-speech**: Flashcards can be read aloud by the speech engine already installed on your device.

## Data deletion
You can erase all app data in-app. Uninstalling the app removes its database and keys. AdMob data is controlled by Google.

## Children
The app is a general productivity tool and is not directed at children under 13. We do not knowingly collect personal information from children.

## Changes
This policy may be updated. The latest version is published with the app and in the repository.

## Contact
For privacy questions, open an issue on the GitHub repository: https://github.com/moaz76943-creator/future-2035-productivity-os

By using the App, you agree to this policy.
