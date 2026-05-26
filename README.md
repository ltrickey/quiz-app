# quiz_app

A Flutter quiz app for creating and taking quizzes. Quizzes and attempts can be stored locally (SQLite via Floor) or in the cloud (Firebase Data Connect with PostgreSQL). Users authenticate via Firebase Auth to enable cloud storage.

## Prerequisites

- [Flutter SDK](https://docs.flutter.dev/get-started/install) (stable channel)
- [Android Studio](https://developer.android.com/studio) with the following SDK tools installed:
    - Android SDK Command-line Tools
    - Android Emulator
- [Node.js](https://nodejs.org/) (for Firebase CLI)
- [Firebase CLI](https://firebase.google.com/docs/cli): `npm install -g firebase-tools`

## Setup

1. Install Flutter dependencies:
```bash
flutter pub get
```

2. Verify your environment:
```bash
flutter doctor
```
All items should show `[✓]` before running the app.

## Testing - Firebase Emulator Setup

This app uses the Firebase Auth and Data Connect emulators for local development. No live Firebase project or internet connection is required to run the full feature set.  Because of this, there is no need to have a .firebaserc file, and firebase.json only holds emulator specific data, no api keys.

### Start the emulators

From the `quiz_app/` directory (where `firebase.json` lives):
```bash
firebase emulators:start --only auth,dataconnect
```

The emulator UI will be available at `http://127.0.0.1:4000` where you can inspect created accounts and query the local database.

#### Persist emulator state across restarts

By default, the Auth emulator loses all accounts when stopped. To keep your test accounts between sessions:

```bash
# First run — save state on exit
firebase emulators:start --only auth,dataconnect --export-on-exit=./emulator-data

# Subsequent runs — restore and save
firebase emulators:start --only auth,dataconnect --import=./emulator-data --export-on-exit=./emulator-data
```

Add `emulator-data/` to `.gitignore` to avoid committing it.

> **Note:** If you restart the emulator without `--import`, you must sign out and sign back in — the Flutter app caches your token locally but the emulator no longer recognizes it.

### Configure the app for your device

The emulator host in `lib/main.dart` must match how your device reaches your development machine:

**Android emulator** (e.g. Pixel in Android Studio):

No configuration needed — `localhost` is the default and Flutter remaps it to `10.0.2.2` automatically for Android emulators.

**Physical Android device** (connected via USB or Wi-Fi):

Copy `local.env.example` to `local.env` and set your machine's local Wi-Fi IP:
```
EMULATOR_HOST=xxx.xxx.x.x
```
Then run the app with:
```bash
flutter run --dart-define-from-file=local.env
```

`local.env` is gitignored so your IP is never committed. To find your IP:

| OS | Command |
|----|---------|
| macOS | `ipconfig getifaddr en0` |
| Linux | `hostname -I` |
| Windows | `ipconfig` (look for "IPv4 Address" under your Wi-Fi adapter) |

Your device and development machine must be on the same Wi-Fi network. Both emulators are already bound to `0.0.0.0` so they accept connections from the local network.

## Features

- **Create quizzes** — add a title, description, optional time limit, and multiple-choice questions
- **Take quizzes** — timed or untimed, with an immediate score summary on completion
- **View past attempts** — see score, time taken, and per-question results for each attempt
- **Local storage** — quizzes and attempts saved to an on-device SQLite database (no account needed)
- **Cloud storage** — sign in to save quizzes and attempts to Firebase Data Connect (PostgreSQL); cloud attempts are filtered to the signed-in user
- **Save toggle** — when signed in, the New Quiz page shows a "Save to Cloud" toggle to choose where the quiz is stored

## Running the App

Make sure the Firebase emulators are running first, then start an Android emulator or connect a device and run:

```bash
flutter run
```

Or run directly from Android Studio by opening the project and pressing the green play button.

For a physical device with a custom emulator host:
```bash
flutter run --dart-define-from-file=local.env
```

## Testing

Run all tests:
```bash
flutter test
```
