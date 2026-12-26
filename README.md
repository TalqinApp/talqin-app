<p align="center">
  <img src="docs/images/logo.png" width="110" alt="The Talqin logo">
</p>
<h1 align="center">Talqin</h1>
<p align="center"><b>Recite the Quran, and Talqin follows you word by word, on your own device.</b></p>

<p align="center">
  <a href="https://github.com/TalqinApp/talqin-app/releases/latest"><img src="https://img.shields.io/github/v/release/TalqinApp/talqin-app?style=flat-square&label=release&color=047857" alt="Latest release"></a>
  <a href="https://github.com/TalqinApp/talqin-app/releases"><img src="https://img.shields.io/github/downloads/TalqinApp/talqin-app/total?style=flat-square&color=047857" alt="Downloads"></a>
  <a href="https://github.com/TalqinApp/talqin-app/stargazers"><img src="https://img.shields.io/github/stars/TalqinApp/talqin-app?style=flat-square&color=047857" alt="Stars"></a>
  <a href="LICENSE"><img src="https://img.shields.io/badge/licence-AGPL--3.0-047857?style=flat-square" alt="Licence: AGPL-3.0"></a>
  <img src="https://img.shields.io/badge/Flutter-3.47+-02569B?style=flat-square&logo=flutter" alt="Flutter 3.47 or newer">
</p>

<p align="center">
  <a href="https://talqin.app">Website</a> ·
  <a href="https://web.talqin.app">Open it in your browser</a> ·
  <a href="https://github.com/TalqinApp/talqin-app/releases/latest">Download</a> ·
  <a href="https://github.com/TalqinApp/talqin-api">API and engine</a> ·
  <a href="https://huggingface.co/TalqinApp">Models and data (Hugging Face)</a>
</p>

<p align="center">
  <img src="docs/images/check_mistakes.gif" width="330" alt="Following & Mistake detection">
</p>

Talqin is a free and open source app for reciting, memorizing and understanding the Quran, in the riwayah of Warsh from
Nafi (by the path of al-Azraq, for now). It has no ads and nothing to buy. This repository is the app, made with
Flutter.

## Where it works

