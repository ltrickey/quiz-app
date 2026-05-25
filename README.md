# quiz_app

A Flutter quiz app for creating and taking quizzes.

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

## Firebase Emulator Setup

This app uses the Firebase Auth emulator for local development. No live Firebase project or internet connection is required.

### Start the emulators

From the `quiz_app/` directory (where `firebase.json` lives):
```bash
firebase emulators:start --only auth
```

The emulator UI will be available at `http://127.0.0.1:4000/auth` where you can inspect created accounts.

### Configure the app for your device

The emulator host in `lib/main.dart` must match how your device reaches your development machine:

**Android emulator** (e.g. Pixel in Android Studio):
```dart
await FirebaseAuth.instance.useAuthEmulator('localhost', 9099);
```
Flutter automatically remaps `localhost` to `10.0.2.2` for the Android emulator.

**Physical Android device** (connected via USB or Wi-Fi):

Copy `local.env.example` to `local.env` and set your machine's local Wi-Fi IP:
```
EMULATOR_HOST=192.168.x.x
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

Your device and development machine must be on the same Wi-Fi network. The emulator is already bound to `0.0.0.0` so it accepts connections from the local network.

### Credential security

Do **not** commit `google-services.json` or `lib/firebase_options.dart` to version control — these files contain Firebase client credentials. Add them to `.gitignore` and submit them separately as part of your assignment.

## Running the App

Make sure the Firebase emulator is running first, then start an Android emulator or connect a device and run:

```bash
flutter run
```

Or run directly from Android Studio by opening the project and pressing the green play button.

## Testing

Run all tests:
```bash
flutter test
```

You should be able to sign up and sign in via the drawer menu. Quiz data (create, take, view attempts) persists locally via SQLite and survives app restarts.
