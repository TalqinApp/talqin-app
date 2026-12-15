# Release builds

What a build of your own needs beyond `flutter run`.

## Building

```bash
# APKs, one for each kind of phone (build/app/outputs/flutter-apk/)
flutter build apk --release --target-platform android-arm,android-arm64 --split-per-abi
# Google Play (build/app/outputs/bundle/release/app-release.aab)
flutter build appbundle --release --dart-define=TALQIN_PLAY=true
```

- Talqin's own builds add `--dart-define-from-file=storage.json` (never in git, made by `tool/hide_storage.py`): the
  addresses of the reciters' audio and of the Shathili Mushaf's pages.
- The version is in `pubspec.yaml` and in `appVersion` (`lib/data/settings.dart`): raise both.
- An iPhone build needs a Mac with Xcode, or a cloud build service.
- Builds use https only, but for `localhost`.

## Signing

`android/key.properties` (never in git) points to the release keystore; without it, a release build uses this
computer's debug key. Android installs an update only over an app signed with the same key: keep a copy of the keystore
and its passwords.

## Signing in

With Google, or an email and a password, through Firebase:

- `android/app/google-services.json` from your Firebase console (never in git). Without it the app builds, and the
  account page says that signing in is not available.
- Google lets a build sign in only when its key's SHA-1 is in the Firebase project: the release key's, the debug key's
  (`./gradlew signingReport` in `android/`), and Google Play's own (Play Console, App integrity).
- Email and password: turned on in Authentication, Sign-in method, with email enumeration protection on. The account
  counts once its email is confirmed, at a known provider (talqin-api's `talqin/core/email_rules.py`).
- The browser version: `web/firebase.env` (`TALQIN_FIREBASE_API_KEY`, `TALQIN_FIREBASE_APP_ID`,
  `TALQIN_FIREBASE_SENDER_ID`).
- The server must name the same Firebase project (`FIREBASE_PROJECT`).

## A newer version

At each opening the app asks Talqin's backend for the newest release, and shows what it brings, with a button to the
store and a "later" button. It shows again at each opening until the app is updated (`lib/data/updates.dart`). Announce
a version only once the store has it.

Google Play's texts, answers and pictures: `store/listing.md`.
