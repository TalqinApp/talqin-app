# Talqin App

Talqin follows your Quran recitation word by word and shows your mistakes. This is its app, in Flutter: for Android,
for Windows and Linux, for iPhone (not released yet), and in the browser at [web.talqin.app](https://web.talqin.app). It is free.

It talks to the [Talqin API](https://github.com/TalqinApp/talqin-api). The riwayah is Warsh from Nafi, by the path of
al-Azraq, for now.

## What it does

- **Following**: the Mushaf page follows your voice and turns by itself. It runs on your own device, without internet
  once the model is downloaded (26 MB).
- **Find an ayah**: recite a few words, and the app finds where they are.
- **Mistake detection**: the missed words, the wrong letters and the wrong tashkeel are marked. Tap a word to see the
  right one. This one needs the server: your voice is sent to it. (Closed for now, opening soon.)
- **Memorization**: plans with a small lesson a day, reviews, and challenges.
- **Reading and listening**: several Mushafs, reciters, look-alike ayahs, bookmarks.
- **Learning**: tafsirs, reasons of revelation, word meanings, tajweed books, poems, hadiths, and the daily adhkar.
- **Daily wird** and statistics.

## An account

An account is free and optional, with Google or with an email and a password. Without one you can read, listen, follow
your recitation and find an ayah. Memorization plans, challenges, the wird, statistics and mistake detection need one; what
you do is kept with it, on all your devices.

## Run it

You need Flutter 3.47 or newer, and talqin-api beside this folder (the app uses its `packages/tracker_dart`):

```bash
git clone https://github.com/TalqinApp/talqin-api.git
git clone https://github.com/TalqinApp/talqin-app.git
cd talqin-app
flutter pub get
flutter run --profile          # on a connected phone (a debug build is much slower)
```

Your own build does not have three things that are only in ours: the reciters' audio, the pages of the Shathili Mushaf,
and signing in. Without signing in, it opens with no account: you can read, follow and find an ayah, but the plans, the
challenges, the wird, the statistics and mistake detection ask for one. To have accounts, add your own Firebase project:
[docs/release.md](docs/release.md), with the release builds and Google Play.

If you publish a changed version, please give it its own name, application id and server: ours is one small server.

## Settings

Given when building, with `--dart-define=NAME=value`:

| Setting | What it does |
| --- | --- |
| `TALQIN_API` | The API's address (default `https://core.talqin.app`). One on this computer: `http://localhost:8000`, after `adb reverse tcp:8000 tcp:8000` |
| `TALQIN_AUDIO` | Where the reciters' audio is |
| `TALQIN_UPDATES` | Where the app asks for its newest version |
| `TALQIN_DESK_API_KEY`, `TALQIN_DESK_CLIENT_ID`, `TALQIN_DESK_CLIENT_SECRET` | Signing in on a computer ([docs/release.md](docs/release.md)) |
| `TALQIN_CONTACT` | Where the "contact us" messages are sent |
| `TALQIN_PLAY=true` | The Google Play build: no link to the page that takes donations |
| `TALQIN_FAKE_MIC=name.f32` | Testing: the app hears this file (16 kHz float32, in the app's files folder on the phone) instead of the microphone |
| `TALQIN_AUTOSTART=follow` | Testing: starts reciting at once (`follow`, or `memorize` for mistake detection) |
| `TALQIN_AUTOSTOP=200` | Testing: stops after that many seconds |
| `TALQIN_DEBUG=true` | Testing: writes every message and marker move to the log |

## Where things are

| Folder | What is in it |
| --- | --- |
| `lib/app.dart` | The pages and their addresses |
| `lib/ui/screens/` | The screens, one file each |
| `lib/ui/mushaf/` | The Mushaf pages, the marker, the mistakes' colours |
| `lib/recite/` | The microphone, the model and the tracker on the device, the reciters' playback |
| `lib/data/` | The settings, the account and its sync, the plans, the wird, the Mushafs, the downloads |
| `lib/l10n/` | Every text: `app_ar.arb` (the template) and `app_en.arb`. A new language is one more file |
| `assets/` | The Quran's text, the fonts, the tafsir, and their licences |
| `windows/` | The Windows app's window |
| `tool/linux/` | The Linux app's window, its build and its packages |
| `web_ear/`, `web/` | The browser's version of the model and the tracker |
| `tool/` | Scripts that make the data, the icons and the web build |

Each file says at its top what it does.

The Dar Al-Maarifah Mushaf is in the code but switched off, and its files are not here, until its publisher's written
permission.

## The Windows version

On Windows, with Visual Studio's C++ build tools (or Visual Studio) and [Inno Setup 6](https://jrsoftware.org/isinfo.php)
for the installer:

```powershell
powershell -ExecutionPolicy Bypass -File tool\windows\build.ps1            # build\windows\Talqin-Setup-<version>.exe
```

The same app, with what a computer has: two pages side by side in a wide window, full screen (F11), the arrows to turn the
pages, Space to start and stop reciting, H to hide the text, Esc to go back. No vibration there.

## The Linux version

On Linux (64-bit), with Docker, ImageMagick and rsync:

```bash
tool/linux/build.sh            # build/linux/: .deb, .rpm, .pkg.tar.zst and .tar.gz
```

The same as on Windows, without reminders. More in [docs/release.md](docs/release.md).

## The browser version

```bash
bash tool/build_web_ear.sh     # only after a change in web_ear/ or in talqin-api's packages/tracker
bash tool/build_web.sh         # build/web
```

## Tests

```bash
flutter analyze
flutter test test/plans_test.dart                                          # one file at a time is safest
TALQIN_TEST_DATA=assets/riwayat/warsh flutter test test/screens_test.dart  # every screen; TALQIN_SHOTS=<folder> keeps the pictures
```

## AI, not a teacher

Mistake detection is an artificial intelligence model that may make mistakes. It is for assistance only and must not be
relied upon. It is not a replacement for a proficient, authorized teacher, because the Quran is only received through
oral transmission (mushafahah).

## Credits

- The Quran's text and font: [King Fahd Glorious Quran Printing Complex](https://qurancomplex.gov.sa)
- The pages of the Shathili Mushaf: [mushaf-shathili](https://github.com/neon-x-hub/mushaf-shathili)
- The model on the device: [sherpa-onnx](https://github.com/k2-fsa/sherpa-onnx) and ONNX Runtime
- The basmala of the loading screen: ["Bismillah.svg"](https://commons.wikimedia.org/wiki/File:Bismillah.svg) by
  Frater5, CC BY-SA 3.0
- The tafsirs, the hizbs, the look-alike ayahs, the cities and the rest: [NOTICE](NOTICE) and `assets/licenses/`

## Licence

[AGPL-3.0](LICENSE): use it, change it and share it; a changed version offered to others must share its code too. The
name "Talqin" and its logo are not included. The Quran's text, the fonts, the tafsirs and the models belong to others,
under their own terms: [NOTICE](NOTICE).

To help: [CONTRIBUTING.md](CONTRIBUTING.md). A security problem: [SECURITY.md](SECURITY.md).
