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
  address of Talqin's own storage (the reciters' audio, the Shathili Mushaf's pages, the books, the tafsirs). Without it,
  the app takes them from their copy on Hugging Face (`tool/mirror_files.sh` puts them there: run it after adding files).
- The version is in `pubspec.yaml` and in `appVersion` (`lib/data/settings.dart`): raise both.
- An iPhone build needs a Mac with Xcode, or a cloud build service.
- Builds use https only, but for `localhost`.

## Signing

`android/key.properties` (never in git) points to the release keystore; without it, a release build uses this
computer's debug key. Android installs an update only over an app signed with the same key: keep a copy of the keystore
and its passwords.

## Signing in

With Google, or an email and a password, through Firebase:

- `android/app/google-services.json` from your Firebase console (never in git). Without it the app builds and opens
  with no account; with it, the app offers one when it first opens.
- Google lets a build sign in only when its key's SHA-1 is in the Firebase project: the release key's, the debug key's
  (`./gradlew signingReport` in `android/`), and Google Play's own (Play Console, App integrity).
- Email and password: turned on in Authentication, Sign-in method, with email enumeration protection on. The account
  counts once its email is confirmed, at a known provider (talqin-api's `talqin/core/email_rules.py`).
- The browser version: `web/firebase.env` (`TALQIN_FIREBASE_API_KEY`, `TALQIN_FIREBASE_APP_ID`,
  `TALQIN_FIREBASE_SENDER_ID`).
- A computer: Firebase's own Windows library is for trying an app only, so the app asks Firebase's web addresses itself,
  and Google's page opens in the reader's browser (`lib/data/desk_auth_io.dart`). It needs, in the project's Google Cloud
  console, an OAuth client of the type "Desktop app" and an API key limited to the Identity Toolkit API and the Token
  Service API. In `desk.json` (never in git), given to the build:
  `{"TALQIN_DESK_API_KEY": "...", "TALQIN_DESK_CLIENT_ID": "...", "TALQIN_DESK_CLIENT_SECRET": "..."}`
- The server must name the same Firebase project (`FIREBASE_PROJECT`).

## Windows

On Windows 10 or 11 (64-bit), with Flutter, Visual Studio's C++ build tools ("Desktop development with C++") and Inno
Setup 6:

```powershell
powershell -ExecutionPolicy Bypass -File tool\windows\build.ps1 -Defines storage.json,desk.json
```

- It writes `build\windows\Talqin-Setup-<version>.exe` and its SHA-256. The installer asks for no administrator's
  password, and installs over an older version.
- It is not signed: Windows may say "Windows protected your PC". The reader chooses "More info", then "Run anyway".
- What the reader has is in `%APPDATA%\TalqinApp\Talqin`, and stays after an uninstall.
- Firebase's plugins are left out of the build (`windows/CMakeLists.txt`).
- Reminders: Windows shows them at their time, the app closed too, up to the last one planned when it was last open.
  Windows drops those of an app that never showed a notification itself, so the first start shows a silent one
  (`windows/runner/notices.cpp`). The uninstaller cancels the planned ones.

## Linux

On Linux (64-bit Intel or AMD), with Flutter, Docker, ImageMagick (`magick`) and rsync:

```bash
tool/linux/build.sh storage.json desk.json
```

- It writes four packages of the same app in `build/linux/`: `.deb` (Debian, Ubuntu, Mint), `.rpm` (Fedora, openSUSE),
  `.pkg.tar.zst` (Arch, Manjaro) and `.tar.gz` (any other: its `install.sh` adds the app to the menu).
- The app is built in a container of an older system (`tool/linux/Dockerfile`), so it runs on that system and on newer
  ones.
- Its window and project files are in `tool/linux/project/`, put in place as `linux/` in the script's own folder: with a
  `linux/` folder here, Flutter would make links that some disks cannot hold.
- The books' pages are drawn by PDFium (`lib/platform/book_file_linux.dart`), which the script downloads and checks.
  Test it: `TALQIN_PDFIUM=<libpdfium.so> TALQIN_PDF=<a pdf> flutter test test/book_linux_test.dart`.
- There are no reminders on Linux: nothing there shows one while the app is closed.
- What the reader has is in `~/.local/share/app.talqin.Talqin`, and stays after an uninstall.

## A newer version

At each opening the app asks Talqin's backend for the newest release, and shows what it brings, with a button to the
store (on a computer, to the installer's download) and a "later" button. It shows again at each opening until the app is updated (`lib/data/updates.dart`). Each system
has its own release: announce a version only once its store, or its download, has it.

Google Play's texts and pictures: `store/`.
