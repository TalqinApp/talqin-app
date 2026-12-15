# Google Play: the listing and the Console's answers

Pictures (made by `flutter test tool/store_test.dart`): `icon_512.png`, `feature_graphic.png` (1024×500),
`screenshots/ar/` and `screenshots/en/` (1080×1920, 8 each). The app bundle: `flutter build appbundle --release`
(`build/app/outputs/bundle/release/app-release.aab`).

## The app

- Name (30 at most): **Talqin - تلقين**
- Default language: Arabic (ar); a translation: English (en-US)
- App or game: App. Free.
- Category: Education. Contact: your email; website: https://talqin.app
- Privacy policy: https://talqin.app/terms (with the app's part added)

## Short description (80 at most)

- ar: تتبّع تلاوتك كلمة بكلمة، واحفظ القرآن برواية ورش مع خطط ومراجعات
- en: Follows your Quran recitation word by word, and helps you memorize it (Warsh)

## Full description

### ar

تلقين يتابع تلاوتك للقرآن الكريم كلمة بكلمة برواية ورش عن نافع، ويعينك على الحفظ والمراجعة.

● تتبّع التلاوة كلمة بكلمة
اضغط على الميكروفون واتلُ: تتقدّم العلامة على الكلمات التي تتلوها، وتُقلب الصفحات وحدها. يعمل على هاتفك نفسه في أغلب الأجهزة، دون إنترنت بعد تنزيل نموذجه مرة واحدة.

● ابحث عن آية بتلاوتها
اتلُ شيئًا من الآية، ويجد تلقين موضعها في المصحف.

● استمع إلى القرّاء
اضغط على أي آية لتسمعها بصوت الشيخ محمود خليل الحصري أو الشيخ عبد الباسط عبد الصمد، والكلمات تضيء كلمةً كلمة.

● خطط الحفظ
خطة جاهزة (جزء عمّ، سورة الملك في أسبوع، الكهف في شهر...) أو خطتك أنت. في كل درس: تستمع إلى القارئ، ثم تردّد والنص ظاهر (ويحسب تلقين كل مرة وحده)، ثم تسمّع من حفظك والنص مخفي. وتعود الدروس للمراجعة بعد يوم، ثم 3 و7 و14 و30 يومًا.

● وردك اليومي
هدفك كل يوم: دقائق أو صفحات أو آيات، مع تذكير في الوقت الذي تختاره، لا يصلك إن أتممت وردك.

● إحصاءاتك
أيام المواظبة، ووقت التلاوة، والصفحات والآيات، وما تلوته من القرآن، مع النقاط والمستويات والأوسمة.

● حساب اختياري
التلاوة والبحث والاستماع كلها دون حساب. سجّل الدخول بحساب Google لتُحفظ خططك وإحصاءاتك.

● مصحف ورش
بخط مجمع الملك فهد لطباعة المصحف الشريف، بالعربية والإنجليزية، في الوضع الفاتح والداكن.

قريبًا: كشف الأخطاء في التلاوة.

تنبيه: تلقين يعتمد على الذكاء الاصطناعي وقد يخطئ، ولا يغني عن التلقّي من شيخ متقن.

### en

Talqin follows your Quran recitation word by word, in the riwayah of Warsh from Nafi', and helps you memorize and review.

● Follow your recitation word by word
Press the microphone and recite: the marker moves along the words you recite, and the pages turn by themselves. On most phones it runs on the phone itself, without internet once its model is downloaded.

● Find an ayah by reciting it
Recite part of an ayah, and Talqin finds where it is in the Mushaf.

● Listen to reciters
Tap any ayah to hear it from Sheikh Mahmoud Khalil Al-Hussary or Sheikh Abdulbasit Abdulsamad, its words lit one by one.

● Memorization plans
A ready plan (Juz Amma, Al-Mulk in a week, Al-Kahf in a month...) or your own. Each lesson: listen to the reciter, repeat with the text showing (Talqin counts each time by itself), then recite from memory with the text hidden. Lessons come back for review after a day, then 3, 7, 14 and 30 days.

● Your daily wird
A goal for each day, in minutes, pages or ayahs, with a reminder at the time you choose, skipped when your wird is done.

● Your statistics
Your streak of days, reciting time, pages and ayahs, how much of the Quran you have recited, with points, levels and badges.

● An optional account
Reciting, finding and listening all work without an account. Sign in with Google to keep your plans and statistics.

● The Warsh Mushaf
In the King Fahd Complex's script, in Arabic and English, light and dark.

Coming soon: mistake detection.

Note: Talqin relies on AI and can be wrong; it does not replace learning from a qualified teacher.

(Once the server keeps the progress: add "and find them on any phone" / «وتجدها على أي هاتف» to the account part.)

