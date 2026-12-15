# Talqin App

The app of Talqin, for phones and the browser: AI Quran recitation recognition and mistake detection, in Flutter. It
talks to the Talqin API (talqin-api).

## What it does

- **The first time**: one page to choose the language and the look; then the dashboard.
- **Mistake detection**: the text can be hidden, and each word appears as you recite it. Missed words,
  wrong letters and wrong tashkeel are marked. Tap a word to see the correct form, hear your own recitation of it,
  and hear the reciter read its ayah. At the end, a result: how many words were right, and every word to look at
  again.
- **Follow only**: the Mushaf page follows you word by word, the marker going from word to word
  and the pages turning by themselves; the words keep their colour (only mistakes are coloured, reciting from memory).
  While reciting, tap a word to continue from it. Not reciting, hold a word (or an ayah's number) to listen to its
  ayah, bookmark it or recite from it; a tap on the page hides the bars (and the phone's own), another shows them.
- **Find an ayah**: recite a few words; the likely places come up, and once the place is clear the text follows
  you from there.
- **No server needed to follow and find.** The Mushaf text comes inside the app, and the phone follows you itself
  with the streaming model, downloaded once (26 MB, checked by SHA-256) from Talqin's files, or from the API.
  Only reciting from memory needs the server: it sends the audio for the verdicts.
- Arabic and English (and room for more languages), light and dark, the phone's text size.

## Running it

You need Flutter (3.47 or newer). Put this repo next to talqin-api: the on-device tracker (`talqin_tracker`) comes from
its `packages/tracker_dart`. The API (talqin-api: `./run.sh`) is needed only for reciting from memory.

On an Android phone connected by USB:

```
flutter pub get
adb reverse tcp:8000 tcp:8000      # the phone reaches the API on this computer as localhost:8000
flutter run --profile               # --profile: full speed (debug builds are much slower)
```

What a build from this repository has, and Talqin's own adds (`lib/data/storage.dart`): following, finding, the plans and
the font Mushaf all work, the model coming from the API. The reciters' audio and the Shathili Mushaf's pages are in Talqin's
storage, which answers only Talqin's builds (`--dart-define-from-file=storage.json`, made by `tool/hide_storage.py`);
for other audio, `--dart-define=TALQIN_AUDIO=<address>`. Publish a changed version under its own name, application id and
API, please: ours is one small server.

The API's address is not a setting in the app: another one is built in with
`--dart-define=TALQIN_API=http://localhost:8000` (as above, through `adb reverse`).

Building the app to install it: `flutter build apk --release --target-platform android-arm,android-arm64 --split-per-abi`
(one APK per kind of phone, in `build/app/outputs/flutter-apk/`), or `flutter build appbundle` for Google Play. Releases
are on GitHub (Releases), one APK per kind of phone.

Release builds are signed with Talqin's release key: `android/key.properties` (never in git) points to the keystore.
Android installs an update only over an app signed with the same key, so keep a backup of the keystore and its
passwords: without them, no update can be installed over the released app. Without `key.properties`, release builds
use this computer's debug key.

Signing in (Google, through Firebase, project `talqin-signin`) needs `android/app/google-services.json` from the
Firebase console (never in git; without it the app builds, and the account page says signing in is not available).
Google lets a build sign in only when its key's SHA-1 is in the Firebase project: the release key's is; add the debug
key's for debug builds (`./gradlew signingReport` in `android/`), and Google Play's app signing key's after the first
upload (Play Console, Test and release, App integrity). iPhones will need `ios/Runner/GoogleService-Info.plist`, and
Sign in with Apple beside Google.

An email that already has an account the other way (Google, or an email and a password) is told to sign in that way
(Firebase keeps one account per email).

An email and a password (`email_screen.dart`): Email/Password turned on in the Firebase
console (Authentication, Sign-in method; not the email link), with email enumeration protection on (Authentication,
Settings). The account counts once its email is confirmed (the link Firebase sends, in the app's language), and only at
a known provider: the list is talqin-api's `core/email_rules.py` (GET /v1/email-domains; `email_rules.dart` keeps the
same one for when it cannot be asked). Core checks it all again on every request, and takes one account per mailbox
(Gmail's dots, a +word: the same mailbox), so a throwaway address or a second account gets nothing kept and no mistake checking.

Builds use https only, but for `localhost` (`network_security_config.xml`): to try an API or audio served by this
computer, connect the phone by USB and `adb reverse tcp:8000 tcp:8000`. Builds use `https://core.talqin.app` unless
built with `--dart-define=TALQIN_API=...`; the reader cannot change it.

Google Play: `flutter build appbundle --release --dart-define=TALQIN_PLAY=true --dart-define-from-file=storage.json`
(`build/app/outputs/bundle/release/app-release.aab`;
without `TALQIN_PLAY` the store's build would link to the website's page that takes donations: Google Play allows none). The version is
in `pubspec.yaml` (and `appVersion` in `about_screen.dart`); its build number started at 3000, above the GitHub
APKs'. The store's texts, answers and pictures are in `store/` (`store/listing.md`; the pictures from
`flutter test tool/store_test.dart`).

iPhone builds need a Mac with Xcode, or a cloud build service (Codemagic, GitHub Actions).

## Settings

When building, with `--dart-define=NAME=value`:

| Setting          | What it does                                                                     |
| ---------------- | -------------------------------------------------------------------------------- |
| `TALQIN_API`     | The API's address (default `https://core.talqin.app`)                            |
| `TALQIN_RIWAYAH` | The riwayah to recite (`warsh`, the default)                                     |
| `TALQIN_PLAY`    | `true`: the Google Play build (no prices or links to pay or ask on the website: talqin.app is only named) |

For testing on a phone:

| Setting                             | What it does                                                               |
| ----------------------------------- | -------------------------------------------------------------------------- |
| `TALQIN_FAKE_MIC=name.f32`          | The app hears this file (16 kHz float32, pushed to `/sdcard/Android/data/app.talqin.mobile/files/`) instead of the microphone, at real speed |
| `TALQIN_AUTOSTART=follow`           | Goes straight to that recitation (`follow` or `memorize`) and starts it once the phone's model is ready |
| `TALQIN_AUTOSTOP=200`               | Stops it after that many seconds                                           |
| `TALQIN_DEBUG=true`                 | Writes every message and every marker move to the log (`adb logcat -s flutter`) |
| `TALQIN_LAG=0.01`                   | Falls behind at once (to try what a too slow phone says)                   |
| `TALQIN_EAR_WAIT=15`                | Holds the model's "ready" back 15 s (to try the wait for it) |

## How it is made

- `lib/app.dart`: the screens and their addresses (go_router), the languages, the themes, the basmala loader.
- `lib/ui/screens/`: one file per screen. `home_screen.dart` is the dashboard, where the app opens: where the reader
  stopped, the ways to start, what comes next. `quran_screen.dart` is the Quran page (with the options as the reader
  left them: checking mistakes, hiding the text); its search opens the surah list (`start_screen.dart`, its
  microphone the find page, which listens once its own microphone is pressed); also finding, settings, the result.
- `lib/ui/word_sheet.dart`: a word's sheet (every judged word, the correct ones too): the correct form, what was
  heard, the reader's own voice, and the reciter reading the word's ayah (the whole ayah, not the
  word alone: a word is said differently after a stop or without one). Its report (`report_sheet.dart`)
  sends the phrase the word was said in (25 s at most) with every word said in it and their times; the button
  turns while it is sent (still turning if the sheet is closed and opened again), once per word; another word of a
  phrase already sent points to that sound (`audio_of`) rather than sending it again.
- `lib/ui/mushaf/`: the Mushaf page (`mushaf_page.dart`) and its paragraphs (`words_block.dart`): each word laid out
  once with its own colour, and the marker box behind the text (it goes to its word at once; the only thing that
  moves while reciting is the list scrolling gently to keep it in view, so a slow phone keeps its time for the model),
  with a faint grey box outlined in dark grey behind the marker's ayah, line by line, its letters keeping their colours
  (a word lit only once it is heard, or as a reciter reads it; never the basmala; the boxes only while reciting, or
  for the place the page opened at, and only when the reader keeps them on). Not reciting, the place is an ayah, no
  word lit (`QuranIndex.ayahStart`): where the page opened, the first ayah of a page turned to, an
  ayah held ("recite from this ayah"), where a reciter stopped, or the ayah of the next word to say once a recitation
  ends (stopped inside an ayah: from its start again); a recitation starts at its first word; a page turned back to
  where the last recitation stopped: that ayah again. A hidden word is a line where it is (a lesson's text the same,
  `lesson_text.dart`): before anything is recited (or hiding turned on again), every word; reciting, the words before
  the marker show; after, as the recitation left them, whatever page is turned to. The screen stays on only on the
  Quran page and in a lesson
  (`lib/ui/widgets/screen_on.dart`), not on the app's other pages. `ornaments.dart`: the surah title's frame
  and the ayah ends (the Mushaf font's own ayah sign, a medallion under a small dome, with the number in Latin digits).
- The Mushafs (`lib/data/mushafs.dart`): the font Mushaf (the default), and two as their scanned pages. The Shathili
  Mushaf, from https://github.com/neon-x-hub/mushaf-shathili. And the Dar Al-Maarifah Warsh tajweed Mushaf, **switched
  off** until the publisher's written permission: its code is here, its files are not, and its pages are not served
  (`assets/mushafs/maarifah/README.md`; `--dart-define=TALQIN_MAARIFAH=true` offers it). How they work: every
  word's box on its page is in `boxes.bin`, made by `python tool/make_maarifah_boxes.py <wordinfo.db>` from the table
  that came with the images: it stops unless every ayah word has a box with the same text (a word of 72:16, two in the
  table, gets both boxes joined). The pages (page001.webp ... page604.webp, 1260 x 1929) are downloaded when read and
  kept on the phone, the pages around made ready too, or all at once from the settings (about 150 MB, three at a
  time; stopped at once); a download quiet for 20 s is given up and tried once more (`test/mushaf_images_test.dart`).
  Page 604 is inside the app (the choice shows it). The page images turn sideways, one at a time (the next from the left),
  each filling the space between the bars (the whole screen without them), stretched to it as printed-page apps do;
  the font Mushaf's pages scroll down. In a browser,
  from their address (the images' server needs CORS for web.talqin.app, as the reciters' audio). The Mushaf being read
  decides the pages everywhere (`QuranIndex.usePages`: its pages differ from the font Mushaf's on 58 ayat).
  `lib/ui/mushaf/image_page.dart` draws a page as `mushaf_page.dart` draws the font one: the marker on the word's box,
  the ayah's box line by line, a mistake's tint over the word's ink (multiplied with the page: the ink and the tajweed
  colours stay), a hidden word covered with white and a line at the same height across its line, an extra word's "+"; taps find the word by its box;
  the page stays white in the dark theme (`test/maarifah_test.dart`).
- The first run (`welcome_screen.dart`, `lib/ui/onboarding/`), step by step: welcome and the language; following
  tried for real on Al-Ikhlas (the same recitation as the Quran page, kept to the surah, let go after); reciting with
  the text hidden and mistake detection, each shown by an example played over (mistakes after each pause, not live;
  tajweed not checked yet); keeping a wird; the
  account (Google; sharing recitations and the terms said there); about the reader (only a signed-in reader who shares
  and never said); the Mushaf's look and text size (`mushaf_look.dart`, the ayahs scrolled in their own room as the
  text grows; also in the settings); then the dashboard opens, with mistake detection on for a reader with an account and
  minutes left today (asked for first if not known yet), else following only. Its ayahs are drawn as on the Quran page,
  the marker too (`quran_lines.dart`), and a mistake's sheet as a tap on a word opens it. An account is asked for from the first start
  (`app.dart`'s `needsAccount`): signed out later, the account step comes back alone; only where Google cannot sign in
  (no Google Play services) the reader may go on without one (`Settings.guestOk`).
- The dashboard's top bar: the mark in one corner, the settings and the profile in the other; contact us floats.
- The settings (`settings_screen.dart`), in groups: reciting (vibration, asking before a new recitation, the AI
  reminder, listening: the reciter and its speed), the Quran's look (the Mushaf and its size, the text hidden), the
  app's look (language, theme), notifications (the wird reminder), downloads (the reciters' ayahs kept, to delete),
  and privacy at the bottom: sharing recitations, on its own page (on or off, turning it off asked once more with why
  it helps; publishing; about you; deleting what was shared).
- Everything is free. Mistake checking runs on one computer for everyone, so it needs an account and has so many minutes
  a day (an hour; talqin-api's `talqin/core/plans.py`): `checking.dart` keeps what is left, `checking_ui.dart` says it
  and asks before a recitation that checks. The notice that mistakes are found by AI, with its four points, comes
  before the first one and stays on the About page, in Arabic too (`ai_note.dart`): the licence of the model ours was
  trained from asks it.
- The profile (`account_screen.dart`): the reader, since when, what is left of today's mistake checking, signing out,
  Talqin's social media (`lib/ui/widgets/social.dart`), about, contact us, sharing the app, rating it on Google Play,
  the terms and privacy, and deleting the account.
- The Quran page's top bar: the text size, the bookmarks (`bookmarks.dart`, `bookmarks_sheet.dart`: ayahs from their
  sheet, whole pages from the list; kept for each account and synced as its "bookmarks" document, a guest's joining
  the account at sign-in), the search and the settings. A tap on the page hides the bars (only the page, and the
  microphone while reciting; a phone's system bars always stay, the browser's full screen on the web:
  `lib/platform/fullscreen.dart`). Sheets and dialogs close by a tap beside them, but for the AI warning. The
  dashboard's "continue" opens the ayah where the reader last was (a page turned to, the reciter's, or their own
  recitation's next one), its box lit; the card shows that ayah (ayah 1, not the basmala, at a surah's start).
- A newer version (`updates.dart`, `update_sheet.dart`): at each start the app asks backend.talqin.app
  (`/api/app/latest/`, the dashboard's page of app updates) for the newest active release; when it is newer than
  `appVersion` (settings.dart: raise it with pubspec.yaml's version), the dashboard shows its message and what it
  brings, with a button to the store. Not in the browser (always the newest).
- `lib/recite/recitation.dart`: one recitation: the phone follows the reciter, the WebSocket to the API only for checking
  mistakes, what came back. While the model loads (or downloads) the reader waits for it; a device too slow for it (or
  that falls behind) says so. It stops by itself when fewer than 3 words of the Quran were heard in the last 25 s (silence, talk, noise:
  `quiet.dart`), and says so. While a word's sheet is open during a recitation (the reader may play their voice or
  say the word), the microphone's sound is replaced by silence (`Recitation.deafen`): nothing is taken as recited,
  the recording keeps its time, and the quiet is counted afresh once it closes. `ear.dart` and `ear_isolate.dart`: the streaming model (sherpa-onnx) and the tracker in a background
  isolate (the marker held steady, and the card asking to go to another surah heard in the recitation, come from
  `talqin_tracker`). `audio.dart`: the microphone, the recording, playback.
- `lib/data/`: the settings, the API's addresses, the Mushaf text kept on the phone (`library.dart`), the reader's
  account (`account.dart`: Google sign-in through Firebase, or an email and a password; sign out, delete
  the account).
- Statistics, for a signed-in reader: each recitation is kept on the phone for their account (`activity.dart`: one
  line per recitation in `activity/<uid>.jsonl`, deleted with the account); `stats.dart` works out the days, the
  ayahs recited whole, the streak and how much of the Quran was recited; `stats_screen.dart` and
  `lib/ui/widgets/stats_charts.dart` show them.
- Memorization plans, for a signed-in reader (`plans.dart`; `plans_screen.dart`, `new_plan_screen.dart`,
  `lesson_screen.dart`, `achievements_screen.dart`): ready plans (Juz Amma, a surah in a week...) or the reader's own,
  cut into lessons of so many ayahs. Each lesson: listen to a reciter (`lib/recite/listen.dart`), repeat with the text
  (each pass the tracker hears to the end counts), then recite from memory with the text hidden (a word peeked at
  costs a star); while reciting, the marker shows where the reader is (on a hidden word too, and going back to
  repeat), and only the lesson's ayahs are searched (from the surah's basmala when it starts at ayah 1), so the
  reader is never taken elsewhere; reviews after 1, 3, 7, 14 and 30 days; points, levels and badges (`lib/ui/badges.dart`);
  how it works in a sheet (the "?" of their top bar). The new plan page: the ready plans on top (a tap starts one,
  `ready_plans_screen.dart`; with no plan yet they show on the plans page itself), the reader's own below, the
  practice folded at the bottom. Each plan has its Mushaf (`Plan.mushaf`): the King Fahd text, or the Dar Al-Maarifah
  page images, where a lesson shows the strip of each page its lines are on (`LessonImages` in `image_page.dart`).
  A reminder for the lessons at a chosen time (`lesson_reminders.dart`: not today once its lessons and reviews are
  done; a tap opens the plans). Kept in `plans/<uid>.json`. The reciters' audio (`reciters.dart`): one file per ayah at
  `<audio address>/warsh/<reciter>/<sss><aaa>.mp3` (ayah 000: the basmala), made by the training repo's
  `scripts/reciters_audio/cut_ayahs.py`, downloaded once and kept on the phone. The address is `audioBase` in
  `reciters.dart` (or `--dart-define=TALQIN_AUDIO=...` to try another, like this computer's after `adb reverse`).
- Listening, for everyone: a tap on a word (not reciting) or on an ayah's number opens `lib/ui/ayah_sheet.dart`:
  the ayah from a reciter, or on from it to the surah's end, or reciting from that word. `lib/recite/listen.dart`
  (ReciterPlayer, shared with the lessons) plays the files and tells the word being read, which the Mushaf page shows
  with its marker; the word times are `words/<sss>.json` beside the audio (the training repo's `word_times.py`: the
  streaming model hears each file, lined up with the ayah's sounds). Without them each word gets a share of the time.
  On a phone each ayah is downloaded once and kept, up to 150 MB (`AyahAudio.keepBytes`): past it the ayahs heard
  longest ago go, so listening through the whole Quran never keeps all of it.
- The signed-in reader's progress on the server (`sync.dart`; talqin-api's `talqin/core/accounts.py`): the
  recitations (each sent once, another phone's brought here), the plans and the wird (documents with a version: a
  phone writes only over the version it read, else merges the newer one, plan by plan and lesson by lesson, and
  writes again). Copied at sign-in, when the app comes back, and a few seconds after a change; quietly again later
  without internet. Deleting the account deletes the server's copy first (`test/sync_test.dart`, and
  `test/sync_server_test.dart` against the real API).
- The device, for statistics (`devices.dart`; talqin-api's `talqin/core/devices.py`): the platform, model and system,
  whether the device can follow, the model's speed, how many recitations and the
  minutes recited, with a random id for the install (and the account, when signed in). Shown in the dashboard's App
  readers page, guests too.
- Shared recitations, for training (`recordings.dart`; talqin-api's `talqin/core/recordings.py`): on from the start
  (the first run's account step says so; set over the dashboard by `share_sheet.dart`'s `ShareOn`), off in the
  settings (privacy); a reader who turned it off, or answered "not now" to an older version's question, keeps that.
  There too: what they say about themselves (optional) and whether their recordings may be published in an open
  dataset (off until they turn it on; a change is told to the server for all they shared). A signed-in reader's
  choices are kept with the account (sync.dart's "reader" document, the newer copy kept): a new install waits a moment
  after sign-in for them before setting sharing on. Deleting what was shared is asked for through the contact page
  (the settings' link fills the message, with the install's random id); the team deletes it with talqin-api's
  `python -m talqin.core.recordings delete-reader <email>` or `delete-guest <id>`; what was already used to train a
  model or published cannot be withdrawn. A guest's recitations go with the install's random id only. Each
  recitation is kept on the phone as it ends (WAV parts of at most 10 minutes, with the phrases the tracker heard) and
  sent on any network, then deleted here; the server cuts the phrases at their pauses and times each word, and the
  dashboard (dashboard.talqin.app) reviews them as NewRecordings. Deleting the account asks whether to delete them too (`test/recordings_test.dart`).
- Contact us (`contact_screen.dart`, `contact.dart`; on the profile, the dashboard and the about page): a question, a problem or an
  idea, sent to backend.talqin.app's contact messages as the website's contact form does (the team answers by email
  from the dashboard). A page of the app's own, in the browser build too; no outside check (the backend limits how
  many messages come from one address).
- The daily wird, for a signed-in reader (`wird.dart`, `wird_screen.dart`): a goal of minutes, pages or ayahs a day,
  measured with the statistics, and a reminder at a chosen time (`reminders.dart`: local notifications planned for the
  next 14 days, without today's once the wird is done; a tap opens the Quran where the reader stopped; each kind of
  reminder planned on its own numbers). A reminder's card opens the phone's own settings when they do not come
  (`app_settings`: the app's notifications, or the battery's for its work in the background). The notifications
  plugin needs compileSdk 37, core library desugaring and its receivers in `AndroidManifest.xml`.
- `assets/riwayat/warsh/`: what comes inside the app: the Mushaf text and the Quran as sounds (exactly what the API
  sends, with its tags, so a server sends them again only if they changed), and `model.json`, where the streaming
  model is downloaded from. Made by `tool/bundle_data.py` (after a new Mushaf index or a new model).
- `lib/l10n/`: every text, in `app_ar.arb` (the template) and `app_en.arb`. A new language: one more `app_xx.arb`
  (and, for surah names, a list in `lib/data/surah_names.dart`).
- `tool/`: the app icon (`icons_test.dart`, `make_icons.sh`) and the data for the screen tests (`make_test_data.py`,
  and `make_test_events.py` for real recitation messages from a running API).

The on-device tracker (`talqin_tracker`) is the Dart copy of the API's search and the web page's `@talqin/tracker`,
checked to give exactly the same answers (talqin-api's CONTRIBUTING.md).

## The web build (web.talqin.app)

The same app in a browser. What differs there:

- The ear runs in a Web Worker (`lib/recite/ear_web.dart`): `web_ear/worker.ts`, bundled with the TypeScript copy of
  the tracker (talqin-api's `packages/tracker`) into `web/ear/worker.js`, beside sherpa-onnx's WebAssembly runtime
  (`web/ear/sherpa-onnx`). The model is kept in the browser after the first download. After changing the worker or
  the TypeScript tracker: `bash tool/build_web_ear.sh`.
- What the app keeps (statistics, plans, the copies' state) is in the browser's storage (`lib/platform/store.dart`);
  the Quran texts are the ones in the build; the reciters' audio plays from its address.
- Shared recitations wait in memory only (one not sent before the page closes is lost). No reminders, no vibration.
- Sign-in through Firebase's popup, with the web app's settings in `web/firebase.env` (`TALQIN_FIREBASE_API_KEY`,
  `TALQIN_FIREBASE_APP_ID`, `TALQIN_FIREBASE_SENDER_ID`: public values). Without them, no sign-in on the web.
- Wider screens show the app at 720 px, in the middle.

```bash
bash tool/build_web.sh        # build/web
bash tool/deploy_web.sh       # to Cloudflare Pages (the script says which token it needs)
```

## Tests

- `flutter analyze`.
- The marker on short pieces of real recitations (`marker_cases.json`, cut from talqin-api's `record_trace.ts` on
  recorded reciters): `flutter test test/marker_test.dart`.
- Stopping by itself (`test/quiet_test.dart`); with traces of talqin-api's `npm run test:trace`, also on real
  recitations (never stopped while reciting) and on talk and noise (each stopped):
  `TALQIN_TRACE=<trace.jsonl>` or `TALQIN_NOISE_TRACE=<trace.jsonl> flutter test test/quiet_test.dart`.
- The reciters' ayahs kept on the phone, trimmed and deleted (`test/audio_keep_test.dart`).
- The screens, as pictures (Arabic and English, light and dark, with real recitations' messages):
  `python tool/make_test_data.py <talqin-api> <folder> <vocab.json>` with talqin-api's Python environment, then
  `TALQIN_TEST_DATA=<folder> TALQIN_SHOTS=<pictures folder> flutter test test/screens_test.dart`. With
  `TALQIN_TEST_DATA=assets/riwayat/warsh` (the app's own copy) it draws the screens without a recitation's messages.

## AI, not a teacher

Mistake detection is an artificial intelligence model that may make mistakes. It is for assistance only and must not be
relied upon. It is not a replacement for a proficient, authorized teacher, because the Quran is only received through
oral transmission (mushafahah).

## Credits

- King Fahd Glorious Quran Printing Complex, for the Uthmanic Warsh font: https://qurancomplex.gov.sa
- The Shathili Mushaf's scanned pages: https://github.com/neon-x-hub/mushaf-shathili
- Almarai font from Google Fonts
- The basmala of the loading screen: "Bismillah.svg" by Frater5, Wikimedia Commons, CC BY-SA 3.0:
  https://commons.wikimedia.org/wiki/File:Bismillah.svg
- sherpa-onnx by k2-fsa (Apache License 2.0), with ONNX Runtime (MIT License), to run the streaming model on the phone
- Flutter, go_router, record, audioplayers, shared_preferences, path_provider, wakelock_plus, path_drawing
- The tafsirs, the hizbs, the mutashabihat, the cities and the rest: `assets/licenses/`, and the app's licences page

## Licence

The code is free software under the [GNU Affero General Public License v3](LICENSE): use it, change it and share it; a
changed version offered to others, on a server too, must share its code the same way. The name "Talqin" and its logo are
not included. The Quran text, the fonts, the tafsirs and the models are others', under their own terms: [NOTICE](NOTICE).

Helping: [CONTRIBUTING.md](CONTRIBUTING.md). A security problem: [SECURITY.md](SECURITY.md).