| System                                                    |         | Get it                                                                                                                                                              |
| --------------------------------------------------------- | :-----: | ------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Android 7 or newer                                        |   ✅    | [`.apk`](https://github.com/TalqinApp/talqin-app/releases/latest)                                                                                                   |
| Windows 10 and 11                                         |   ✅    | [installer](https://github.com/TalqinApp/talqin-app/releases/latest)                                                                                                |
| Linux (Debian, Ubuntu, Fedora, openSUSE, Arch and others) |   ✅    | [`.deb`, `.rpm`, `.pkg.tar.zst`, `.tar.gz`](https://github.com/TalqinApp/talqin-app/releases/latest)                                                                |
| Web browser, on a computer or a phone                     |   ✅    | [web.talqin.app](https://web.talqin.app) (or [webtalqin.pages.dev](https://webtalqin.pages.dev)): nothing to install                                                |
| iPhone and iPad                                           | ✅ / 🛠️ | [web.talqin.app](https://web.talqin.app) in Safari. The app itself can be built from this code; we do not publish it: Apple's developer account is paid, every year |

The first time, the app downloads its listening model (26 MB). How to install each file is in the
[release notes](https://github.com/TalqinApp/talqin-app/releases/latest).

## What it does

- **Follows your recitation.** The word you say is marked, and the page turns by itself. It works without internet:
  your voice is not sent anywhere, unless you agree to share recordings to improve the models.
- **Finds an ayah.** Recite or type a few words from anywhere (spelled as usual, slips allowed), and it opens their
  place.
- **Helps you memorize.** Plans with a small lesson a day (listen, repeat, recite with the text hidden), a review of all
  you know by heart (the recent past on spaced days, the distant past a share a day), and challenges.
- **Reads and listens.** A Warsh Mushaf's scanned pages (in the app), the King Fahd Complex's Warsh Mushaf (downloaded,
  dark in the dark theme), or the text in the Maghribi dabt; reciters with each word marked as it is read, look-alike
  ayahs, bookmarks.
- **Explains.** Tafsirs, reasons of revelation, word meanings, tajweed books, poems, hadiths, and the daily adhkar.
- **Keeps you going.** A daily wird and your statistics.
- **Detects mistakes** (closed for now, opening soon). Missed words, wrong letters and wrong tashkeel are marked. This
  one needs the server: your voice is sent to it.

<p align="center">
  <img src="docs/images/home.webp" width="260" alt="The home page">
  <img src="docs/images/today.webp" width="260" alt="The home page: Today">
  <img src="docs/images/memorize.webp" width="260" alt="The home page: Memorize and review">
</p>
<p align="center">
  <img src="docs/images/learn.webp" width="260" alt="The home page: Learn and understand">
  <img src="docs/images/tafsir.webp" width="260" alt="Tafsir">
  <img src="docs/images/stats.webp" width="260" alt="Statistics">
</p>
<p align="center">
  <img src="docs/images/computer.webp" width="820" alt="Two pages side by side on a computer">
</p>

## How it follows you

1. A small AI model on your device hears the **sounds** of your recitation, not words: one every 40 ms
   ([talqin-zipformer-warsh](https://huggingface.co/TalqinApp/talqin-zipformer-warsh), run by sherpa-onnx).
2. The tracker looks for these sounds in the whole Quran, then follows you from there: pauses, repeats and jumps too
   ([`packages/tracker_dart`](https://github.com/TalqinApp/talqin-api/tree/master/packages/tracker_dart)).
3. The page marks the word you are on.

## An account

An account is free and optional, with Google or with an email and a password. Everything works without one: what you do
is kept on your device. With one, it is kept on all your devices. Only mistake detection needs an account.

## If Talqin's servers stop

The app does not depend on them to keep working. Following, finding an ayah, the Mushafs, the learn part, plans, the wird,
statistics and challenges all run on the device. The scanned Mushaf's pages come inside the app. The files it downloads
(the model, the reciters' audio, the King Fahd Complex Mushaf's pages, the books and the tafsirs) are also on Hugging Face
([talqin-zipformer-warsh](https://huggingface.co/TalqinApp/talqin-zipformer-warsh),
[talqin-files](https://huggingface.co/datasets/TalqinApp/talqin-files)), and the app takes them from there when Talqin's
own storage does not answer. The update check falls back to this repository's releases, and the contact form to its
issues. Syncing between devices goes on through Firebase's Cloud Firestore when Talqin's server has not answered for three
days (each reader's own data, reachable only with their sign-in: [firestore.rules](firestore.rules)). What needs Talqin's
servers: mistake detection, and sharing recitations. Shared
recitations wait on the device for the server (at most 300 MB, the oldest dropped first); when none has gone for two weeks
though the device was online, at most 20 MB wait. Signing in is Firebase's, on its own domain. The privacy policy is
copied in [docs/privacy.md](docs/privacy.md). Without the talqin.app domain, the website stays at
[talqin.pages.dev](https://talqin.pages.dev) and the browser version at [webtalqin.pages.dev](https://webtalqin.pages.dev).

## Run it

You need Flutter 3.47 or newer, and talqin-api beside this folder (the app uses its `packages/tracker_dart`):

```bash
git clone https://github.com/TalqinApp/talqin-api.git
git clone https://github.com/TalqinApp/talqin-app.git
cd talqin-app
flutter pub get
flutter run --profile          # on a connected phone (a debug build is much slower)
```

Your own build has everything but signing in: it downloads the reciters' audio, the books and the tafsirs from their
copy on Hugging Face, and keeps the reader's progress on the device. To have accounts, add your
own Firebase project: [docs/release.md](docs/release.md), with the release builds and Google Play.

If you publish a changed version, please give it its own name, application id and server: ours is one small server.

## Settings

Given when building, with `--dart-define=NAME=value`:

| Setting                                                                          | What it does                                                                                                                                                     |
| -------------------------------------------------------------------------------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `TALQIN_API`                                                                     | The API's address (default `https://core.talqin.app`). One on this computer: `http://localhost:8000`, after `adb reverse tcp:8000 tcp:8000`                      |
| `TALQIN_AUDIO`                                                                   | Where the reciters' audio is                                                                                                                                     |
| `TALQIN_UPDATES`                                                                 | Where the app asks for its newest version                                                                                                                        |
| `TALQIN_DESK_API_KEY`, `TALQIN_DESK_CLIENT_ID`, `TALQIN_DESK_CLIENT_SECRET`      | Signing in on a computer ([docs/release.md](docs/release.md))                                                                                                    |
| `TALQIN_CONTACT`                                                                 | Where the "contact us" messages are sent                                                                                                                         |
| `TALQIN_STORAGE`                                                                 | Talqin's own storage for the downloaded files, scrambled: ours, from `--dart-define-from-file=storage.json` (never in git). Without it, the copy on Hugging Face |
| `TALQIN_FIREBASE_API_KEY`, `TALQIN_FIREBASE_APP_ID`, `TALQIN_FIREBASE_SENDER_ID` | Signing in, in the browser version ([docs/release.md](docs/release.md))                                                                                          |
| `TALQIN_RIWAYAH`                                                                 | The riwayah (default `warsh`, the only one for now)                                                                                                              |
| `TALQIN_MAARIFAH=true`                                                           | Offers the Dar Al-Maarifah Mushaf (off: waiting for its publisher's permission)                                                                                  |
| `TALQIN_SHATHILI=true`                                                           | Offers the Shathili Mushaf, downloaded (off: waiting for a sound copy; its pages are not on Talqin's files yet)                                                  |
| `TALQIN_PLAY=true`                                                               | The Google Play build: no link to the page that takes donations                                                                                                  |
| `TALQIN_FAKE_MIC=name.f32`                                                       | Testing: the app hears this file (16 kHz float32, in the app's files folder on the phone) instead of the microphone                                              |
| `TALQIN_AUTOSTART=follow`                                                        | Testing: starts reciting at once (`follow`, or `memorize` for mistake detection)                                                                                 |
| `TALQIN_AUTOSTOP=200`                                                            | Testing: stops after that many seconds                                                                                                                           |
| `TALQIN_DEBUG=true`                                                              | Testing: writes every message and marker move to the log                                                                                                         |
| `TALQIN_LAG=6`                                                                   | Testing: how many seconds the model may fall behind the microphone before the recitation stops                                                                   |
| `TALQIN_EAR_WAIT=15`                                                             | Testing: the model says it is ready that many seconds late                                                                                                       |

## Where things are

| Folder             | What is in it                                                                             |
| ------------------ | ----------------------------------------------------------------------------------------- |
| `lib/app.dart`     | The pages and their addresses                                                             |
| `lib/ui/screens/`  | The screens, one file each                                                                |
| `lib/ui/mushaf/`   | The Mushaf pages, the marker, the mistakes' colours                                       |
| `lib/recite/`      | The microphone, the model and the tracker on the device, the reciters' playback           |
| `lib/data/`        | The settings, the account and its sync, the plans, the wird, the Mushafs, the downloads   |
| `lib/l10n/`        | Every text: `app_ar.arb` (the template) and `app_en.arb`. A new language is one more file |
| `assets/`          | The Quran's text, the fonts, the tafsir, and their licences                               |
| `windows/`         | The Windows app's window                                                                  |
| `tool/linux/`      | The Linux app's window, its build and its packages                                        |
| `web_ear/`, `web/` | The browser's version of the model and the tracker                                        |
| `tool/`            | Scripts that make the data, the icons and the web build                                   |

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

The same app at [web.talqin.app](https://web.talqin.app), on computers and phones; also at
[webtalqin.pages.dev](https://webtalqin.pages.dev), the same site. The model runs in the browser
(sherpa-onnx in WebAssembly, `web/ear/`) with the TypeScript tracker, so following and finding an ayah stay on the
reader's device there too; the books' pages are drawn by PDF.js (`web/pdfjs/`).

```bash
bash tool/build_web_ear.sh     # only after a change in web_ear/ or in talqin-api's packages/tracker
bash tool/build_web.sh         # build/web: plain files, for any web host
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

## The rest of Talqin

|                                                                                    |                                                           |
| ---------------------------------------------------------------------------------- | --------------------------------------------------------- |
| [talqin.app](https://talqin.app) (or [talqin.pages.dev](https://talqin.pages.dev)) | The website                                               |
| [talqin-api](https://github.com/TalqinApp/talqin-api)                              | The engine, the servers and the tracker                   |
| [talqin-zipformer-warsh](https://huggingface.co/TalqinApp/talqin-zipformer-warsh)  | The model on the device                                   |
| [warsh-recitations](https://huggingface.co/datasets/TalqinApp/warsh-recitations)   | 1,932 hours of recitations in Warsh, to train such models |

Talqin lives on donations: [talqin.app/support](https://talqin.app/support).

## Credits

- The Quran's text: the Warsh text of the [King Fahd Glorious Quran Printing Complex](https://qurancomplex.gov.sa/fonts),
  version 2.1, unchanged (in talqin-api, `data/warsh/warsh-quran.json`). Keep to 2.1: version 3.0 writes some letters
  with other characters, and the model, the trackers and the word timings are all built on 2.1
- The Quran's font: the Complex's own Warsh font, version 2.1, unchanged, in the Maghribi dabt
  (`assets/fonts/uthmanic_warsh_maghribi.ttf`), for the text Mushaf. Everywhere else (the sheets, the tafsir, the
  mutashabihat, a search, the challenges) the Warsh text is the scanned Mushaf's own lines, cut from its pages. A
  copy of that font changed to the Mashriqi dabt by someone else (`assets/fonts/uthmanic_warsh.ttf`) draws only the
  Warsh words that cannot be cut from a page: a challenge's choices, and the Mushaf's words quoted in the mistake
  checker's notes. It is not approved by the Complex, whose licence forbids changes, and it draws two words wrongly,
  which are shown in the Maghribi font instead ([docs/font-mashriqi.md](docs/font-mashriqi.md))
- The Hafs font (`assets/fonts/uthmanic_hafs.ttf`), for the Hafs ayahs of the word meanings and the Quran quoted in
  the tafsirs: the Complex's Hafs font, version 2.2, unchanged
- The scanned Mushaf's pages: [quran-pages-images](https://github.com/QuranHub/quran-pages-images) (`ayat/warsh`, The
  Unlicense; who printed the Mushaf is not stated there). In the app, each page is its text alone, its pixels unchanged,
  and the scans' frame is drawn round it, the hizb, the juz and the page written in it (`tool/make_warsh6236_mushaf.py`).
- The King Fahd Complex's Warsh Mushaf: drawn from the SVGs of [quran-svg](https://github.com/quran-ws/quran-svg)
  (`mushafs/warsh/kfqc`), traced there from the Complex's own Warsh files (the Complex's terms and quran-ws's CC BY 4.0:
  `assets/licenses/kfqc.txt`). Each word's place on the pages was found from those SVGs and quran-ws's
  [quran-text](https://github.com/quran-ws/quran-text) (each word's page and line) (`tool/make_kfqc_mushaf.py`)
- The Shathili Mushaf ([mushaf-shathili](https://github.com/neon-x-hub/mushaf-shathili)) is ready in the code but not
  offered until a sound copy of it is found (`TALQIN_SHATHILI=true`)
- The reciters' audio (Mahmoud Khalil Al-Hussary, Abdulbasit Abdulsamad, Yassin Al-Jazairi, Ibrahim Al-Dossary,
  Laayoun Elkouchi, Omar Qazabri and Mustapha Gharbi, in Warsh): from [midad.com](https://midad.com) and [mp3quran.net](https://mp3quran.net), cut into ayahs by Talqin. It
  is not in this repository, and belongs to its reciters and publishers
- The model on the device: [sherpa-onnx](https://github.com/k2-fsa/sherpa-onnx) and ONNX Runtime. The books' pages on
  Windows and Linux: [PDFium](https://pdfium.googlesource.com/pdfium/), and in a browser
  [PDF.js](https://github.com/mozilla/pdf.js)
- The tafsirs, the word meanings and the reasons of revelation: [Tafsir Center for Quranic Studies](https://tafsir.net),
  CC BY 4.0. The hadiths: [HadeethEnc](https://hadeethenc.com). The Hafs text with the word meanings:
  [Tanzil](https://tanzil.net), CC BY 3.0
- The basmala of the loading screen: ["Bismillah.svg"](https://commons.wikimedia.org/wiki/File:Bismillah.svg) by
  Frater5, CC BY-SA 3.0
- The adhkar, the poems, the books, the hizbs, the look-alike ayahs, the cities and the rest: [NOTICE](NOTICE) and
  `assets/licenses/`

## Licence

[AGPL-3.0](LICENSE): use it, change it and share it; a changed version offered to others must share its code too. The
name "Talqin" and its logo are not included. The Quran's text, the fonts, the tafsirs and the models belong to others,
under their own terms: [NOTICE](NOTICE).

To help: [CONTRIBUTING.md](CONTRIBUTING.md). A security problem: [SECURITY.md](SECURITY.md).
