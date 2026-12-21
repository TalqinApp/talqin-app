// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Talqin - تلقين';

  @override
  String get homeHeadline => 'Talqin follows you word by word';

  @override
  String get homeToday => 'Today';

  @override
  String get homeMemorize => 'Memorize and review';

  @override
  String get homeLearn => 'Learn and understand';

  @override
  String get adhkarTitle => 'Daily adhkar';

  @override
  String get adhkarHelp =>
      'A collection of daily supplications and remembrances for everyday Muslim life.';

  @override
  String get tafsirTitle => 'Tafsir';

  @override
  String get tafsirHelp => 'Al-Muyassar, al-Sa\'di, Ibn Kathir and others';

  @override
  String get asbabTitle => 'Reasons of revelation';

  @override
  String get asbabHelp => 'Why an ayah was revealed, and in what context';

  @override
  String get wordsTitle => 'Word meanings';

  @override
  String get wordsHelp => 'An explanation of the meanings of Quranic words.';

  @override
  String get tajweedTitle => 'Tajweed rules';

  @override
  String get tajweedHelp => 'Books on the rules of Warsh';

  @override
  String get mutunTitle => 'Quranic mutun';

  @override
  String get mutunHelp =>
      'A collection of Tajweed poems for reading and memorization.';

  @override
  String get hadithTitle => 'Hadiths';

  @override
  String get hadithHelp =>
      'A collection of Prophetic hadiths with simple explanations of their meanings.';

  @override
  String get navAccount => 'Account';

  @override
  String get navSupport => 'Support';

  @override
  String get continueTitle => 'Continue where you stopped';

  @override
  String get startFatiha => 'Start reciting';

  @override
  String get continueAction => 'Continue';

  @override
  String get tileSurahTitle => 'Index';

  @override
  String get mistakesComingTitle => 'Mistake detection is coming soon';

  @override
  String get mistakesComingBody =>
      'We’re working to improve the accuracy of our AI model in detecting recitation mistakes. This feature will be available soon, Insha’Allah. Until then, you can use the app to follow your recitation word by word.';

  @override
  String get mistakesSoonBadge => 'Not available yet, coming soon';

  @override
  String get soonBadge => 'Coming soon';

  @override
  String get mistakesSoonTitle =>
      'Mistake detection is not available right now';

  @override
  String get mistakesSoonBody =>
      'The mistake detection server is not answering right now. Use Follow only meanwhile, and try again in a little while.';

  @override
  String get modeMemorizeTitle => 'Mistake detection';

  @override
  String get modeFollowTitle => 'Follow only';

  @override
  String get modeFindTitle => 'Find an ayah';

  @override
  String get modeFindHelp =>
      'Find a verse by voice or text and jump directly to its location in the Quran.';

  @override
  String get disclaimer =>
      'Mistake detection uses an AI model that may make errors. It is intended as a learning aid only and is no substitute for a qualified, certified Quran teacher.';

  @override
  String get deviceReady => 'Ready';

  @override
  String deviceLoading(int percent) {
    return 'Getting ready $percent%';
  }

  @override
  String get deviceChecking => 'Getting ready…';

  @override
  String get deviceServer => 'Not available right now';

  @override
  String get deviceSlow => 'Your device is too slow to follow your recitation.';

  @override
  String get deviceError => 'Could not get ready';

  @override
  String get startTitle => 'Search for a surah';

  @override
  String get startAuto => 'Found from your recitation';

  @override
  String get searchSurah => 'Search for a surah';

  @override
  String get searchHint => 'A surah\'s name or a page number';

  @override
  String goToPage(int page) {
    return 'Go to page $page';
  }

  @override
  String get noSurahFound => 'No surah with that name';

  @override
  String ayahCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ayahs',
      one: '1 ayah',
    );
    return '$_temp0';
  }

  @override
  String pageN(int page) {
    return 'Page $page';
  }

  @override
  String juzN(int juz) {
    return 'Juz $juz';
  }

  @override
  String hizbN(int hizb) {
    return 'Hizb $hizb';
  }

  @override
  String ayahN(int ayah) {
    return 'Ayah $ayah';
  }

  @override
  String ayahRange(int from, int to) {
    return 'Ayahs $from–$to';
  }

  @override
  String get basmala => 'Basmala';

  @override
  String surahName(String name) {
    return 'Surah $name';
  }

  @override
  String get startReciting => 'Start reciting';

  @override
  String get stop => 'Stop';

  @override
  String get statusSearchStart => 'Recite from anywhere…';

  @override
  String get statusSearching => 'Finding your place…';

  @override
  String get statusListening => 'Listening…';

  @override
  String get statusFinishing => 'Finishing analysis of the last phrase…';

  @override
  String get statusConnecting => 'Connecting…';

  @override
  String elsewhereAsk(String surah, int ayah) {
    return 'You are reciting from $surah, ayah $ayah. Go there?';
  }

  @override
  String get goThere => 'Go there';

  @override
  String get stayHere => 'Stay here';

  @override
  String placeGuess(int percent) {
    return 'Likely place ($percent%), keep reciting…';
  }

  @override
  String get notPlacedYet => 'Your place is not found yet, keep reciting…';

  @override
  String get startToShowText => 'Tap the microphone and start reciting.';

  @override
  String get hideText => 'Hide the text';

  @override
  String get countOk => 'Correct';

  @override
  String get countTashkeel => 'Tashkeel';

  @override
  String get countLetter => 'Letters';

  @override
  String get countMissing => 'Missed';

  @override
  String get countUnsure => 'Not sure';

  @override
  String get countExtra => 'Extra';

  @override
  String get tapWordHint => 'Tap any word to hear your recitation.';

  @override
  String get followTapHint => 'Long-press a word to view verse options.';

  @override
  String get stopTitle => 'Stop reciting?';

  @override
  String get stopBody => 'Talqin will stop following your recitation.';

  @override
  String get keepReciting => 'Keep reciting';

  @override
  String get summaryTitle => 'Your recitation';

  @override
  String summaryWords(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count words',
      one: '1 word',
      zero: 'No words heard',
    );
    return '$_temp0';
  }

  @override
  String get summaryMistakes => 'To review';

  @override
  String get summaryNoMistakes => 'No mistakes found. Well done!';

  @override
  String get summaryNothing => 'Nothing was heard yet.';

  @override
  String get newRecitation => 'Recite again';

  @override
  String get done => 'Done';

  @override
  String get showResult => 'Result';

  @override
  String get verdictOk => 'Correct';

  @override
  String get verdictTashkeel => 'Tashkeel mistake';

  @override
  String get verdictLetter => 'Letter mistake';

  @override
  String get verdictMissing => 'Missed word';

  @override
  String get verdictUnsure => 'Not sure';

  @override
  String get verdictExtra => 'Extra word';

  @override
  String get helpTashkeel =>
      'The letters are correct, but the diacritics are incorrect.';

  @override
  String get helpLetter => 'The app heard different letters.';

  @override
  String get helpMissing => 'This word was not heard in your recitation.';

  @override
  String get helpExtra =>
      'The app detected speech that wasn\'t part of the ayah between two words.';

  @override
  String get modelUnsure => 'the model is not sure';

  @override
  String get expected => 'Correct';

  @override
  String get heardFromYou => 'What the app heard';

  @override
  String get correctWays => 'Correct ways to say this word';

  @override
  String confidence(String percent) {
    return 'Model confidence: $percent%';
  }

  @override
  String get playWord => 'Your recitation of this word';

  @override
  String get playPhrase => 'The whole phrase';

  @override
  String get reciterUnavailable =>
      'The reciter\'s audio cannot be had now. Check your internet connection.';

  @override
  String get pause => 'Pause';

  @override
  String get resume => 'Resume';

  @override
  String get findPrompt =>
      'Find a verse by reciting a few words into the microphone or typing them in the search bar.';

  @override
  String get findSearching => 'Looking for the ayah…';

  @override
  String get findListening => 'Recite a few words…';

  @override
  String findPlaces(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count places: tap the one you want',
      one: '1 place: tap it to open it',
    );
    return '$_temp0';
  }

  @override
  String get findNone =>
      'Nothing clear was heard. Tap the microphone and recite a few more words.';

  @override
  String get findUnsure =>
      'If this is not what you recited, tap the microphone and recite again with more words.';

  @override
  String get findTypeHint => 'Or type words from the ayah';

  @override
  String get findTypedNone =>
      'No verse found with these words. Check your spelling or try other words from the verse.';

  @override
  String get errorConnect =>
      'Could not reach the server. Check your internet connection.';

  @override
  String errorServer(String message) {
    return 'Server error: $message';
  }

  @override
  String get errorMic => 'Allow the app to use your microphone.';

  @override
  String get errorMicBusy => 'The microphone could not start.';

  @override
  String get errorFirstLoad =>
      'Could not load the Mushaf. An internet connection is required to download it.';

  @override
  String get retry => 'Try again';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get sectionAppearance => 'Appearance';

  @override
  String get language => 'Language';

  @override
  String get theme => 'Theme';

  @override
  String get themeSystem => 'Automatic';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get quranTextSize => 'Mushaf text size';

  @override
  String get pageLook => 'Page look';

  @override
  String get pageColors => 'Tajweed colours';

  @override
  String get pageColorsHelp => 'Show and hide Tajweed colors';

  @override
  String get pageFrame => 'Frame and colour key';

  @override
  String get pageFrameHelp => 'Toggle to show or hide the Mushaf page borders';

  @override
  String get pageMargins => 'Page margins';

  @override
  String get pageMarginsHelp =>
      'Show the margin around the text, or hide it to make the words bigger';

  @override
  String get pageWarmth => 'Warmth';

  @override
  String get pageWarmthHelp => 'A warm, eye-friendly page background';

  @override
  String get textLookTitle => 'Page colour';

  @override
  String get textLookApp => 'As the app';

  @override
  String get textLookWarm => 'Warm';

  @override
  String get otherButtons => 'Other buttons';

  @override
  String get sectionReciting => 'Reciting';

  @override
  String get haptics => 'Vibration';

  @override
  String get hapticsHelp => 'When starting, stopping and finding your place';

  @override
  String get sounds => 'Start and stop sound';

  @override
  String get soundsHelp =>
      'Play a notification sound when recitation starts and stops';

  @override
  String get sectionDevice => 'Following';

  @override
  String get deviceSwitch => 'Recitation following';

  @override
  String get deviceSwitchHelp => 'Talqin follows your recitation word by word.';

  @override
  String deviceSpeed(String score) {
    return 'Ready · performance $score';
  }

  @override
  String get save => 'Save';

  @override
  String get cancel => 'Cancel';

  @override
  String get sectionAbout => 'About';

  @override
  String versionN(String version) {
    return 'Version $version';
  }

  @override
  String get licenses => 'Licenses';

  @override
  String get licensesHelp => 'Sources and Tools Used in the App';

  @override
  String get countsTitle => 'Heard so far';

  @override
  String get setupStart => 'Start';

  @override
  String get errorNeedsServer =>
      'Could not reach the mistake detection server. Check your internet connection, or recite with Follow only.';

  @override
  String get followInstead => 'Follow only';

  @override
  String errorEarLoading(int percent) {
    return 'Following is getting ready ($percent%). Start again in a moment.';
  }

  @override
  String get errorEarFailed =>
      'Following could not get ready. Check your internet connection, then try again.';

  @override
  String get errorEarSlow =>
      'Your device is too slow for recitation tracking. You can still read and listen as usual, or switch to a faster device to track your recitation.';

  @override
  String get errorEarBehind =>
      'Tracking couldn’t keep up. Close some other apps and try again.';

  @override
  String get statusLoadingModel => 'Getting ready…';

  @override
  String get homeTitle => 'Home';

  @override
  String get optionMistakes => 'Mistakes';

  @override
  String get optionHide => 'Hide';

  @override
  String get mistakesOnHint => 'Mistake detection on';

  @override
  String get mistakesOffHint => 'Mistake detection off: Follow only';

  @override
  String get memorizeTapHint => 'Press the mic and recite';

  @override
  String get peekHint => 'Hold a hidden word to see it';

  @override
  String get signIn => 'Sign in';

  @override
  String get signInGoogle => 'Continue with Google';

  @override
  String get signingIn => 'Signing in…';

  @override
  String get signInFailed =>
      'Could not sign in. Check your internet connection, then try again.';

  @override
  String get signInUnavailable =>
      'Signing in is not available in this version yet.';

  @override
  String get fullScreen => 'Full screen';

  @override
  String get mutTitle => 'Mutashabihat';

  @override
  String get mutCardHelp => 'Ayahs that look alike, and what tells them apart';

  @override
  String get mutHelp =>
      'Similar ayahs that are easy to mix up, with differing words highlighted in color. Tap any ayah to open it in the Quran.';

  @override
  String get mutSurah => 'Surah';

  @override
  String get mutReview => 'Review mode';

  @override
  String get mutReviewHelp => 'Hide similar ayahs and test your memory.';

  @override
  String mutWholeSurah(String name) {
    return 'All of Surah $name';
  }

  @override
  String get mutNone => 'No similar ayahs found here.';

  @override
  String mutShow(int count) {
    return 'Show the similar ayahs ($count)';
  }

  @override
  String mutAyahRange(int from, int to) {
    return 'Ayahs $from–$to';
  }

  @override
  String mutAyahPart(int ayah) {
    return 'Part of ayah $ayah';
  }

  @override
  String mutAyahRangePart(int from, int to) {
    return 'Parts of ayahs $from–$to';
  }

  @override
  String mutAction(int count) {
    return 'Similar ayahs ($count)';
  }

  @override
  String get mutNoneAyah => 'No similar ayahs found.';

  @override
  String get mutCredit =>
      'Source: Quran_Mutashabihat_Data by Waqar144 (CC0 license), based on the work of the reciter Idris Al-Asim (may Allah have mercy on him). Verse numbering was converted from Hafs to Warsh. Some similar ayahs may differ in the Warsh narration due to differences between the two narrations.';

  @override
  String get signOut => 'Sign out';

  @override
  String get signOutTitle => 'Sign out?';

  @override
  String get signOutBody =>
      'Your data is saved in your account and will be available when you sign back in.';

  @override
  String get deleteAccount => 'Delete account';

  @override
  String get deleteAccountHelp =>
      'Your account and everything kept in it are deleted for good.';

  @override
  String get deleteAccountTitle => 'Delete your account?';

  @override
  String get deleteAccountBody =>
      'Are you sure you want to delete your account? Your account and all its data will be permanently deleted. This action cannot be undone.';

  @override
  String get deleteAction => 'Delete';

  @override
  String get accountDeleted => 'Your account was deleted.';

  @override
  String get deleteFailed =>
      'Could not delete the account. Check your internet connection, then try again.';

  @override
  String get statsTitle => 'Your statistics';

  @override
  String streakCaption(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'days in a row',
      one: 'day in a row',
    );
    return '$_temp0';
  }

  @override
  String streakDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days in a row',
      one: '1 day in a row',
      zero: 'Your statistics',
    );
    return '$_temp0';
  }

  @override
  String streakBest(int count) {
    return 'Longest: $count';
  }

  @override
  String get streakDone => 'Today counts in your streak';

  @override
  String get streakKeep =>
      'Recite at least one ayah every day to keep your streak going';

  @override
  String get streakStart => 'Start your streak by reciting the Quran';

  @override
  String get statsToday => 'Today';

  @override
  String get statsTime => 'Time';

  @override
  String get statsAyahs => 'Ayahs';

  @override
  String get statsDays => 'Days of recitation';

  @override
  String get statsWeek => 'Last 7 days';

  @override
  String statsWeekTotal(String time) {
    return 'Total $time';
  }

  @override
  String get statsCalendar => 'Your days of recitation';

  @override
  String get statsLess => 'Less';

  @override
  String get statsMore => 'More';

  @override
  String get statsQuran => 'The Quran you have recited';

  @override
  String statsCoverageWords(String words, String total) {
    return '$words of $total words';
  }

  @override
  String get statsByJuz => 'Juz';

  @override
  String get statsByHizb => 'Hizb';

  @override
  String get statsHizbHelp => 'Each hizb darkens as you recite more of it';

  @override
  String statsHizbN(int hizb, String percent) {
    return 'Hizb $hizb: $percent% of it';
  }

  @override
  String get statsJuzHelp => 'Each juz darkens as you recite more of it';

  @override
  String statsJuzN(int juz, String percent) {
    return 'Juz $juz: $percent% of it';
  }

  @override
  String get statsTotal => 'Since you started';

  @override
  String durationM(int m) {
    return '$m min';
  }

  @override
  String durationHM(int h, int m) {
    return '$h h $m min';
  }

  @override
  String get wirdTitle => 'Your daily wird';

  @override
  String get wirdPick => 'Choose your daily wird';

  @override
  String get wirdPickHelp => 'Set your daily goal with a reminder';

  @override
  String get wirdDoneToday => 'Today\'s wird is done';

  @override
  String get wirdContinue => 'Continue reciting';

  @override
  String get wirdGoal => 'Your goal each day';

  @override
  String get statsPages => 'Pages';

  @override
  String wirdMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minutes',
      one: '1 minute',
    );
    return '$_temp0';
  }

  @override
  String wirdPages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pages',
      one: '1 page',
    );
    return '$_temp0';
  }

  @override
  String wirdOfMinutes(String done, int goal) {
    String _temp0 = intl.Intl.pluralLogic(
      goal,
      locale: localeName,
      other: '$goal minutes',
      one: '1 minute',
    );
    return '$done of $_temp0';
  }

  @override
  String wirdOfPages(String done, int goal) {
    String _temp0 = intl.Intl.pluralLogic(
      goal,
      locale: localeName,
      other: '$goal pages',
      one: '1 page',
    );
    return '$done of $_temp0';
  }

  @override
  String wirdOfAyahs(String done, int goal) {
    String _temp0 = intl.Intl.pluralLogic(
      goal,
      locale: localeName,
      other: '$goal ayahs',
      one: '1 ayah',
    );
    return '$done of $_temp0';
  }

  @override
  String wirdKhatma(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'A khatma about every $days days',
      one: 'A khatma every day',
    );
    return '$_temp0';
  }

  @override
  String get wirdCustom => 'Other';

  @override
  String get wirdCustomTitle => 'Your own goal';

  @override
  String get wirdCustomMinutes => 'How many minutes a day?';

  @override
  String wirdHizbs(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hizb',
      one: '1 hizb',
    );
    return '$_temp0';
  }

  @override
  String wirdJuzs(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count juz',
      one: '1 juz',
    );
    return '$_temp0';
  }

  @override
  String wirdOfHizbs(String done, int goal) {
    String _temp0 = intl.Intl.pluralLogic(
      goal,
      locale: localeName,
      other: '$goal hizb',
      one: '1 hizb',
    );
    return '$done of $_temp0';
  }

  @override
  String wirdOfJuzs(String done, int goal) {
    String _temp0 = intl.Intl.pluralLogic(
      goal,
      locale: localeName,
      other: '$goal juz',
      one: '1 juz',
    );
    return '$done of $_temp0';
  }

  @override
  String get wirdCustomHizbs => 'How many hizb a day?';

  @override
  String get wirdCustomJuzs => 'How many juz a day?';

  @override
  String get wirdCustomPages => 'How many pages a day?';

  @override
  String get wirdCustomAyahs => 'How many ayahs a day?';

  @override
  String wirdCustomRange(int most) {
    return 'From 1 to $most';
  }

  @override
  String get wirdMarkHint =>
      'Did you read your wird without using the microphone?';

  @override
  String get wirdMark => 'I\'ve completed my wird';

  @override
  String get wirdMarkedToday => 'You\'ve completed today\'s wird';

  @override
  String get wirdUnmark => 'Undo';

  @override
  String get wirdRemind => 'Remind me';

  @override
  String wirdRemindHelp(String time) {
    return 'You\'ll receive a daily reminder at $time to complete your wird';
  }

  @override
  String get wirdRemindTime => 'Reminder time';

  @override
  String get wirdRemindDenied =>
      'Notifications are disabled. Enable them in your device settings to receive reminders.';

  @override
  String get wirdBattery =>
      'To make sure you receive reminders, allow the app to run in the background in your battery settings.';

  @override
  String get wirdStop => 'Stop the wird';

  @override
  String wirdReminderBody(String goal) {
    return 'A reminder for your wird: $goal. Continue your recitation.';
  }

  @override
  String get wirdChannel => 'Wird reminders';

  @override
  String lessonAyah(String surah, int ayah) {
    return '$surah: ayah $ayah';
  }

  @override
  String lessonAyahs(String surah, int from, int to) {
    return '$surah: ayahs $from–$to';
  }

  @override
  String get reviewTitle => 'Review';

  @override
  String get reviewToday => 'Due today: recite it from memory';

  @override
  String reviewLate(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Due $count days ago',
      one: 'Due yesterday',
    );
    return '$_temp0: recite it now';
  }

  @override
  String planLesson(int n) {
    return 'Lesson $n';
  }

  @override
  String get repeatHint =>
      'Tap the microphone and repeat the ayahs as you read along. Each completed recitation counts.';

  @override
  String get reciteHint =>
      'The text is hidden: tap the microphone and recite the ayahs from memory.';

  @override
  String get listenShort => 'Listen to the reciter read the ayahs';

  @override
  String get repeatShort => 'Repeat the ayahs as you read them';

  @override
  String get testShort => 'Recite the part from memory';

  @override
  String get reciteShort => 'Recite the ayahs from memory';

  @override
  String get micListen => 'Tap to listen';

  @override
  String get micRepeat => 'Tap to repeat';

  @override
  String get micRecite => 'Tap to recite';

  @override
  String get micRead => 'Tap and read';

  @override
  String get stepHow => 'How?';

  @override
  String get whatIsThis => 'What is this?';

  @override
  String get listenHint =>
      'Tap ▶ below and listen to the reciter read the ayahs.';

  @override
  String get audioUnavailable =>
      'The reciter\'s audio is currently unavailable. You can skip it or try again later.';

  @override
  String reviewDone(String title) {
    return 'You reviewed $title';
  }

  @override
  String lessonDone(String title) {
    return 'You learned $title';
  }

  @override
  String get stepListen => 'Listen';

  @override
  String get stepRepeat => 'Repeat';

  @override
  String get stepRecite => 'Recite';

  @override
  String get skipSteps => 'Skip to the next step';

  @override
  String get stepBack => 'Previous step';

  @override
  String get peekCost =>
      'You can reveal the word by long-pressing it, but you\'ll lose a star';

  @override
  String peekLimit(int count) {
    return 'You can see $count words at most. Go over these ayahs again, then recite them from memory.';
  }

  @override
  String get wellDone => 'Well done!';

  @override
  String pointsN(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count points',
      one: '1 point',
    );
    return '$_temp0';
  }

  @override
  String get badgeNew => 'New badge';

  @override
  String badgesN(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count badges',
      one: '1 badge',
      zero: 'No badges yet',
    );
    return '$_temp0';
  }

  @override
  String levelN(int n) {
    return 'Level $n';
  }

  @override
  String get levelLabel => 'Level';

  @override
  String levelNext(String points) {
    return 'Left to reach the next level: $points';
  }

  @override
  String get pointsHow =>
      'Earn one point for every ayah you recite, and bonus points for listening, repeating, lessons, revision and memorization challenges. The more stars you earn, the more points you get.';

  @override
  String get achievementsTitle => 'Your achievements';

  @override
  String badgeEarned(String date) {
    return 'Earned on $date';
  }

  @override
  String get badgeFirstLesson => 'First lesson';

  @override
  String get badgeFirstLessonWhy => 'You finished your first lesson';

  @override
  String get badgeTenLessons => 'Ten lessons';

  @override
  String get badgeTenLessonsWhy => 'You finished ten lessons';

  @override
  String get badgeFirstSurah => 'A whole surah';

  @override
  String get badgeFirstSurahWhy => 'You memorized a whole surah';

  @override
  String get badgeAyahs100 => '100 ayahs';

  @override
  String get badgeAyahs100Why => 'Memorized 100 ayahs in your lessons';

  @override
  String get badgeReviewer => 'Reviewer';

  @override
  String get badgeReviewerWhy => 'You did ten reviews';

  @override
  String get badgeChallenge => 'Challenge';

  @override
  String get badgeChallengeWhy => 'You finished a challenge in time';

  @override
  String get badgeStreak7 => 'A week';

  @override
  String get badgeStreak7Why => 'You recited seven days in a row';

  @override
  String get badgeStreak30 => 'A month';

  @override
  String get badgeStreak30Why => 'Thirty consecutive days of Quran recitation';

  @override
  String get badgePages100 => 'A hundred pages';

  @override
  String get badgePages100Why => 'You recited a hundred pages';

  @override
  String get badgeKhatma => 'Khatma';

  @override
  String get badgeKhatmaWhy => 'You recited the whole Quran';

  @override
  String get plansTitle => 'Memorization plans';

  @override
  String get plansYours => 'Your plans';

  @override
  String get moreBelow => 'More below';

  @override
  String get planStart => 'Start a memorization plan';

  @override
  String get planStartHelp => 'Listen, repeat, then recite';

  @override
  String get planNew => 'New plan';

  @override
  String get planDelete => 'Delete the plan';

  @override
  String get planEdit => 'Edit the plan';

  @override
  String get planDeleteAsk => 'Delete this plan and its progress?';

  @override
  String planLessonsOf(int done, int total) {
    return 'Lessons done: $done of $total';
  }

  @override
  String planLate(String date) {
    return 'The challenge ended on $date: finish it now';
  }

  @override
  String planDaysLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days left',
      one: '1 day left',
      zero: 'Last day today',
    );
    return '$_temp0';
  }

  @override
  String get planFinished => 'You finished the whole plan';

  @override
  String get planTodayDone => 'Today\'s lesson is done';

  @override
  String get planContinue => 'Continue the lesson';

  @override
  String get planBegin => 'Start the lesson';

  @override
  String get lessonNotStarted => 'Not started yet';

  @override
  String get lessonStarted => 'Started';

  @override
  String get todayLesson => 'Today\'s lesson';

  @override
  String get todayLessonDone => 'Well done: today\'s lesson is finished';

  @override
  String todayNextLesson(String day) {
    return 'Next lesson: $day';
  }

  @override
  String get todayOpenReview => 'Open the review';

  @override
  String reviewsDue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count reviews today',
      one: '1 review today',
    );
    return '$_temp0';
  }

  @override
  String get presetJuzAmma => 'Juz Amma';

  @override
  String get presetMulkWeek => 'Al-Mulk';

  @override
  String get presetKahfMonth => 'Al-Kahf';

  @override
  String get presetYasinWeeks => 'Ya-Sin';

  @override
  String get presetBaqara => 'Al-Baqarah';

  @override
  String get planReciter => 'Reciter';

  @override
  String get planReady => 'Ready plans';

  @override
  String get planSurah => 'Surah';

  @override
  String get planScopeSurah => 'Surah';

  @override
  String get planScopeJuz => 'Juz';

  @override
  String get planScopeSurahs => 'Surahs';

  @override
  String get planScopeJuzs => 'Several juz';

  @override
  String get planJuz => 'Juz';

  @override
  String get planFromSurah => 'From surah';

  @override
  String get planToSurah => 'To surah';

  @override
  String get planFromJuz => 'From juz';

  @override
  String get planToJuz => 'To juz';

  @override
  String get planJuzBack => 'Start from the juz\'s end';

  @override
  String get planJuzBackHelp => 'Its last surahs first, each from its start';

  @override
  String get planScopeHizb => 'Hizb';

  @override
  String get planScopeHizbs => 'Several hizb';

  @override
  String get planHizb => 'Hizb';

  @override
  String get planFromHizb => 'From hizb';

  @override
  String get planToHizb => 'To hizb';

  @override
  String get planHizbBack => 'Start from the hizb\'s end';

  @override
  String planHizbRange(int from, int to) {
    return 'From hizb $from to hizb $to';
  }

  @override
  String planSurahRange(String from, String to) {
    return 'From $from to $to';
  }

  @override
  String planJuzRange(int from, int to) {
    return 'From juz $from to juz $to';
  }

  @override
  String planAyahsRange(int from, int to) {
    return 'Ayahs $from–$to';
  }

  @override
  String get planByAyahs => 'Ayahs a day';

  @override
  String get planByDays => 'By a day';

  @override
  String get planAyahsLabel => 'Ayahs a day';

  @override
  String get planDaysLabel => 'Finish in (days)';

  @override
  String get planCreate => 'Start the plan';

  @override
  String get planPaceKept =>
      'The lessons you did stay as they are: the new pace starts from the next lesson.';

  @override
  String planInDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'A challenge: done in $count days',
      one: 'A challenge: done in a day',
    );
    return '$_temp0';
  }

  @override
  String get listenAyah => 'Listen to the ayah';

  @override
  String get listenBasmala => 'Listen to the basmala';

  @override
  String get listenFromHere => 'Listen from here';

  @override
  String get reciteFromHere => 'Recite from this ayah yourself';

  @override
  String get deleteServerFailed =>
      'Could not delete. Check your internet connection and try again.';

  @override
  String get shareSwitch => 'Share my recitations';

  @override
  String get shareSwitchHelp => 'To develop and improve the AI model.';

  @override
  String get shareSwitchHelpGuest => 'Sent without your personal information.';

  @override
  String get aboutYouTitle => 'About you (optional)';

  @override
  String get aboutYouHelp =>
      'It helps us review the data and train and improve the model.';

  @override
  String get publishSwitch => 'Publish in an open dataset';

  @override
  String get publishSwitchHelp =>
      'Recordings are shared without your name or any account information to support research and the development of Quranic projects.';

  @override
  String get sexLabel => 'Sex';

  @override
  String get sexMale => 'Male';

  @override
  String get sexFemale => 'Female';

  @override
  String get ageLabel => 'Age';

  @override
  String get ageUnder18 => 'Under 18';

  @override
  String get ageOver50 => 'Over 50';

  @override
  String get tajweedLabel => 'Tajweed';

  @override
  String get tajweedKnows => 'I know the rules';

  @override
  String get tajweedUnknown => 'I don\'t';

  @override
  String get notSaid => 'Not said';

  @override
  String get deleteShared => 'Ask us to delete the recitations I shared';

  @override
  String contactDeleteShared(String id) {
    return 'Please delete the recitations I shared.\n\nApp install id: $id';
  }

  @override
  String get deleteAlsoShared => 'Also delete the recitations I shared';

  @override
  String get deleteAlsoSharedHelp =>
      'Sharing your recitation helps improve the accuracy of the AI model.';

  @override
  String get bookmarks => 'Bookmarks';

  @override
  String get bookmarkAyah => 'Bookmark this ayah';

  @override
  String get bookmarkedAyah => 'Bookmarked (tap to remove)';

  @override
  String get bookmarkPage => 'Bookmark this page';

  @override
  String get bookmarkedPage => 'This page is bookmarked (tap to remove)';

  @override
  String get bookmarkDelete => 'Delete';

  @override
  String get aiNoteTitle => 'Alert';

  @override
  String get aiNoteDontShow => 'Don\'t show this again';

  @override
  String get aiNoteOk => 'OK';

  @override
  String get aiNoteIcon => 'About finding mistakes';

  @override
  String licensesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count licenses',
      one: '1 license',
    );
    return '$_temp0';
  }

  @override
  String get updateTitle => 'A new version of Talqin';

  @override
  String get updateWhatsNew => 'What\'s new';

  @override
  String get updateNow => 'Update';

  @override
  String get updateBody =>
      'Update the app to get the latest improvements and fixes.';

  @override
  String get updateLater => 'Later';

  @override
  String get countryLabel => 'Country';

  @override
  String get countrySearch => 'Search for a country';

  @override
  String get ayahBefore => 'Previous ayah';

  @override
  String get ayahAfter => 'Next ayah';

  @override
  String get playSpeed => 'Reading speed';

  @override
  String get lessonSkipped =>
      'Recite the remaining words and ayahs to complete the lesson.';

  @override
  String get startOver => 'Start over';

  @override
  String get bookmarkRename => 'Name the bookmark';

  @override
  String get bookmarkNameHint => 'For example: daily wird ';

  @override
  String get bookmarkPages => 'Pages';

  @override
  String get bookmarkAyahs => 'Ayahs';

  @override
  String bookmarkMoved(String name, int page) {
    return '“$name” is now on page $page';
  }

  @override
  String bookmarkSaveHere(int page) {
    return 'Save page $page in it';
  }

  @override
  String get bookmarksEmptyPages => 'No saved pages yet.';

  @override
  String get bookmarksEmptyPagesHome => 'No saved pages yet.';

  @override
  String get bookmarksEmptyAyahs => 'No saved ayahs yet.';

  @override
  String get undo => 'Undo';

  @override
  String get more => 'More';

  @override
  String get planReadyHelp => 'Started with one tap.';

  @override
  String get planWhat => 'What do you want to memorize?';

  @override
  String get planHowMuch => 'How much each day?';

  @override
  String get planHowMuchHelp =>
      'The number of ayahs or pages you want to memorize each day, or the timeframe you plan to complete your memorization in.';

  @override
  String planReadyStarted(int percent) {
    return 'Started · $percent%';
  }

  @override
  String get planReadyDone => 'Done';

  @override
  String get presetJuzAmmaAbout =>
      'From Surah An-Nas to Surah An-Naba, starting from the end.';

  @override
  String get presetMulkAbout => 'All of Al-Mulk, a page a day.';

  @override
  String get presetKahfAbout => 'All of Al-Kahf, a page a day.';

  @override
  String get presetYasinAbout => 'All of Ya-Sin, a page a day.';

  @override
  String get presetBaqaraAbout => 'All of Al-Baqarah, a page a day.';

  @override
  String get scrollDownHint => 'Scroll down to go from page to page';

  @override
  String get contactTitle => 'Contact us';

  @override
  String get contactSubtitle => 'A question, a problem or an idea';

  @override
  String get contactHelp => 'Feel free to contact us.';

  @override
  String get contactQuestion => 'Question';

  @override
  String get contactProblem => 'Problem';

  @override
  String get contactIdea => 'Idea';

  @override
  String get contactName => 'Name';

  @override
  String get contactEmail => 'Email';

  @override
  String get contactBadEmail => 'Enter a valid email address.';

  @override
  String get contactRequired => 'This is needed.';

  @override
  String get contactMessageQuestion => 'Your question';

  @override
  String get contactMessageProblem =>
      'What happened? Tell us about the problem you encountered.';

  @override
  String get contactMessageIdea => 'Your idea';

  @override
  String get contactSend => 'Send';

  @override
  String get contactSending => 'Sending…';

  @override
  String get contactSent => 'We got your message';

  @override
  String get contactSentHelp =>
      'Thank you for reaching out, we\'ve received your message.';

  @override
  String get contactBack => 'Back';

  @override
  String get contactAnother => 'Send another message';

  @override
  String get contactNoConnection =>
      'Could not send it. Check your internet connection, then try again.';

  @override
  String get contactGithubHelp =>
      'If you can’t send your message here, you can reach us through GitHub Issues. Keep in mind that anything you post there is public and requires a GitHub account. Avoid sharing any personal information.';

  @override
  String get contactOnGithub => 'Contact on GitHub';

  @override
  String get errorQuiet => 'Session stopped because of inactivity.';

  @override
  String get shareNoMore => 'Don\'t ask me again';

  @override
  String lineQueue(int position, String wait) {
    return 'You\'re number $position in the queue (about $wait). Keep reciting, and we\'ll show you any mistakes as soon as it\'s your turn.';
  }

  @override
  String waitSeconds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count seconds',
      one: '1 second',
    );
    return '$_temp0';
  }

  @override
  String waitMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minutes',
      one: '1 minute',
    );
    return '$_temp0';
  }

  @override
  String get offBusy =>
      'The mistake detection server is busy right now, so please try again shortly. You can continue reciting without error detection.';

  @override
  String get offFull =>
      'The mistake detection server is full right now, so please try again shortly. You can continue reciting without error detection.';

  @override
  String get offDown =>
      'The mistake detection server is stopped right now, so please try again shortly. You can continue reciting without error detection.';

  @override
  String get offElsewhere =>
      'Mistake detection now follows your latest recitation. Following goes on.';

  @override
  String offLimit(String time, String when) {
    return 'You\'ve used up your available error detection time for today ($time). You can use it again $when, or continue reciting without error detection.';
  }

  @override
  String get limitTitle =>
      'You\'ve reached your daily limit for error detection.';

  @override
  String get atMidnight => 'at midnight';

  @override
  String atHour(String time) {
    return 'at $time';
  }

  @override
  String leftMinutesShort(int count) {
    return '$count min left';
  }

  @override
  String timeLow(String time) {
    return 'Mistake detection: $time left today';
  }

  @override
  String get checkingToday => 'Mistake detection today';

  @override
  String checkingLeft(String left, String total, String when) {
    return '$left left of $total, back $when';
  }

  @override
  String get offSignIn =>
      'Sign in to use mistake detection, or continue reciting without it.';

  @override
  String get needSignIn => 'Sign in to use mistake detection.';

  @override
  String needSignInFree(String time) {
    return 'Mistake detection is free, $time a day, and needs an account.';
  }

  @override
  String get mistakesTitle => 'My mistakes';

  @override
  String mistakesEmpty(int count) {
    return 'No mistakes yet. Your $count most recent recitation mistakes will appear here until you delete them.';
  }

  @override
  String get mistakesStats => 'Statistics';

  @override
  String get mistakesHistory => 'History';

  @override
  String get mistakesWords => 'Words mistaken most';

  @override
  String get mistakesLetters => 'Letters and marks mistaken most';

  @override
  String get mistakesWeeks => 'Week by week';

  @override
  String mistakesPer100(String value) {
    return '$value per 100 words';
  }

  @override
  String mistakesTimes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count times',
      two: 'twice',
      one: 'once',
    );
    return '$_temp0';
  }

  @override
  String get mistakesDelete => 'Delete all my saved mistakes';

  @override
  String get mistakesDeleteSure =>
      'All saved mistakes will be permanently deleted.';

  @override
  String get mistakesMore => 'More';

  @override
  String get mistakesNeedInternet =>
      'Mistake detection requires an internet connection.';

  @override
  String get newTitle => 'A new recitation?';

  @override
  String get newBody =>
      'Your previous recitation results will disappear. Have you reviewed them?';

  @override
  String get newProSaved =>
      'Your mistakes are saved in My mistakes: you can review them later.';

  @override
  String get newStart => 'New recitation';

  @override
  String get mistakesCardHelp => 'Your saved mistakes and their statistics';

  @override
  String get mistakesSignIn =>
      'Sign in to save your mistakes, review them, and track your progress.';

  @override
  String get lessonCheckSoon =>
      'Mistake detection is coming soon: we\'re improving our models.';

  @override
  String get lessonNotChecked =>
      'Mistake detection was off during this recitation. Turn it on while reciting if you like.';

  @override
  String get lessonClean => 'You recited with no mistakes, maa shaa Allah.';

  @override
  String lessonMistakes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count mistakes in this recitation: they are coloured in the text.',
      one: '1 mistake in this recitation: it is coloured in the text.',
    );
    return '$_temp0';
  }

  @override
  String get reportThis => 'Did the app get it wrong?';

  @override
  String get reportDone => 'Reported';

  @override
  String get reportSending => 'Sending the report…';

  @override
  String get reportWhy => 'What happened?';

  @override
  String get reportHeardWrong => 'I read it right, but it heard it wrong';

  @override
  String get reportWaqf =>
      'It did not take the stop (or the joining) into account';

  @override
  String get reportAnotherWay =>
      'I read it another correct way in the Warsh riwayah';

  @override
  String get reportWrongWord => 'It judged another word than the one I read';

  @override
  String get reportNoise => 'There was noise, or the sound was cut';

  @override
  String get reportOther => 'Something else';

  @override
  String get reportMissed => 'I read it wrong, but it was marked correct';

  @override
  String get reportNote => 'A note (optional)';

  @override
  String get reportSend => 'Send the report';

  @override
  String get reportWhat => 'The recording will be sent to our team for review.';

  @override
  String get reportThanks => 'Thank you! Your report has been submitted.';

  @override
  String get appShortName => 'Talqin';

  @override
  String get next => 'Continue';

  @override
  String get introBody =>
      'It follows you as you recite, finds your mistakes, and helps you keep your wird and your memorization.';

  @override
  String get introFollow => 'Follows you';

  @override
  String get introMistakes => 'Finds mistakes';

  @override
  String get introWird => 'Wird and memorization';

  @override
  String get demoFollowPrompt => 'Tap the microphone and recite this ayah:';

  @override
  String get demoFollowClear => 'Recite clearly so the app hears you well.';

  @override
  String get demoFollowReady => 'One moment, getting ready to listen…';

  @override
  String get demoFollowDone =>
      'Well done! That is how Talqin follows you through the whole Mushaf.';

  @override
  String get demoFollowTitle => 'Recitation Tracking Feature';

  @override
  String get demoFollowBody =>
      'Recite, and Talqin follows you word by word. Try it now!';

  @override
  String get demoCantRecite => 'Skip';

  @override
  String get demoChecking => 'Checking your recitation';

  @override
  String get demoExample => 'An example of mistake detection';

  @override
  String get demoMistakesTitle => 'Your mistakes, after each pause';

  @override
  String get demoMistakesBody =>
      'Recite, and let Talqin catch your mistakes one by one.';

  @override
  String get demoTajweedSoon =>
      'Tajweed mistakes aren\'t detected yet, but we\'re working on adding this feature.';

  @override
  String demoStreak(int days) {
    return '$days days in a row';
  }

  @override
  String demoBestStreak(int days) {
    return 'Longest streak: $days days';
  }

  @override
  String get demoWirdToday => 'Today\'s wird';

  @override
  String demoWirdPages(int done, int total) {
    return '$done of $total pages';
  }

  @override
  String get demoPlan => 'Memorization plan: Al-Mulk';

  @override
  String get demoReview => 'Today\'s review';

  @override
  String get demoWirdTitle => 'Keep up your wird';

  @override
  String get demoWirdBody =>
      'Set your daily reading goal and get reminders. Organize your memorization and revision, and track your progress as you continue your journey with the Quran.';

  @override
  String get demoWirdBodyWeb =>
      'Set your daily reading goal. Organize your memorization and revision, and track your progress as you continue your journey with the Quran.';

  @override
  String get demoWirdNote =>
      'Every recitation is automatically added to your stats.';

  @override
  String get signUpTitle => 'Create your free account';

  @override
  String get signUpBody =>
      'Your account keeps your daily wird, plans, stats, and progress synced across all your devices.';

  @override
  String get signUpWithout => 'Continue without an account';

  @override
  String get signUpWithoutHelp =>
      'Everything works without an account, and your progress is saved on this device. An account lets you sync your progress across devices and is required for mistake detection. You can create one at any time.';

  @override
  String get signUpTerms => 'By continuing, you agree to the';

  @override
  String get signUpTermsLink => 'terms of use and privacy policy';

  @override
  String get termsAndPrivacy => 'Terms and privacy';

  @override
  String get mushafTitle => 'Mushaf settings';

  @override
  String get mushafBody =>
      'Choose the Mushaf you read in. You can change it later in the settings.';

  @override
  String get mushafStart => 'Start now';

  @override
  String get mushafMaghribi => 'Warsh · Maghribi dabt (original)';

  @override
  String get mushafMaghribiHelp =>
      'The King Fahd Complex\'s Warsh Mushaf font as it published it, in the Maghribi dabt.';

  @override
  String get mushafMashriqi => 'Warsh · Mashriqi dabt (modified)';

  @override
  String get mushafMashriqiHelp =>
      'The King Fahd Complex\'s Warsh Mushaf font, changed to the Mashriqi dabt by Duhaim al-Buraidi.';

  @override
  String mushafPages(int pages) {
    return '$pages pages';
  }

  @override
  String get settingListening => 'Listening';

  @override
  String get settingSpeed => 'Reading speed';

  @override
  String get sectionQuranLook => 'The Quran\'s look';

  @override
  String get settingMushaf => 'Mushaf and text size';

  @override
  String get sectionNotifications => 'Notifications';

  @override
  String get settingRemindHelp => 'A daily reminder of your wird';

  @override
  String get sectionDownloads => 'Downloads';

  @override
  String get settingAudio => 'Reciters\' audio on your device';

  @override
  String settingAudioSize(String size) {
    return '$size MB';
  }

  @override
  String get settingAudioHelp =>
      'Ayahs you listen to are downloaded for offline playback.';

  @override
  String get settingAudioClear => 'Delete';

  @override
  String get settingAudioClearTitle => 'Delete the reciters\' audio?';

  @override
  String get settingAudioClearBody =>
      'The ayahs stored on your device will be deleted and downloaded again when you listen to them.';

  @override
  String get sectionPrivacy => 'Privacy';

  @override
  String get profileTitle => 'Profile';

  @override
  String get aboutTalqin => 'About Talqin';

  @override
  String get sectionTalqin => 'Talqin';

  @override
  String get followUs => 'Follow us';

  @override
  String get aboutTalqinHelp => 'Talqin and its mission';

  @override
  String get aboutAyahRef => 'al-Qamar 54:17';

  @override
  String get aboutAyahMeaning =>
      'And We have certainly made the Quran easy to remember. So is there anyone who will be mindful?';

  @override
  String get aboutWhat1 =>
      'Talqin helps you recite, memorize and review the Quran in the riwayah of Warsh \'an Nafi\'. We hope it is a help to you, never a replacement for a teacher.';

  @override
  String get aboutWhat2 =>
      'Talqin listens to your recitation and follows it word by word, turning the pages with you. It helps you memorize with plans you set yourself and reviews on time, a daily wird, and mistake checking for letters, harakat and words. We are working hard to improve it, and to add checking for tajweed mistakes.';

  @override
  String get aboutWhyTitle => 'Why Warsh?';

  @override
  String get aboutWhy1 =>
      'Warsh \'an Nafi\' is the riwayah of most of North and West Africa, recited by millions of Muslims every day. Yet it has had little attention in modern tools, and little audio data exists for it.';

  @override
  String get aboutWhy2 => 'That’s why we started working to bridge this gap.';

  @override
  String get aboutSupportTitle => 'Support Talqin';

  @override
  String get aboutSupport1 => 'Talqin is completely free, with no ads.';

  @override
  String get aboutSupport2 =>
      'You can help improve it by sharing your recitations, reporting any mistakes you notice, and sharing it with others so they can benefit from it.';

  @override
  String get aboutSupportAction => 'Ways to help';

  @override
  String get supportIntro =>
      'Talqin is completely free, and we want to keep it that way. Here are a few ways you can help.';

  @override
  String get supportGiveTitle => 'Donations';

  @override
  String get supportGiveBody =>
      'Donations are not open yet. When they open, you will find the details on our website:';

  @override
  String get supportVoiceTitle => 'Share your recitations';

  @override
  String get supportVoiceBody =>
      'Your recitations help train the AI and improve its accuracy in recognizing recitation and detecting mistakes.';

  @override
  String get supportVoiceOn =>
      'You\'re helping improve Talqin by sharing your recitations. May Allah reward you.';

  @override
  String get supportReportTitle => 'Tell us what it got wrong';

  @override
  String get supportReportBody =>
      'A word the AI misrecognized, an error on a page, or a feature that isn\'t working properly. Your report helps us fix it for everyone.';

  @override
  String get supportCodeTitle => 'Build it with us';

  @override
  String get supportCodeBody =>
      'A developer, designer, Quran teacher, or translator? Tell us how you\'d like to contribute.';

  @override
  String get supportTellTitle => 'Share it with others';

  @override
  String get supportTellBody =>
      'Share Talqin with your friends and help spread the word.';

  @override
  String get aboutSharingTitle => 'Your recitations and open data';

  @override
  String get aboutSharing =>
      'Those who wish to contribute can share their recitations with us. They will be used to train and improve the model. The more diverse the data is, the more accurate the model becomes.';

  @override
  String get aboutDua =>
      'We ask Allah to accept this work, make it sincerely for His sake and of benefit to His servants, and grant us all to recite His Book well and live by it.';

  @override
  String get shareApp => 'Share the app';

  @override
  String shareAppText(String link) {
    return 'Talqin: recite the Quran, and Talqin follows you word by word and finds your mistakes. $link';
  }

  @override
  String get rateApp => 'Rate the app';

  @override
  String get rateAppHelp => 'On Google Play';

  @override
  String joinedOn(String date) {
    return 'Joined $date';
  }

  @override
  String get shareAskTitle => 'Help us improve Talqin';

  @override
  String get shareAskBody =>
      'Talqin learns to follow recitations and catch mistakes from real recitations in many different voices. With your agreement, recordings of your recitations in the app, with the words it followed, are sent to Talqin\'s servers, where our team uses them to train and improve its AI models, so that, God willing, everyone reciting the Quran benefits.';

  @override
  String get shareAskWhat =>
      'Only your recitation audio is sent; no other data from your device is collected. We store the recordings on our servers, along with an anonymized copy in our private Hugging Face space, which is accessible only to our team.';

  @override
  String get shareAskNot =>
      'We never sell your recordings, and they’re only made public if you explicitly allow it in the settings.';

  @override
  String get shareAskStop =>
      'You can stop at any time, and delete what you sent, under Privacy in the settings.';

  @override
  String get shareAskAgainTitle => 'Will you help us improve Talqin?';

  @override
  String get shareAskOk => 'OK, I agree';

  @override
  String get shareAskNo => 'No, thanks';

  @override
  String get shareAskThanks => 'Thank you, may God reward you!';

  @override
  String get shareAskAbout =>
      'If you\'d like, tell us a little about yourself to help train the model (optional):';

  @override
  String get shareIsOn => 'Enabled. May Allah reward you';

  @override
  String get shareIsOff => 'Off';

  @override
  String get shareWhy =>
      'Sharing your recitations helps improve the AI model’s accuracy, so others can benefit too, Insha’Allah.';

  @override
  String get shareOffTitle => 'Stop sharing your recitations?';

  @override
  String get shareOffBody =>
      'Sharing your recitations helps improve the AI model’s accuracy, so others can benefit too, Insha’Allah.';

  @override
  String get shareKeep => 'Keep sharing';

  @override
  String get shareStop => 'Stop';

  @override
  String get shareThanks => 'Thank you! Your recitations help Talqin improve.';

  @override
  String get demoHideTitle => 'Word Hiding Feature';

  @override
  String get demoHideBody =>
      'Hide the text by tapping the “Hide” button, then start reciting. Each word will appear as you recite it.';

  @override
  String get mushafMaarifah => 'Dar Al-Maarifah tajweed Mushaf';

  @override
  String get mushafMaarifahShop => 'Get the printed copy';

  @override
  String get mushafShathili => 'The Shathili Mushaf';

  @override
  String get mushafShathiliHelp =>
      'The Algerian Warsh Mushaf (King Fahd Complex print) as its scanned pages, its ayat numbered the Kufan way. Each page is downloaded as you read it.';

  @override
  String get mushafShathiliSource => 'Where the scanned pages come from';

  @override
  String get mushafShathiliShort => 'Scanned pages';

  @override
  String get countMadani => 'Madani count';

  @override
  String get countKufi => 'Kufan count';

  @override
  String get mushafMaarifahHelp =>
      'Its scanned pages with the tajweed colours, in Warsh. Each page is downloaded when you read it.';

  @override
  String get mushafDownload => 'The Mushaf on your device';

  @override
  String get mushafDownloadAll => 'Download all';

  @override
  String get mushafDownloadStop => 'Stop';

  @override
  String get mushafDownloadHelp =>
      'Download all its pages (about 150 MB) to read it without internet.';

  @override
  String mushafDownloading(int done, int total) {
    return 'Downloading: $done of $total pages';
  }

  @override
  String mushafOnPhone(int done, int total) {
    return '$done of $total pages';
  }

  @override
  String get mushafDownloadFailed =>
      'The download stopped. Check your internet connection, then try again.';

  @override
  String get readingMode => 'Reading mode';

  @override
  String get readingModeHelp => 'Choose how you want to read the Quran';

  @override
  String get readingMushaf => 'The Mushaf';

  @override
  String get readingSideways => 'With the device on its side';

  @override
  String get pagesTurn => 'Turning pages';

  @override
  String get pagesSwipe => 'Swipe';

  @override
  String get pagesSwipeHelp => 'Page by page, like a book';

  @override
  String get pagesScroll => 'Scroll down';

  @override
  String get pagesScrollHelp => 'One page after another';

  @override
  String get sidewaysOne => 'One page, full width';

  @override
  String get sidewaysOneHelp => 'Scroll down the page';

  @override
  String get sidewaysTwo => 'Two pages side by side';

  @override
  String get sidewaysTwoHelp => 'Like an open Mushaf';

  @override
  String get readingWide => 'In a wide window';

  @override
  String get wideOne => 'One page';

  @override
  String get wideOneHelp => 'In the middle of the window';

  @override
  String get leaveFullScreen => 'Leave full screen';

  @override
  String get keyTurn => 'Turn the pages';

  @override
  String get keyRecite =>
      'Start and stop reciting, or pause and resume the reciter';

  @override
  String get keyHide => 'Hide or show the text';

  @override
  String get keyWord => 'Options of an ayah';

  @override
  String get keyBack => 'Back';

  @override
  String get pageBefore => 'Previous page';

  @override
  String get pageAfter => 'Next page';

  @override
  String get turnSideways => 'Turn the screen sideways';

  @override
  String get turnUpright => 'Turn the screen upright';

  @override
  String get readingImages => 'Dar Al-Maarifah Mushaf';

  @override
  String get readingImagesHelp =>
      'The Mushaf\'s pages, with the tajweed colours';

  @override
  String get readingMaghribi => 'Text, Maghribi dabt';

  @override
  String get readingMashriqi => 'Text, Mashriqi dabt';

  @override
  String get readingOriginal => 'The Complex\'s original font, Maghribi dabt';

  @override
  String get readingModified => 'The Complex\'s font, modified, Mashriqi dabt';

  @override
  String get optionAyahBox => 'Ayah box';

  @override
  String get ayahBoxTip => 'A box around the ayah you recite';

  @override
  String get pageLoading => 'Loading the page…';

  @override
  String get pageOffline =>
      'This page could not be loaded. Check your internet connection.';

  @override
  String get pageOfflineHelp =>
      'To read the Mushaf without internet, download all its pages.';

  @override
  String get pageDownloadAll => 'Download all the pages';

  @override
  String get mushafDownloadAskTitle => 'Download the whole Mushaf';

  @override
  String get mushafDownloadAskBody =>
      'About 150 MB. Keep the app open and the screen on until the download finishes; the screen stays on by itself. If you leave the app, the download goes on when you come back.';

  @override
  String get mushafDownloadAskGo => 'Download now';

  @override
  String get pageOrTextA =>
      'Or read the King Fahd Complex text without internet: tap';

  @override
  String get pageOrTextB => 'at the top.';

  @override
  String get browserSignInTitle => 'Continue in your browser';

  @override
  String get browserSignInBody =>
      'We opened Google\'s page in your browser. Choose your account there, then come back to Talqin.';

  @override
  String get signInOtherWay =>
      'An account with this email already exists. Try signing in with Google or your email and password.';

  @override
  String get howPlansTitle => 'How do memorization plans work?';

  @override
  String get howListen =>
      'Listen to the reciter read the lesson\'s ayahs, as many times as you choose.';

  @override
  String get howRepeat =>
      'Repeat the ayahs with the text showing; Talqin follows you word by word and counts your passes.';

  @override
  String get howRecite =>
      'Recite from memory with the text hidden: each word shows as you say it, and you have three peeks if you forget.';

  @override
  String get howReviewTitle => 'Review';

  @override
  String get howReview =>
      'Each lesson is automatically scheduled for review one day after memorization. The intervals then gradually increase: after 3 days, 7 days, 14 days, and 30 days, then every two or three months to help reinforce what you\'ve memorized.';

  @override
  String get howPointsTitle => 'Earn points';

  @override
  String get howPoints =>
      'Every lesson and review earns points and badges, and Talqin can remind you of your lessons.';

  @override
  String get howPlansOk => 'Got it';

  @override
  String get planMushaf => 'Memorize from';

  @override
  String get lessonRemind => 'Remind me of my lessons';

  @override
  String lessonRemindHelp(String time) {
    return 'We remind you of your lessons every day at $time';
  }

  @override
  String get remindByTime => 'At a set time';

  @override
  String get remindBySalah => 'With the prayers';

  @override
  String remindAfterAdhan(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n minutes after the adhan',
      one: '1 minute after the adhan',
    );
    return '$_temp0';
  }

  @override
  String remindBeforeAdhan(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n minutes before the adhan',
      one: '1 minute before the adhan',
    );
    return '$_temp0';
  }

  @override
  String get remindHourAfter => 'an hour after the adhan';

  @override
  String get remindHourBefore => 'an hour before the adhan';

  @override
  String get remindAtAdhan => 'at the adhan';

  @override
  String get salahFajr => 'Fajr';

  @override
  String get salahDhuhr => 'Dhuhr';

  @override
  String get salahAsr => 'Asr';

  @override
  String get salahMaghrib => 'Maghrib';

  @override
  String get salahIsha => 'Isha';

  @override
  String get salahAll => 'every prayer';

  @override
  String wirdRemindSalah(String when, String prayers) {
    return 'You\'ll be reminded of your wird $when: $prayers';
  }

  @override
  String lessonRemindSalah(String when, String prayers) {
    return 'We remind you of your lessons $when: $prayers';
  }

  @override
  String get salahWhich => 'Which prayers?';

  @override
  String get salahNone => 'Choose at least one prayer';

  @override
  String get salahPlace => 'Your town';

  @override
  String get salahPlaceNone => 'Choose your town to work out its prayer times';

  @override
  String get salahPlaceChange => 'Change';

  @override
  String get salahPlaceChoose => 'Choose';

  @override
  String get salahUseGps => 'Use my current location';

  @override
  String get salahGpsHelp =>
      'Used only to work out the times; it never leaves your device, and it updates by itself when you travel.';

  @override
  String salahGpsNear(String city) {
    return 'My location: near $city';
  }

  @override
  String get salahSearch => 'Search for your town';

  @override
  String get salahNoCity =>
      'No town by that name. Try another name, or use your location.';

  @override
  String get salahLocating => 'Finding your location…';

  @override
  String get salahGpsOff =>
      'Location is off on your device. Turn it on and try again.';

  @override
  String get salahGpsDenied =>
      'Location access wasn\'t allowed. Choose your town from the list.';

  @override
  String get salahGpsDeniedForever =>
      'Location access is blocked. Allow it in the app\'s settings, or choose your town from the list.';

  @override
  String get salahGpsFailed =>
      'Your location couldn\'t be found. Try again, or choose your town from the list.';

  @override
  String get openLocationSettings => 'Location settings';

  @override
  String get openAppSettings => 'App settings';

  @override
  String get salahMethod => 'Calculation method';

  @override
  String salahMethodAuto(String name) {
    return 'As in your country: $name';
  }

  @override
  String methodName(String m) {
    String _temp0 = intl.Intl.selectLogic(m, {
      'algerian': 'Algeria\'s Ministry of Religious Affairs',
      'morocco': 'Morocco\'s Ministry of Habous',
      'tunisia': 'Tunisia\'s Ministry of Religious Affairs',
      'egyptian': 'Egyptian General Authority of Survey',
      'ummAlQura': 'Umm al-Qura (Makkah)',
      'gulfRegion': 'Gulf region',
      'kuwait': 'Kuwait',
      'qatar': 'Qatar',
      'dubai': 'Dubai',
      'jordan': 'Jordan',
      'turkiye': 'Turkey\'s Diyanet',
      'karachi': 'University of Islamic Sciences, Karachi',
      'singapore': 'Singapore and Malaysia',
      'indonesian': 'Indonesia\'s Ministry of Religious Affairs',
      'tehran': 'Institute of Geophysics, Tehran',
      'russia': 'Spiritual Administration of Muslims of Russia',
      'france': 'UOIF (France)',
      'portugal': 'Islamic Community of Lisbon',
      'northAmerica': 'ISNA (North America)',
      'other': 'Muslim World League',
    });
    return '$_temp0';
  }

  @override
  String get salahHanafi => 'Asr the Hanafi way';

  @override
  String get salahHanafiHelp =>
      'A later Asr: when a thing\'s shadow is twice its length';

  @override
  String get salahTimesNote =>
      'Today\'s times, worked out on your device without internet; they change every day. They may differ by a few minutes from your mosque.';

  @override
  String get lessonReminderTitle => 'Memorization lessons';

  @override
  String get lessonReminderBody => 'Time for today\'s lesson and reviews.';

  @override
  String get lessonChannel => 'Lesson reminders';

  @override
  String get openNotificationSettings => 'Open notification settings';

  @override
  String get lockScreenTitle => 'On the lock screen';

  @override
  String get lockScreenHelp =>
      'To see reminders on the lock screen, allow it in the device\'s settings';

  @override
  String get openBatterySettings => 'Battery settings';

  @override
  String get settingLessonRemindHelp =>
      'A daily reminder of your memorization lessons';

  @override
  String get planAyahRepeats => 'Each ayah said, while listening';

  @override
  String get wirdPickShort => 'Set up your daily wird';

  @override
  String streakShort(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
      zero: 'Stats',
    );
    return '$_temp0';
  }

  @override
  String get wirdShort => 'Daily wird';

  @override
  String get statsShort => 'Stats';

  @override
  String get tafsirAction => 'Tafsir of the ayah';

  @override
  String get tafsirInApp => 'in the app';

  @override
  String get tafsirOffline => 'Could not load the tafsir from the internet.';

  @override
  String get tafsirUseMuyassar => 'Read al-Muyassar (no internet needed)';

  @override
  String get tafsirNotes => 'Notes';

  @override
  String get tafsirSource =>
      'Source: Tafsir Center for Quranic Studies (tafsir.net)';

  @override
  String get tafsirHafs =>
      'The tafsir was written on the reading of Hafs: some words are different in Warsh.';

  @override
  String get tafsirLoading => 'Loading…';

  @override
  String get signInEmail => 'Continue with email';

  @override
  String get emailSignInTitle => 'Sign in with email';

  @override
  String get emailSignUpTitle => 'Create an account';

  @override
  String get emailForgotTitle => 'Forgot your password?';

  @override
  String get emailSignInHelp => 'Sign in with your email and password.';

  @override
  String get emailSignUpHelp =>
      'We’ll send you a link by email to verify your account.';

  @override
  String get emailResetHelp =>
      'Enter your email address to receive a password reset link.';

  @override
  String get emailName => 'Your name';

  @override
  String get emailNameRequired => 'Write your name.';

  @override
  String get emailAddress => 'Email';

  @override
  String get emailProviders =>
      'Use an email address from a well-known provider such as Gmail, Outlook, Hotmail, Yahoo, iCloud, or others.';

  @override
  String get emailBadFormat => 'This email address is not valid.';

  @override
  String get emailBadProvider =>
      'Email addresses from this provider are not accepted. Please use a well-known provider such as Gmail, Outlook, Hotmail, Yahoo, iCloud, or others.';

  @override
  String get emailPassword => 'Password';

  @override
  String get emailCurrentPassword => 'Current password';

  @override
  String get emailNewPassword => 'New password';

  @override
  String get emailShowPassword => 'Show password';

  @override
  String get emailHidePassword => 'Hide password';

  @override
  String get passwordRequired => 'Write your password.';

  @override
  String passwordHint(int n) {
    return 'At least $n characters, with letters and numbers.';
  }

  @override
  String passwordShort(int n) {
    return 'At least $n characters.';
  }

  @override
  String get passwordSimple => 'Use letters and numbers together.';

  @override
  String get passwordWeak =>
      'This password is too easy to guess: choose a stronger one.';

  @override
  String get emailSignUpAction => 'Create my account';

  @override
  String get emailToSignUp => 'No account yet? Create one';

  @override
  String get emailToSignIn => 'Have an account? Sign in';

  @override
  String get emailInUse =>
      'This email already has an account. Sign in, or choose a new password with “Forgot your password?”.';

  @override
  String get emailWrongPassword =>
      'The email or the password is not right. If you made your account with Google, use its button.';

  @override
  String get emailDisabled => 'This account is stopped. Contact us.';

  @override
  String get emailTooMany =>
      'Too many tries. Wait a few minutes, then try again.';

  @override
  String get emailOffline =>
      'No internet connection. Check it, then try again.';

  @override
  String get emailNotOpen =>
      'Accounts with an email are not open yet. Use Google for now.';

  @override
  String get emailSignInAgain =>
      'For your account\'s safety, sign out and in again, then try again.';

  @override
  String get emailResetSend => 'Send me the link';

  @override
  String emailResetSent(String email) {
    return 'If $email is the email of a Talqin account, a link to choose a new password is on its way. Look in spam too.';
  }

  @override
  String get emailBackToSignIn => 'Back to sign in';

  @override
  String get emailConfirmTitle => 'Confirm your email';

  @override
  String emailConfirmBody(String email) {
    return 'We sent a verification link to $email. Open it to activate your account.';
  }

  @override
  String get emailConfirmSpam => 'Not there? Look in spam or promotions.';

  @override
  String get emailConfirmed => 'I\'ve confirmed it';

  @override
  String get emailNotYet =>
      'Not confirmed yet. Open the link in the email, then try again.';

  @override
  String get emailSendAgain => 'Send the link again';

  @override
  String emailSendAgainIn(int seconds) {
    return 'Send again in $seconds s';
  }

  @override
  String get emailSentAgain => 'Sent. Look in your inbox.';

  @override
  String get emailOtherAccount => 'Use another account';

  @override
  String get emailConfirmAction => 'Confirm';

  @override
  String get changePassword => 'Change password';

  @override
  String get changePasswordDone => 'Your password is changed.';

  @override
  String get changePasswordForgot => 'Forgot it? Send me a link';

  @override
  String get deletePasswordTitle => 'Your password';

  @override
  String get deletePasswordBody =>
      'Write your password to confirm deleting your account.';

  @override
  String get emailTaken =>
      'This email is already used by another Talqin account (perhaps made with Google): sign in that way.';

  @override
  String reciterSurahsOnPhone(int count) {
    return '$count of 114 surahs';
  }

  @override
  String get reciterNotDownloaded => 'Not downloaded';

  @override
  String reciterDownloadingNow(String surah, int done, int total) {
    return 'Downloading: $surah · $done of $total';
  }

  @override
  String reciterDownloadTitle(String name) {
    return 'Download $name';
  }

  @override
  String get reciterDownloadHelp =>
      'Choose the surahs to hear without internet. They stay on your device until you delete them.';

  @override
  String get reciterSelectAll => 'Select all';

  @override
  String get reciterDownloaded => 'Downloaded';

  @override
  String reciterDownloadSelected(String size) {
    return 'Download selected · $size';
  }

  @override
  String get reciterDownloadAskTitle => 'Download the selected surahs?';

  @override
  String reciterDownloadAskBody(String size) {
    return 'About $size. Keep the app open until the download finishes; the screen stays on by itself meanwhile. If you leave the app, it goes on when you come back; you can stop it any time, and what is downloaded stays.';
  }

  @override
  String get reciterDownloadGo => 'Download';

  @override
  String get reciterDownloadDone => 'Downloaded.';

  @override
  String get reciterDownloadFailed =>
      'The download stopped: check the internet, then try again. What was downloaded stays on your device.';

  @override
  String get reciterDownloadBusy =>
      'Another reciter is downloading now: wait for it to finish.';

  @override
  String get reciterNotForDownload =>
      'Couldn\'t reach this reciter\'s recitations. Check your internet connection.';

  @override
  String get reciterDelete => 'Delete this reciter\'s audio from your device';

  @override
  String get reciterDeleteBody =>
      'All of this reciter\'s ayahs on your device are deleted, downloaded or heard; they download again when you listen.';

  @override
  String get planScopePages => 'Pages';

  @override
  String get planFromPage => 'From page';

  @override
  String get planToPage => 'To page';

  @override
  String planPageRange(int from, int to) {
    return 'From page $from to page $to';
  }

  @override
  String get planByPages => 'Pages a day';

  @override
  String get planPagesLabel => 'Pages a day';

  @override
  String get planPagesHelp =>
      'A lesson stays within its surah: when a surah ends mid-page, the next surah starts a new lesson.';

  @override
  String reviewNext(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Back for review in $days days',
      one: 'Back for review tomorrow',
    );
    return '$_temp0';
  }

  @override
  String get chTitle => 'Memorization challenges';

  @override
  String get chCardHelp =>
      'Strengthen your memorization with teacher-style challenges';

  @override
  String get howChTitle => 'How do the challenges work?';

  @override
  String get howChRange =>
      'Tick the surahs, juz or hizb you memorize, or type pages or ayahs. The questions come from them, and you can change them any time.';

  @override
  String get howChPick =>
      'Tap the challenge you want, set the passage, and the level or number of questions if it has them, then tap “Start”.';

  @override
  String get howChAnswerTitle => 'Answer';

  @override
  String get howChAnswer =>
      'Recite the answer from memory while Talqin listens. “Finish the ayah” and “Where is this ayah?” are answered with a tap, no voice needed.';

  @override
  String get howChHelpTitle => 'If you forget';

  @override
  String get howChHelp =>
      'Press and hold a hidden word to see it, or tap “Hint” or “Show me” in the questions you answer by reciting.';

  @override
  String get howChWeak =>
      'Ayahs you got wrong or needed help with are at the top of the challenges page. Practise them; they leave once you recite them unaided.';

  @override
  String get howChPoints =>
      'Each challenge you finish gives you points, and you earn badges as you go on.';

  @override
  String get chHidden => 'Test your memory';

  @override
  String get chHiddenHelp => 'Recite a passage you pick, its words hidden';

  @override
  String get chFlash => 'Show, then hide';

  @override
  String get chFlashHelp =>
      'Ayahs show for a few seconds, then hide: recite them';

  @override
  String get chPageStarts => 'Page starts';

  @override
  String get chPageStartsHelp => 'We name a page: recite how it starts';

  @override
  String get chNextAyah => 'Recite the next ayah';

  @override
  String get chNextAyahHelp => 'We show an ayah: recite the next one';

  @override
  String get chFinishAyah => 'Finish the ayah';

  @override
  String get chFinishAyahHelp =>
      'We show an ayah without its end: pick how it ends';

  @override
  String get chSimilar => 'Look-alikes';

  @override
  String get chSimilarHelp =>
      'Recite the right ayah without mixing it with its look-alikes';

  @override
  String get chWhereIs => 'Where is this ayah?';

  @override
  String get chWhereIsHelp =>
      'Pick its surah, juz, hizb or page, no voice needed';

  @override
  String get chRangeTitle => 'What I memorize';

  @override
  String get chStepRange => 'Set what you memorize';

  @override
  String get chStepGames => 'Pick a challenge';

  @override
  String get chRangeHelp =>
      'Tick the surahs, juz or hizb you memorize (as many as you like), or type pages or ayahs, then save.';

  @override
  String chSurahCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count surahs',
      one: '1 surah',
    );
    return '$_temp0';
  }

  @override
  String chAyahStretches(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count stretches of ayahs',
      one: '1 stretch of ayahs',
    );
    return '$_temp0';
  }

  @override
  String get chInsideChosen => 'The faded ones are already in what you chose';

  @override
  String get chRangeNone => 'Not set yet';

  @override
  String get chSearchSurah => 'Search a surah by name or number';

  @override
  String get chNoSurahFound => 'No surah by that name';

  @override
  String get chClearAll => 'Clear all';

  @override
  String get chNotHere => 'Not a stretch of this Mushaf: check the numbers';

  @override
  String chWillAdd(String what) {
    return 'Added when you save: $what';
  }

  @override
  String get chRangeFirst =>
      'Start by setting what you memorize, so the questions come from it.';

  @override
  String get chFromPlans => 'Add what I learned in my memorization plans';

  @override
  String get chRemove => 'Remove';

  @override
  String get chSurah => 'Surah';

  @override
  String get chJuz => 'Juz';

  @override
  String get chHizb => 'Hizb';

  @override
  String get chPagesKind => 'Pages';

  @override
  String get chAyahsKind => 'Ayahs';

  @override
  String get chFromPage => 'From page';

  @override
  String get chToPage => 'To page';

  @override
  String get chFrom => 'From surah';

  @override
  String get chTo => 'To surah';

  @override
  String get chAyah => 'Ayah';

  @override
  String chPages(int from, int to) {
    return 'Pages $from–$to';
  }

  @override
  String chAyahsIn(String name, int from, int to) {
    return '$name $from–$to';
  }

  @override
  String chAyahsSpan(String name1, int from, String name2, int to) {
    return '$name1 $from – $name2 $to';
  }

  @override
  String get chWhichPassage => 'Which passage do you want to test?';

  @override
  String get chPlayIn => 'Questions from';

  @override
  String get chAllMemorized => 'Everything I memorize';

  @override
  String get chOneStretch => 'A stretch I pick';

  @override
  String get chLevel => 'Level';

  @override
  String get chEasy => 'Easy';

  @override
  String get chMedium => 'Medium';

  @override
  String get chHard => 'Hard';

  @override
  String get chEasyHelp => 'Each ayah\'s first and last words show';

  @override
  String get chMediumHelp => 'Only each ayah\'s first word shows';

  @override
  String get chHardHelp => 'Every word is hidden';

  @override
  String get chFlashLong => 'Long look';

  @override
  String get chFlashMid => 'Medium';

  @override
  String get chFlashShort => 'A glance';

  @override
  String get chLevelSurah => 'Surah';

  @override
  String get chLevelJuz => 'Juz';

  @override
  String get chLevelHizb => 'Hizb';

  @override
  String get chLevelPage => 'Page';

  @override
  String get chQuestions => 'Questions';

  @override
  String get chStart => 'Start';

  @override
  String get chChooseOne => 'Choose one';

  @override
  String get chSuggested => 'Suggested challenge';

  @override
  String chSuggestWeak(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count places you stumbled on',
      one: 'One place you stumbled on',
    );
    return '$_temp0';
  }

  @override
  String get chWeakTitle => 'Needs review';

  @override
  String get chWeakHelp =>
      'Ayahs where you needed help. Practise them; they leave this list once you recite them unaided.';

  @override
  String chWeakTimes(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Needed help $n times',
      one: 'Needed help once',
    );
    return '$_temp0';
  }

  @override
  String get chWeakAside => 'Mark as fixed';

  @override
  String get chPractise => 'Recite';

  @override
  String chShowAll(int n) {
    return 'Show all ($n)';
  }

  @override
  String get chShowLess => 'Show less';

  @override
  String get chRecords => 'Your numbers';

  @override
  String get chRightAnswers => 'Right answers';

  @override
  String get chPlayed => 'Challenges completed';

  @override
  String get chBadgeFirst => 'First step';

  @override
  String get chBadgeFirstHelp => 'Finished your first challenge';

  @override
  String get chBadgeAll => 'Explorer';

  @override
  String get chBadgeAllHelp => 'Tried every challenge';

  @override
  String get chBadgeDaily7 => 'Steady week';

  @override
  String get chBadgeDaily7Help => 'Today\'s challenge seven days in a row';

  @override
  String get chBadgeDaily30 => 'Steady month';

  @override
  String get chBadgeDaily30Help => 'Today\'s challenge thirty days in a row';

  @override
  String get chBadgeRight100 => 'A hundred answers';

  @override
  String get chBadgeRight100Help => 'A hundred right answers';

  @override
  String get chBadgeSimilar => 'Look-alike master';

  @override
  String get chBadgeSimilarHelp => 'Twenty-five look-alike ayahs recited right';

  @override
  String get chBadgeHardPage => 'A page unseen';

  @override
  String get chBadgeHardPageHelp => 'A whole page on Hard with no help at all';

  @override
  String get chBadgeHardHizb => 'Hizb keeper';

  @override
  String get chBadgeHardHizbHelp => 'A whole hizb on Hard, scoring 90 or more';

  @override
  String get chBadgeHardJuz => 'Juz keeper';

  @override
  String get chBadgeHardJuzHelp => 'A whole juz on Hard, scoring 90 or more';

  @override
  String chBadgeEarned(String name) {
    return 'New badge: $name';
  }

  @override
  String chPeeks(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n words peeked',
      one: '1 word peeked',
    );
    return '$_temp0';
  }

  @override
  String get chCompare => 'Compare them';

  @override
  String get chResult3 => 'Excellent, may Allah bless you!';

  @override
  String get chResult2 => 'Well done!';

  @override
  String get chResult1 => 'Good, keep reviewing';

  @override
  String get chResult0 => 'This needs more review';

  @override
  String chScore(int score) {
    return '$score out of 100';
  }

  @override
  String chPassageDetails(int done, int total) {
    return '$done of $total words recited unaided';
  }

  @override
  String chRoundDetails(int right, int total) {
    return '$right right of $total';
  }

  @override
  String get chResultWeak => 'Ayahs to review';

  @override
  String get chResultWeakHelp =>
      'Added to “Needs review” on the challenges page.';

  @override
  String get chAgain => 'Try again';

  @override
  String get chBackToChallenges => 'Back to the challenges';

  @override
  String get chNoPassage => 'This passage can\'t be shown. Pick another one.';

  @override
  String get chNoQuestions =>
      'Not enough questions in what you memorize. Add more to “What I memorize”.';

  @override
  String get chNoSimilar =>
      'None of what you memorize has look-alike ayahs. Add more surahs to “What I memorize”.';

  @override
  String chMemorizeNow(int seconds) {
    return 'Memorize them: they hide in ${seconds}s';
  }

  @override
  String chWordsDone(int done, int total) {
    return '$done of $total words';
  }

  @override
  String chSheetOf(int n, int total) {
    return '$n / $total';
  }

  @override
  String get chPreviewHint =>
      'The words will hide and listening starts by itself';

  @override
  String get chReady => 'I\'m ready';

  @override
  String get chQuietPaused =>
      'Listening paused after a long silence; nothing is lost. Tap the microphone to go on from where you stopped.';

  @override
  String get chQuietPausedRound =>
      'Listening paused after a long silence. Tap the microphone to answer, or use a hint.';

  @override
  String get chSkippedHint =>
      'You left out some words (in red). Recite them to finish.';

  @override
  String get chGapHint => 'You left out an ayah or more. Recite it to finish.';

  @override
  String get chReciteHint =>
      'Recite from memory; the words show as you go. Hold a word to see it.';

  @override
  String get chPausedHint => 'Paused. Tap the microphone to go on.';

  @override
  String get chStartHint => 'Tap the microphone and recite from memory';

  @override
  String get chFinish => 'Finish';

  @override
  String get chPause => 'Pause';

  @override
  String chAskPage(int page) {
    return 'Recite the start of page $page';
  }

  @override
  String get chAskNext => 'Recite the ayah after this one';

  @override
  String get chAskSimilar => 'Recite the next ayah, careful of its look-alikes';

  @override
  String get chRight => 'Right, well done!';

  @override
  String get chWrong => 'That\'s not the ayah asked for';

  @override
  String chWrongAt(String where) {
    return 'You recited from elsewhere: $where';
  }

  @override
  String chWrongAlike(String where) {
    return 'You mixed it with a look-alike: $where';
  }

  @override
  String chWentPast(String where) {
    return 'You went past the ayah asked without us hearing it clearly (we heard you at $where). Tap the microphone and recite it.';
  }

  @override
  String get chHint => 'Hint';

  @override
  String get chShowMe => 'Show me';

  @override
  String get chSeeResult => 'See the result';

  @override
  String get chListeningRound => 'Listening… recite the answer';

  @override
  String get chTapToAnswer => 'Tap the microphone and answer by reciting';

  @override
  String get chWhichSurah => 'Which surah is this ayah in?';

  @override
  String get chWhichHizb => 'Which hizb is this ayah in?';

  @override
  String get chWhichJuz => 'Which juz is this ayah in?';

  @override
  String get chWhichPage => 'Which page is this ayah on?';

  @override
  String get chHowItEnds => 'How does this ayah end?';

  @override
  String get chFinishEasyHelp =>
      'The last word is hidden; the choices are unlike it';

  @override
  String get chFinishMediumHelp =>
      'The last word is hidden; the choices rhyme with it';

  @override
  String get chFinishHardHelp =>
      'The last two words are hidden; the choices are as close to them as can be';

  @override
  String get badgesLessons => 'Lessons and reciting';

  @override
  String get chBadgesThere => 'Your badges and level';

  @override
  String get notificationsTitle => 'Notifications';

  @override
  String notificationsNew(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count new notifications',
      one: '1 new notification',
    );
    return '$_temp0';
  }

  @override
  String get noticesHideAll => 'Hide all';

  @override
  String get noticeHide => 'Hide';

  @override
  String get noticeHidden => 'Notification hidden';

  @override
  String get noticesHidden => 'Notifications hidden';

  @override
  String get noticesEmpty => 'No notifications';

  @override
  String get noticesEmptyHelp =>
      'Your new badges, the levels you reach, and what\'s new in Talqin show here.';

  @override
  String noticeLevel(int n) {
    return 'You reached level $n';
  }

  @override
  String get noticeLevelHelp => 'Well done! Tap to see your points and badges.';

  @override
  String noticeUpdate(String version) {
    return 'A new version of Talqin: $version';
  }

  @override
  String get noticeUpdateHelp => 'Update the app to get what\'s new.';

  @override
  String get noticeNow => 'Just now';

  @override
  String noticeMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minutes ago',
      one: '1 minute ago',
    );
    return '$_temp0';
  }

  @override
  String noticeHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hours ago',
      one: '1 hour ago',
    );
    return '$_temp0';
  }

  @override
  String get noticeYesterday => 'Yesterday';

  @override
  String get chCountOther => 'Other';

  @override
  String chCountUpTo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Up to $count questions in what you chose',
      one: 'Only 1 question in what you chose',
      zero: 'No questions in what you chose',
    );
    return '$_temp0';
  }

  @override
  String chCountRange(int most) {
    return 'From 1 to $most';
  }

  @override
  String get stepListenWhole => 'Listen to the whole lesson';

  @override
  String stepListenPart(int n) {
    return 'Listen to part $n';
  }

  @override
  String get stepRepeatWhole => 'Repeat the whole lesson';

  @override
  String stepRepeatPart(int n) {
    return 'Repeat part $n';
  }

  @override
  String stepRepeatParts(int a, int b) {
    return 'Repeat parts $a–$b together';
  }

  @override
  String stepTestPart(int n) {
    return 'Recite part $n from memory';
  }

  @override
  String get stepTestWhole => 'Recite the lesson from memory, as practice';

  @override
  String get stepReciteAll => 'Recite the whole lesson from memory';

  @override
  String stepAyahs(int a, int b) {
    return 'Ayahs $a–$b';
  }

  @override
  String stepAyah(int a) {
    return 'Ayah $a';
  }

  @override
  String stepAyahPart(int a) {
    return 'Part of ayah $a';
  }

  @override
  String stepAyahsFromTo(int a, int b) {
    return 'From ayah $a to ayah $b';
  }

  @override
  String stepOf(int n, int total) {
    return 'Step $n of $total';
  }

  @override
  String get stepsAll => 'All the steps';

  @override
  String get stepsAllHelp => 'Tap a step to go to it.';

  @override
  String get testHint =>
      'The text is hidden: recite the part from memory, and what you say shows. Hold a word to see it.';

  @override
  String get holdAyahTip => 'Hold an ayah to hear it alone or read its tafsir.';

  @override
  String get planWay => 'Way of memorizing';

  @override
  String get wayWhole => 'The whole lesson';

  @override
  String get wayParts => 'Parts, then the whole';

  @override
  String get wayLinked => 'Linked parts';

  @override
  String get wayAyahs => 'Ayah by ayah, linked';

  @override
  String get wayWholeHelp =>
      'Listen to the whole lesson and repeat it, then recite it from memory.';

  @override
  String get wayPartsHelp =>
      'Three parts: listen to each and repeat it, then repeat the whole lesson.';

  @override
  String get wayLinkedHelp =>
      'Three parts: listen to each, repeat it and link it to those before, then repeat the whole lesson.';

  @override
  String get wayAyahsHelp =>
      'Listen to each ayah and repeat it, then link it to the ayahs before.';

  @override
  String get wayMine => 'My ways';

  @override
  String get wayNew => 'Make your own way';

  @override
  String get wayEditOwn => 'Edit';

  @override
  String wayDeleteAsk(String name) {
    return 'Delete “$name”? Plans made with it stay as they are.';
  }

  @override
  String get wayThisPlan => 'This plan\'s way';

  @override
  String get wayTitleNew => 'New way';

  @override
  String get wayTitleEdit => 'Edit the way';

  @override
  String get wayName => 'Its name';

  @override
  String wayNameDefault(int n) {
    return 'My way $n';
  }

  @override
  String get wayCut => 'Cut the lesson';

  @override
  String get wayCutWhole => 'Whole';

  @override
  String get wayCutParts => 'Parts';

  @override
  String get wayCutAyahs => 'Ayahs';

  @override
  String get wayPartsCount => 'Parts';

  @override
  String get wayAyahsAPart => 'Ayahs a part';

  @override
  String get wayCutHelpWhole => 'The whole lesson at once, as usual.';

  @override
  String get wayCutHelpParts =>
      'Parts of about the same length, ending where ayahs end, or at a pause inside a long ayah.';

  @override
  String get wayCutHelpAyahs =>
      'Each part an ayah or a few; a very short last part joins the one before.';

  @override
  String get wayFirst => 'First: listen to the whole lesson';

  @override
  String get wayEachPart => 'Each part';

  @override
  String get wayTheLesson => 'The lesson';

  @override
  String get wayListen => 'Listen to the reciter';

  @override
  String get wayRepeat => 'Repeat with the text';

  @override
  String get wayTest => 'Recite from memory, as practice';

  @override
  String get wayLink => 'Link each new part';

  @override
  String get wayLinkNone => 'No';

  @override
  String get wayLinkAll => 'With all before';

  @override
  String get wayLinkPrevious => 'With the one before';

  @override
  String get wayLinkRepeat => 'Repeat them together';

  @override
  String get wayEnd => 'At the end: repeat the whole lesson';

  @override
  String get wayLast =>
      'Then you recite the whole lesson from memory: always the last step, and it gives the stars.';

  @override
  String get waySteps => 'The lesson\'s steps';

  @override
  String wayExample(String lesson) {
    return 'For example: $lesson';
  }

  @override
  String wayStepsCount(int n) {
    return 'Steps: $n';
  }

  @override
  String wayMore(int n) {
    return 'and $n more steps';
  }

  @override
  String get waySave => 'Save and use it';

  @override
  String get wayGuideTitle => 'How to make your way';

  @override
  String get wayGuide =>
      'Cut your lesson the way you memorize: whole, in parts of about the same length, or ayah by ayah. Then choose for each part how many times to listen to the reciter, how many times to repeat it with the text, and, if you like, to recite it from memory. Link each new part to those before so it holds together, then repeat the whole lesson at the end.\n\nFor example: a page a day in three parts. Listen to each part 3 times and repeat it 10, after each new part repeat it with those before 5 times, and at the end repeat the whole page 10 times, then recite it from memory.\n\nThe lesson\'s steps show numbered as they will be in your lessons, and your way is kept for your next plans.';

  @override
  String waySumParts(int n) {
    return '$n parts';
  }

  @override
  String waySumAyahs(int n) {
    return '$n ayahs a part';
  }

  @override
  String get waySumAyah => 'Ayah by ayah';

  @override
  String waySumListen(int n) {
    return 'Listen $n';
  }

  @override
  String waySumRepeat(int n) {
    return 'Repeat $n';
  }

  @override
  String waySumTest(int n) {
    return 'Recite $n';
  }

  @override
  String waySumLink(int n) {
    return 'Link ×$n';
  }

  @override
  String waySumEnd(int n) {
    return 'Whole ×$n';
  }

  @override
  String waySumFirst(int n) {
    return 'Whole first ×$n';
  }

  @override
  String get howWay =>
      'The whole lesson at once, or cut in parts memorized one by one and linked: choose a ready way or make your own in “Way of memorizing”.';

  @override
  String get wayRestore => 'Back to the original';

  @override
  String wayEditReady(String name) {
    return 'Edit “$name”';
  }

  @override
  String get planOrReady => 'Or start a ready plan';

  @override
  String planPageDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'A page a day · $count days',
      one: 'A page a day · 1 day',
    );
    return '$_temp0';
  }

  @override
  String get planReviewDays => 'Review days';

  @override
  String get planReviewDaysHelp =>
      'On these days you memorize nothing new: you review what you memorized in turn, no more than you set for the day.';

  @override
  String get planReviewNone => 'No review-only days';

  @override
  String get planReviewMost => 'The most to review in a day';

  @override
  String get reviewUnitPage => 'Pages';

  @override
  String get reviewUnitHizb => 'Hizbs';

  @override
  String get reviewUnitJuz => 'Juzs';

  @override
  String reviewPages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pages',
      one: '1 page',
    );
    return '$_temp0';
  }

  @override
  String reviewHizbs(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hizbs',
      one: '1 hizb',
    );
    return '$_temp0';
  }

  @override
  String reviewJuzs(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count juzs',
      one: '1 juz',
    );
    return '$_temp0';
  }

  @override
  String planReviewSummary(String days, String most) {
    return '$days · up to $most';
  }

  @override
  String get reviewDayTitle => 'Review day';

  @override
  String reviewDayAll(String what) {
    return 'Today is a review day: nothing new, review all you memorized ($what).';
  }

  @override
  String reviewDayShare(String what) {
    return 'Today is a review day: nothing new. Review $what of what you memorized; the rest on the next review days.';
  }

  @override
  String get reviewDayDone => 'Today\'s review is done.';

  @override
  String get reviewedToday => 'Reviewed today';

  @override
  String adhkarCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count adhkar',
      one: '1 dhikr',
    );
    return '$_temp0';
  }

  @override
  String adhkarSaid(int done, int all) {
    return '$done of $all said';
  }

  @override
  String get adhkarAllSaid => 'All said. May Allah accept it from you';

  @override
  String get adhkarAgain => 'Start again';

  @override
  String get adhkarTap => 'Tap a dhikr each time you say it.';

  @override
  String adhkarTimes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count times',
      two: 'Twice',
      one: 'Once',
    );
    return '$_temp0';
  }

  @override
  String get adhkarCredit =>
      'The words of the adhkar are copied as they are from the hadith books named with them; the ayahs are in Warsh. What is not in al-Bukhari or Muslim was graded sahih or hasan by al-Albani, or is graded in the Encyclopedia of Prophetic Hadiths.';

  @override
  String get adhkarHadith => 'The hadith';

  @override
  String get learnArabic => 'The texts here are in Arabic.';

  @override
  String get learnAyah => 'From ayah';

  @override
  String get learnOpenAyah => 'Open in the Mushaf';

  @override
  String get learnMore => 'Read more';

  @override
  String get learnLess => 'Show less';

  @override
  String get wordsNote =>
      'This page shows the ayahs, their count, and word meanings according to the Hafs ‘an ‘Asim narration. Some words and their meanings may differ in the Warsh narration.';

  @override
  String get wordsCredit =>
      'The meanings: Tafsir Center for Quranic Studies (tafsir.net). The ayahs\' text: tanzil.net.';

  @override
  String wordsAyah(int n) {
    return 'Ayah $n (Hafs count)';
  }

  @override
  String get wordsAll => 'All the words of the ayah';

  @override
  String get wordsFewer => 'Hide the known words';

  @override
  String get asbabNote =>
      'What was narrated about why ayahs were revealed, with its sources. By the Tafsir Center for Quranic Studies. Ayahs quoted inside the texts are as in the book, in Hafs.';

  @override
  String asbabCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count places',
      one: '1 place',
    );
    return '$_temp0';
  }

  @override
  String get tajweedNote =>
      'Published books on the rules of Warsh; they do not replace a skilled teacher.';

  @override
  String bookDownload(String mb) {
    return 'Download the book ($mb MB)';
  }

  @override
  String get bookOnce => 'Downloaded once, then read without internet.';

  @override
  String get bookFailed =>
      'The book could not be downloaded. Check your internet and try again.';

  @override
  String bookPages(int n) {
    return '$n pages';
  }

  @override
  String get bookGoTo => 'Go to a page';

  @override
  String get bookPageNumber => 'Type the page number';

  @override
  String bookPage(int n, int all) {
    return 'Page $n of $all';
  }

  @override
  String get bookNext => 'Next page';

  @override
  String get bookBefore => 'Previous page';

  @override
  String get bookUnreadable => 'The book could not be opened.';

  @override
  String get learnAzraq => 'Al-Azraq\'s way';

  @override
  String get mutunAll => 'On tajweed, not for Warsh in particular';

  @override
  String mutunVerses(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count verses',
      one: '1 verse',
    );
    return '$_temp0';
  }

  @override
  String get mutunChapter => 'Chapter';

  @override
  String get mutunHide => 'Hide the second half';

  @override
  String get mutunHideHelp => 'To memorize: tap a verse to see it';

  @override
  String mutunNext(String title) {
    return 'Next chapter: $title';
  }

  @override
  String get mutunCredit =>
      'The texts of al-Jazariyyah and the Tuhfah are copied as they are from two edited copies on ketabonline.com. If you find a mistake, please tell us.';

  @override
  String get hadithExplain => 'Explanation';

  @override
  String get hadithLessons => 'What it teaches';

  @override
  String get hadithNext => 'Next hadith';

  @override
  String get hadithChoose => 'Choose a chapter';

  @override
  String hadithCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hadiths',
      one: '1 hadith',
    );
    return '$_temp0';
  }

  @override
  String get hadithCredit =>
      'Source: the Encyclopedia of Prophetic Hadiths (HadeethEnc.com), word for word.';

  @override
  String get homeMemorizeTile => 'Memorizing';

  @override
  String get homeReviewTile => 'Review';

  @override
  String get revTitle => 'Review';

  @override
  String revLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count parts to review today',
      one: '1 part to review today',
    );
    return '$_temp0';
  }

  @override
  String get revAllDone => 'Today\'s review is done';

  @override
  String get todayStartReview => 'Start the review';

  @override
  String get todayGoOnReview => 'Continue the review';

  @override
  String get todayReviewDone => 'Well done: today\'s review is finished';

  @override
  String todayNextThing(String what) {
    return 'Next: $what';
  }

  @override
  String todayNextReview(String day) {
    return 'Next review: $day';
  }

  @override
  String get todayTomorrow => 'tomorrow';

  @override
  String get revNotYet => 'Not reviewed yet';

  @override
  String get revStartHelp =>
      'Add what you know by heart, and review it as the huffaz do';

  @override
  String get revToday => 'Today\'s review';

  @override
  String get revNear => 'The recent past';

  @override
  String get revNearNone => 'Nothing from it today';

  @override
  String get revFar => 'The distant past';

  @override
  String revFarHelp(String what, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days',
      one: '1 day',
    );
    return '$what a day · all you know reviewed in about $_temp0';
  }

  @override
  String get revFarDone => 'Today\'s share of the distant past is done';

  @override
  String get revFarMore => 'More if you like: the next share';

  @override
  String get revFarNone =>
      'The distant past begins once what you memorized is 30 days old';

  @override
  String get revWeak =>
      'To make firm: back every day until recited with no peek';

  @override
  String get revRecite => 'Recite';

  @override
  String get revSelf => 'I reviewed it myself';

  @override
  String get revSelfDone => 'Marked as reviewed';

  @override
  String get revMine => 'What you know by heart';

  @override
  String get revMineHelp =>
      'What you memorized in your plans, and what you add here from before';

  @override
  String revMineAmount(String juz) {
    return 'About $juz of 30 juz';
  }

  @override
  String get revMineEmpty => 'Nothing added yet';

  @override
  String get revMineAdd => 'Add what you know';

  @override
  String revMineFromPlans(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ayahs',
      one: '1 ayah',
    );
    return 'From your plans: $_temp0';
  }

  @override
  String get revMineRecent => 'Memorized lately';

  @override
  String get revMineLong => 'Memorized long ago';

  @override
  String get revRemove => 'Remove';

  @override
  String get revAddTitle => 'What do you know by heart?';

  @override
  String get revAddWhole => 'The whole Quran';

  @override
  String get revAddJuzs => 'Juzs';

  @override
  String get revAddHizbs => 'Hizbs';

  @override
  String get revAddSurahs => 'Surahs';

  @override
  String get revAddWhen => 'When did you memorize it?';

  @override
  String get revAddLongHelp => 'Goes straight into the distant past';

  @override
  String get revAddRecentHelp =>
      'In the last 30 days: reviewed in the recent past first';

  @override
  String get revAddButton => 'Add';

  @override
  String get revAmount => 'How much a day?';

  @override
  String get revAmountHelp =>
      'Of the distant past; each share starts where the last one ended';

  @override
  String get revQuarter => 'A quarter hizb';

  @override
  String get revHalf => 'Half a hizb';

  @override
  String get revCustom => 'Custom';

  @override
  String get revCustomTitle => 'Your own amount';

  @override
  String get revCustomCount => 'How many';

  @override
  String get revDays => 'Review days';

  @override
  String get revDaysHelp =>
      'The days you review. On the others nothing is asked of you, and what comes due waits for your next review day';

  @override
  String get revHowTitle => 'How the review works';

  @override
  String get revHowMine =>
      'Add what you know by heart: the whole Quran, juzs, hizbs or surahs. What you memorize in your plans is added by itself.';

  @override
  String get revHowNear =>
      'What you memorized in the last 30 days comes back after 1 day, then 3, 7, 14 and 30 days. Words peeked at bring it back sooner.';

  @override
  String get revHowFar =>
      'All the rest is reviewed in turn: a share on each of your review days, as much as you choose, each from where the last ended, until all you know is reviewed; then from the start again.';

  @override
  String get revHowRecite =>
      'Tap “Recite” and recite from memory with the words hidden: Talqin follows you, and each word you peek at costs a star.';

  @override
  String get revHowSelf =>
      'If you reviewed with your teacher or in your prayer, choose “I reviewed it myself”.';

  @override
  String get revHowWeak =>
      'What you peeked at in the distant past comes back the next day to be made firm, until you recite it with no peek.';

  @override
  String get revDayNote => 'Today is not a memorizing day: no new lesson';

  @override
  String get revFrom => 'From';

  @override
  String get revTo => 'To';

  @override
  String get revWeakTitle => 'To make firm';

  @override
  String revJuzs(int a, int b) {
    return 'Juz $a–$b';
  }

  @override
  String revHizbs(int a, int b) {
    return 'Hizbs $a–$b';
  }

  @override
  String get revAddPages => 'Pages';

  @override
  String revPerDay(String what) {
    return '$what a day';
  }

  @override
  String get revSetup => 'What you know and your review';

  @override
  String get revSetupSave => 'Save';

  @override
  String get revNothingToday => 'Nothing to review today';

  @override
  String get revDaysNone => 'No review days';

  @override
  String get revDaysNoneHelp =>
      'No day chosen: nothing you memorized will come back to review';

  @override
  String get revRestToday => 'Today is not one of your review days';

  @override
  String get memDays => 'Memorizing days';

  @override
  String get memDaysAll => 'Every day';

  @override
  String get memDaysNone => 'No memorizing day: no new lesson';

  @override
  String get memDaysHelp =>
      'For all your plans: the days a new lesson comes, and none on the others. Review has its own days on the review page';

  @override
  String get navContact => 'Contact';

  @override
  String get tourNext => 'Next';

  @override
  String get tourBack => 'Back';

  @override
  String get tourSkip => 'Skip';

  @override
  String get tourDone => 'Done';

  @override
  String tourCount(int n, int all) {
    return '$n of $all';
  }

  @override
  String get tourShow => 'Show the page\'s tour';

  @override
  String get tourSection => 'Getting to know the app';

  @override
  String get tourAgain => 'Tour the app';

  @override
  String get tourAgainHelp => 'Show each page\'s tour again when you open it';

  @override
  String get tourHomeQuran => 'Recite with the Mushaf';

  @override
  String get tourHomeQuranText =>
      'Tap Continue, then the microphone, and recite: Talqin follows you word by word.';

  @override
  String get tourHomeQuick => 'Index and search';

  @override
  String get tourHomeQuickText =>
      'Open a surah or a page, or find an ayah. Swipe for more.';

  @override
  String get tourHomeWird => 'Your daily wird';

  @override
  String get tourHomeWirdText =>
      'Choose how much; it counts by itself as you recite.';

  @override
  String get tourHomeMemorize => 'Memorizing and review';

  @override
  String get tourHomeMemorizeText =>
      'Memorizing: daily lessons. Review: what you memorized comes back until it stays.';

  @override
  String get tourHomeChallenges => 'Memorization challenges';

  @override
  String get tourHomeChallengesText =>
      'Test your memorization with different kinds of questions.';

  @override
  String get tourHomeLearn => 'Learn and understand';

  @override
  String get tourHomeLearnText =>
      'What helps you understand what you recite and memorize.';

  @override
  String get tourHomeBell => 'Notifications';

  @override
  String get tourHomeBellText => 'News from Talqin.';

  @override
  String get tourQuranMic => 'Tap and recite';

  @override
  String get tourQuranMicText =>
      'Tap and recite from anywhere: Talqin finds your place and follows you.';

  @override
  String get tourQuranPage => 'The page';

  @override
  String get tourQuranPageText =>
      'Swipe to turn pages, hold an ayah for its options, tap once for full screen.';

  @override
  String get tourQuranOptions => 'Reciting options';

  @override
  String get tourQuranOptionsText =>
      'Hide: recite from memory. Ayah frame: boxes your ayah. Mistakes: mistake detection.';

  @override
  String get tourQuranTools => 'Page tools';

  @override
  String get tourQuranToolsText => 'The page\'s look, bookmarks and search.';

  @override
  String get tourLessonSteps => 'The lesson\'s steps';

  @override
  String get tourLessonStepsText =>
      'Listen, repeat, then recite from memory. The green step is where you are.';

  @override
  String get tourLessonMic => 'Start here';

  @override
  String get tourLessonMicText =>
      '▶ to listen, the microphone to repeat and recite.';

  @override
  String get tourLessonPage => 'The ayahs';

  @override
  String get tourLessonPageText =>
      'Hold an ayah to hear it or read its tafsir.';

  @override
  String get tourReviewReciteWhat => 'Recite from memory';

  @override
  String get tourReviewReciteWhatText =>
      'The text is hidden; each word shows as you say it.';

  @override
  String get tourReviewReciteMicText =>
      'Tap the microphone and recite from memory.';

  @override
  String get tourReviewRecitePeek => 'If you forget';

  @override
  String get tourReviewRecitePeekText =>
      'Hold a word to see it; it costs a star.';

  @override
  String get tourReviewSetup => 'What you memorized, and your review';

  @override
  String get tourReviewStartText =>
      'Add what you memorized, choose how much to review a day, then tap Save.';

  @override
  String get tourReviewTodayText =>
      'Tap Start the review and recite from memory.';

  @override
  String get tourReviewNearText =>
      'What you memorized lately, back until it stays.';

  @override
  String get tourReviewFarText =>
      'A share each day of what you memorized before, until you have reviewed it all.';

  @override
  String get tourReviewItem => 'Recite, or reviewed it myself';

  @override
  String get tourReviewItemText =>
      'Recite it here, or Reviewed it myself if you did, with your teacher for example.';

  @override
  String get tourReviewSetupText =>
      'Tap to change what you memorized and how much you review.';

  @override
  String get tourPlansReadyText => 'Tap a plan to start it.';

  @override
  String get tourPlansNewText => 'Or make your own.';

  @override
  String get tourPlansTodayText => 'Tap Start the lesson.';

  @override
  String get tourPlansPlan => 'Your plan';

  @override
  String get tourPlansPlanText =>
      'Your progress and next lesson. ⋮ to change or delete it.';

  @override
  String get tourPlansDaysText => 'The days a new lesson comes.';

  @override
  String get tourChSuggestText => 'A suggestion of what to do now.';

  @override
  String get tourChRangeText => 'Tap to set what you have memorized.';

  @override
  String get tourChGamesText => 'Tap a challenge to start it.';

  @override
  String get tourChWeakText =>
      'Ayahs you stumbled on: recite them until they stay.';

  @override
  String get tourChpWords => 'The words are hidden';

  @override
  String get tourChpWordsText =>
      'Each word shows as you recite it; if you forget, hold it.';

  @override
  String get tourChpMicText =>
      'Tap the microphone and recite from memory, then Finish to see your result.';

  @override
  String get tourChrAsk => 'The question';

  @override
  String get tourChrMicText => 'Tap the microphone and answer by reciting.';

  @override
  String get tourNpWayText =>
      'How many times to listen and repeat before reciting. Not sure? Leave it.';

  @override
  String get tourNpGoText => 'Tap here and your first lesson begins.';

  @override
  String get tourWirdPickText => 'It counts by itself as you recite.';

  @override
  String get tourWirdToday => 'Today\'s wird';

  @override
  String get tourWirdTodayText =>
      'Today\'s progress. Read it without the microphone? Tap I finished my wird.';

  @override
  String get tourWirdGoalText => 'Change your wird any time.';

  @override
  String get tourWirdRemindText => 'At the time you choose.';

  @override
  String get tourFindMic => 'Find by reciting';

  @override
  String get tourFindMicText =>
      'Tap the microphone and recite what you remember of the ayah.';

  @override
  String get tourFindType => 'Or type';

  @override
  String get tourFindTypeText => 'Type words of the ayah.';

  @override
  String get tourMutSurahText => 'Choose a surah to see its look-alikes.';

  @override
  String get tourMutCard => 'An ayah and the ones like it';

  @override
  String get tourMutCardText =>
      'The words that differ are marked. Tap an ayah to open it.';

  @override
  String get tourMutReviewText =>
      'Hides the look-alikes so you recall them yourself.';

  @override
  String get tourAdhkar => 'Counting the adhkar';

  @override
  String get tourAdhkarText =>
      'Touch a dhikr each time you say it to count it.';

  @override
  String get tourIndex => 'Find a surah';

  @override
  String get tourIndexText => 'Type a surah\'s name or a page number.';

  @override
  String get tourChFlash => 'Take them in before they hide';

  @override
  String get tourChFlashText =>
      'Take them in; then they hide and you recite them. The count waits until you close this.';

  @override
  String get tourChPageStartsText => 'Recite how the page starts, from memory.';

  @override
  String get tourChNextText => 'Recite the ayah after this one.';

  @override
  String get tourChSimilarText =>
      'Recite the ayah after this one, without mixing it with its look-alikes.';

  @override
  String get tourChWhere => 'Read the ayah';

  @override
  String get tourChWhereText => 'Read it, then pick where it is.';

  @override
  String get tourChPick => 'Pick the answer';

  @override
  String get tourChPickText => 'Tap your answer, then Next.';

  @override
  String get tourChFinish => 'The ayah without its end';

  @override
  String get tourChFinishText => 'Remember how this ayah ends.';

  @override
  String get tourChFinishPickText => 'Tap the right ending, then Next.';

  @override
  String get tourHomeBar => 'Your account and settings';

  @override
  String get tourHomeBarText =>
      'Your account and settings; write to us from here.';

  @override
  String get tourPlansRemindText => 'At the time you choose.';

  @override
  String get tourBadges => 'Your badges and level';

  @override
  String get tourBadgesText => 'What your lessons and challenges earned you.';

  @override
  String get tourChRecordsText => 'Your results in the challenges.';

  @override
  String get tourNpMushafText => 'The Mushaf you memorize from.';

  @override
  String get tourNpWhatText => 'Choose what to memorize.';

  @override
  String get tourNpPaceText =>
      'By ayahs or pages a day, or by a date to finish.';

  @override
  String get tourNpDaysText => 'A new lesson comes on these days only.';

  @override
  String get tourNpReadyText => 'Or start a ready plan in one tap.';

  @override
  String get memoAlsoReview => 'Change review too?';

  @override
  String get memoAlsoReviewText =>
      'Would you like to change what you\'ve memorized in your review?';

  @override
  String get memoAlsoChallenges => 'Change challenges too?';

  @override
  String get memoAlsoChallengesText =>
      'Would you like to change what you\'re memorizing in your challenges?';

  @override
  String get memoDontAsk => 'Don\'t ask me again';

  @override
  String get memoYes => 'Yes';

  @override
  String get memoNo => 'No';

  @override
  String get memoPickHelp =>
      'Choose what you memorized, scattered surahs too, then tap Add.';

  @override
  String get memoHadFaded => 'The faded ones are already in what you memorized';

  @override
  String get memoHadAll => 'This is already in what you memorized';
}