The 1.1.0 release adds sharing recitations for training. The privacy page must say: what is kept (the audio and the
words recited, the reader's name and email, the optional sex, age range, tajweed and country), why (training and improving
Talqin's recognition, reviewed by the Talqin team), where (Talqin's servers, and a backup copy), that sharing can be
stopped and what was shared deleted at any time in the app, and that deleting the account asks whether to delete the
shared recordings too; if kept, they stay for training linked to no name or email, and can no longer be deleted.
After a yes, the app asks (each optional) the reader's sex, age range and tajweed, then whether their recordings may
be published anonymously in a public dataset, for future projects and for others (off unless they agree; changeable
in the account page, for all they shared; nothing published yet). Guests (not signed in) are asked too: their
recordings are kept with the install's random id only (no name or email), and can be deleted from the app's account page while the app stays installed (after that, by email, with
nothing to tell them apart). A guest who agreed and then signs in keeps sharing; one who said "not now" is asked
again. It must also say that the app tells Talqin's server which phone or browser it runs on (make, model, system),
how fast the following model runs there, how many recitations it followed and how long the reader recited, with a
random id for the install.

## Release notes (500 characters at most in each language)

1.5.0:

- ar: تلقين الآن مجاني كله للجميع.
  - حسابك على كل أجهزتك في الوقت نفسه
  - طرق للحفظ تختارها: قسّم المقطع، وردّده، واربطه بما قبله
  - أيام للمراجعة وحدها في خططك
  - تحسينات وإصلاحات
- en: Talqin is now completely free for everyone.
  - Your account on all your devices at once
  - Ways of memorizing you choose: split a passage, repeat it, link it to what came before
  - Review-only days in your plans
  - Improvements and fixes

## App content (Policy, App content)

- **App access**: all functionality is available without special access. Note for reviewers: "Signing in is
  optional (Google sign-in, any Google account); it adds memorization plans, the daily wird and statistics. Reciting
  needs the microphone."
- **Ads**: no ads.
- **Content rating**: category Reference/Education; answer no to every question: rated for everyone.
- **Target audience**: 13 and over (13–15, 16–17, 18+). Under 13 would bring the Families policy's rules.
- **News app**: no. **Government app**: no. **Financial features**: none. **Health**: none.
- **Data safety**:
  - Collects or shares user data: yes. Encrypted in transit: yes (https only). A way to ask for deletion: yes
    (in the app: Account, Delete account; or by email, as the privacy page says). The delete-account link the form
    asks for: https://talqin.app/delete-account
  - **Personal info, Name; Email address; User IDs**: collected, not shared, optional (only when signing in), for
    *Account management*. (Google sign-in through Firebase Authentication; the server keeps the account id, name and
    email, so the team can see who shares recitations.)
  - **Audio, Voice or sound recordings**: collected, not shared, stored (not ephemeral), optional, for *App
    functionality*: the recitations a reader chooses to share (asked once over the dashboard, what is sent and why,
    a tap on «حسنًا، أوافق» / "OK, I agree", or "No, thanks"; nothing kept before; off in the settings, Privacy)
    are kept to train Talqin's recognition, reviewed by the team: with their account when signed in, else with the
    install's random id only. When mistake detection is open, its audio goes to the server to be judged (not kept: the
    mistakes are kept as text), and a word reported as judged wrong is sent with its phrase. When the team publishes
    the open dataset (only the recordings whose readers agreed, anonymously), mark Audio as *shared* too.
  - **Personal info, Other info** (optional, only if the reader gives it): sex, age range, knowing tajweed and
    country, sent with shared recitations; for *App functionality*.
  - **App activity, Other actions**: collected, not shared, optional (only when signed in), for *App functionality*:
    the recitations, plans, wird and bookmarks kept with the account on the server.
  - **Device or other IDs**: collected, not shared, for *Analytics*: a random id the app makes for the install (not
    one of the phone's ids), with the reader's account when signed in.
  - **App info and performance, Diagnostics**: collected, not shared, for *Analytics*: the phone's make and model (or
    the browser), its system version, how fast the following model runs on it, how many recitations it followed,
    and the minutes recited on it.
  - Nothing else: no location, contacts, photos, files or crash logs.

## The first upload

1. Testing, Closed testing: a track, its testers (the 12 emails), the app bundle, the release notes; then "Review
   release" and roll out. Testers join by the link the Console gives, then install from Play.
2. App signing (asked at the first upload): let Google create the app signing key (recommended: the upload key can
   be replaced if lost). Then copy Play's app signing SHA-1 (Test and release, App integrity) into Firebase (Project
   settings, the Android app, Add fingerprint), or Google sign-in fails in the Play build.
   (Phones with the GitHub APK must uninstall it before installing from Play: the signing keys differ.)
3. After 14 days with 12 testers: apply for production (Dashboard).
