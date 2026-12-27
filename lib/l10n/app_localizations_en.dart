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
  String get surahInfoTitle => 'About the surahs';

  @override
  String get surahInfoHelp => 'Each surah\'s names, theme and virtues';

  @override
  String get surahInfoNote =>
      'Choose a surah to see its names, theme and virtues';

  @override
  String get surahInfoOpen => 'About the surah';

  @override
  String get surahInfoMakki => 'Makki';

  @override
  String get surahInfoMadani => 'Madani';

  @override
  String surahInfoOrder(int n) {
    return 'Order of revelation: $n';
  }

  @override
  String get surahInfoGoal => 'Its theme';

  @override
  String get surahInfoNames => 'Its names';

  @override
  String get surahInfoVirtues => 'Its virtues';

  @override
  String get surahInfoBukhari => 'Reported by al-Bukhari';

  @override
  String get surahInfoMuslim => 'Reported by Muslim';

  @override
  String get surahInfoBoth => 'Reported by al-Bukhari and Muslim';

  @override
  String surahInfoGrade(String grade) {
    return 'Its grade: $grade';
  }

  @override
  String surahInfoMore(int count) {
    return 'More hadiths ($count)';
  }

  @override
  String get surahInfoHadiths =>
      'Hadiths shown: those in al-Bukhari or Muslim, and those graded sahih or hasan';

  @override
  String quranBack(int n) {
    return 'Back to page $n';
  }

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
  String get homeIndexSearch => 'Index and search';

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
  String get followOnlyTitle => 'We haven\'t turned on mistake detection yet.';

  @override
  String get followOnlyBody =>
      'The app only follows your recitation; it does not tell you when you make a mistake.';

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
  String get searchTitle => 'Search';

  @override
  String get searchAllHint => 'A surah, a page or words of an ayah';

  @override
  String goToPage(int page) {
    return 'Go to page $page';
  }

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
  String get unsavedTitle => 'Your changes aren\'t saved.';

  @override
  String get unsavedLeave => 'Leave without saving';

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
  String get findSurahs => 'Surahs';

  @override
  String get findHizbs => 'Hizbs';

  @override
  String get findJuzs => 'Juz';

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
  String get errorNoMic => 'No microphone found.';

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
  String get quranTextSizeHelp =>
      'A bigger font makes the page longer: scroll down to finish it';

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
  String get pageAlike => 'Highlight similar ayahs';

  @override
  String get pageAlikeHelp =>
      'A light shade behind ayahs that look alike; hold one to see them';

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
  String get micAskTitle => 'Which microphone?';

  @override
  String get micAskText =>
      'If your phone is nearby, use its microphone for the best audio quality.';

  @override
  String get micDevice => 'Phone microphone';

  @override
  String get micHeadset => 'Earbuds microphone';

  @override
  String get micDontAsk => 'Don’t ask me again';

  @override
  String get micDontAskHelp => 'You can change this in Settings';

  @override
  String get micSetting => 'Microphone with Bluetooth earbuds';

  @override
  String get micAsk => 'Ask me';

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
  String mutLikeIt(int count) {
    return 'Ayahs like it ($count)';
  }

  @override
  String get mutDiffer => 'The words in color differ from it';

  @override
  String get mutSearch => 'Find an ayah by typing or reciting it';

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
  String get wirdMarkAsk => 'Did you finish today\'s wird?';

  @override
  String get wirdMarkYes => 'Yes, I did';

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
  String get listenShort => 'Listen to the reciter';

  @override
  String get repeatShort => 'Repeat the ayahs with the text in view';

  @override
  String get testShort => 'Recite the passage from memory';

  @override
  String get reciteShort => 'Recite the ayahs from memory';

  @override
  String get micListen => 'Tap to listen';

  @override
  String get micRepeat => 'Tap to repeat';

  @override
  String get micRecite => 'Tap to recite';

  @override
  String get micRead => 'Tap to read';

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
    return 'You can see $count words at most. Memorize these ayahs again, then recite them from memory.';
  }

  @override
  String get peekWord => 'Show the word';

  @override
  String get peekAyah => 'Show the ayah';

  @override
  String get reviewPeekCost =>
      'Hold a word to show it or its ayah; it lowers your stars.';

  @override
  String get partsEdit => 'Edit the parts';

  @override
  String get partsTitle => 'Lesson parts';

  @override
  String get partsHelp => 'Tap a dot to cut there, or to undo the cut.';

  @override
  String get partsCut => 'Cut here';

  @override
  String get partsJoin => 'Undo the cut here';

  @override
  String get partsLess => 'Fewer parts';

  @override
  String get partsMore => 'More parts';

  @override
  String get partsRestart =>
      'If you change the parts, the lesson starts again from its first step.';

  @override
  String get partsAsWay => 'As your way cuts it';

  @override
  String get partsSave => 'Save';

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
  String get lessonStarted => 'In progress';

  @override
  String get todayLesson => 'Today\'s lesson';

  @override
  String get todayLessonDone => 'Well done! You\'ve finished today\'s lesson.';

  @override
  String todayNextLesson(String day) {
    return 'Next lesson: $day';
  }

  @override
  String get todayOpenReview => 'Start review';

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
  String get planByDays => 'By a date';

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
  String get updateRequired => 'This update is needed to keep using the app';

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
  String get scrollDownRest => 'Scroll down to see the rest of the page';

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
  String get mushafMaghribi => 'King Fahd Complex Warsh text';

  @override
  String get mushafMaghribiHelp =>
      'The Complex\'s text in the Maghribi dabt, in a size you choose.';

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
  String get mushafWarsh6236 => 'Warsh Mushaf (scanned)';

  @override
  String get mushafWarsh6236Help => 'Its ayat numbered the Kufan way.';

  @override
  String get mushafKfqc => 'King Fahd Complex Warsh Mushaf';

  @override
  String get mushafKfqcShort => 'KFQC Mushaf';

  @override
  String get mushafKfqcHelp => 'The King Fahd Complex\'s Mushaf.';

  @override
  String get mushafShathili => 'The Shathili Mushaf';

  @override
  String get mushafShathiliHelp =>
      'The Algerian Warsh Mushaf (King Fahd Complex print) as its scanned pages, its ayat numbered the Kufan way. Its pages are in the app, no internet needed.';

  @override
  String get mushafPagesSource => 'Where the scanned pages come from';

  @override
  String get mushafPagesShort => 'Scanned pages';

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
      'Download all its pages (about 60 MB) to read it without internet.';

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
  String get readingMaghribi => 'The Complex\'s text';

  @override
  String get readingOriginal => 'King Fahd Complex\'s Warsh text, resizable';

  @override
  String get dabtMaghribi => 'Maghribi dabt';

  @override
  String get optionAyahBox => 'Ayah box';

  @override
  String get ayahBoxTip => 'A box highlights the ayah you\'re reciting';

  @override
  String get pageLoading => 'Loading page…';

  @override
  String get stripScroll => 'Scroll to see the rest';

  @override
  String get pageOffline =>
      'Couldn\'t load the page. Check your internet connection.';

  @override
  String get pageOfflineHelp =>
      'Download all the Mushaf pages to read offline.';

  @override
  String get pageDownloadAll => 'Download all pages';

  @override
  String get mushafDownloadAskTitle => 'Download the whole Mushaf';

  @override
  String get mushafDownloadAskBody =>
      'About 60 MB. Keep the app open until the download finishes. The screen will stay on automatically. If you leave the app, the download will resume when you return.';

  @override
  String get mushafDownloadAskGo => 'Download now';

  @override
  String get pageOrTextA => 'Or tap';

  @override
  String get pageOrTextB =>
      'at the top to read the King Fahd Complex text offline.';

  @override
  String get browserSignInTitle => 'Continue in your browser';

  @override
  String get browserSignInBody =>
      'We\'ve opened Google in your browser. Choose your account, then return to Talqin.';

  @override
  String get signInOtherWay =>
      'An account with this email already exists. Try signing in with Google or your email and password.';

  @override
  String get howPlansTitle => 'How do memorization plans work?';

  @override
  String get howListen =>
      'Listen to the lesson\'s ayahs as many times as you like.';

  @override
  String get howRepeat =>
      'Repeat the ayahs with the text in view. Talqin follows along word by word and counts your repetitions.';

  @override
  String get howRecite =>
      'Recite from memory with the text hidden. Each word appears as you say it, and you can peek up to three times if you forget.';

  @override
  String get howReviewTitle => 'Review';

  @override
  String get howReview =>
      'Each lesson is automatically scheduled for review one day after memorization. The intervals then gradually increase: after 3 days, 7 days, 14 days, and 30 days, then every two or three months to help reinforce what you\'ve memorized.';

  @override
  String get howPointsTitle => 'Earn points';

  @override
  String get howPoints =>
      'Earn points and badges with every lesson and review. Talqin can also remind you of your lessons if you like.';

  @override
  String get howPlansOk => 'Got it';

  @override
  String get planMushaf => 'Memorize from';

  @override
  String get lessonRemind => 'Remind me of my lessons';

  @override
  String lessonRemindHelp(String time) {
    return 'We\'ll remind you of your lessons every day at $time';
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
    return 'We\'ll remind you of your wird $when: $prayers';
  }

  @override
  String lessonRemindSalah(String when, String prayers) {
    return 'We\'ll remind you of your lessons $when: $prayers';
  }

  @override
  String get salahWhich => 'Which prayers?';

  @override
  String get salahNone => 'Choose at least one prayer';

  @override
  String get salahPlace => 'Your city';

  @override
  String get salahPlaceNone => 'Choose your city to calculate prayer times.';

  @override
  String get salahPlaceChange => 'Change';

  @override
  String get salahPlaceChoose => 'Choose';

  @override
  String get salahUseGps => 'Use my current location';

  @override
  String get salahGpsHelp =>
      'Your location is only used to calculate prayer times. It stays on your device and updates automatically when you travel.';

  @override
  String salahGpsNear(String city) {
    return 'My location: near $city';
  }

  @override
  String get salahSearch => 'Search for your city';

  @override
  String get salahNoCity =>
      'No city found by that name. Try another name or use your location.';

  @override
  String get salahLocating => 'Finding your location…';

  @override
  String get salahGpsOff =>
      'Location services are off. Turn them on and try again.';

  @override
  String get salahGpsDenied =>
      'Location access was denied. Choose your city from the list.';

  @override
  String get salahGpsDeniedForever =>
      'Location access is blocked. Allow it in the app settings, or choose your city from the list.';

  @override
  String get salahGpsFailed =>
      'Couldn\'t find your location. Try again or choose your city from the list.';

  @override
  String get openLocationSettings => 'Location settings';

  @override
  String get openAppSettings => 'App settings';

  @override
  String get salahMethod => 'Calculation method';

  @override
  String salahMethodAuto(String name) {
    return 'Your country\'s method: $name';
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
  String get salahHanafi => 'Hanafi Asr';

  @override
  String get salahHanafiHelp =>
      'Asr starts later, when an object\'s shadow is twice its length.';

  @override
  String get salahTimesNote =>
      'Prayer times are calculated daily on your device, even offline. They may differ by a few minutes from your mosque\'s times.';

  @override
  String get lessonReminderTitle => 'Memorization lessons';

  @override
  String get lessonReminderBody => 'Time for today\'s lesson and reviews.';

  @override
  String get lessonChannel => 'Lesson reminders';

  @override
  String get openNotificationSettings => 'Notification settings';

  @override
  String get lockScreenTitle => 'On the lock screen';

  @override
  String get lockScreenHelp =>
      'To see reminders on your lock screen, allow them in your device settings.';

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
  String get dayAyahTitle => 'Ayah of the day';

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
      'This tafsir follows the narration of Hafs. Some words may differ in Warsh.';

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
  String get emailNameRequired => 'Enter your name.';

  @override
  String get emailAddress => 'Email';

  @override
  String get emailProviders =>
      'Use an email address from a well-known provider such as Gmail, Outlook, Hotmail, Yahoo, iCloud, or others.';

  @override
  String get emailBadFormat => 'This email address isn\'t valid.';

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
  String get passwordRequired => 'Enter your password.';

  @override
  String passwordHint(int n) {
    return 'At least $n characters, with letters and numbers.';
  }

  @override
  String passwordShort(int n) {
    return 'At least $n characters.';
  }

  @override
  String get passwordSimple => 'Use a mix of letters and numbers.';

  @override
  String get passwordWeak =>
      'This password is easy to guess. Choose a stronger one.';

  @override
  String get emailSignUpAction => 'Create my account';

  @override
  String get emailToSignUp => 'No account yet? Create one';

  @override
  String get emailToSignIn => 'Have an account? Sign in';

  @override
  String get emailInUse =>
      'An account already uses this email. Sign in, or choose a new password with “Forgot your password?”.';

  @override
  String get emailWrongPassword =>
      'The email or password is incorrect. If you signed up with Google, use the Google button to sign in.';

  @override
  String get emailDisabled =>
      'Your account has been disabled. Please contact us.';

  @override
  String get emailTooMany =>
      'Too many attempts. Wait a few minutes, then try again.';

  @override
  String get emailOffline =>
      'You\'re offline. Check your connection, then try again.';

  @override
  String get emailNotOpen =>
      'Email sign-up isn\'t available yet. Use Google for now.';

  @override
  String get emailSignInAgain =>
      'For your account\'s security, sign out and back in, then try again.';

  @override
  String get emailResetSend => 'Send me the link';

  @override
  String emailResetSent(String email) {
    return 'If $email is linked to a Talqin account, you\'ll get a link to choose a new password. Check your spam folder too.';
  }

  @override
  String get emailBackToSignIn => 'Back to sign in';

  @override
  String get emailConfirmTitle => 'Verify your email';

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
      'Your email isn\'t verified yet. Open the link in the email, then try again.';

  @override
  String get emailSendAgain => 'Send the link again';

  @override
  String emailSendAgainIn(int seconds) {
    return 'Resend in $seconds s';
  }

  @override
  String get emailSentAgain => 'Email sent. Check your inbox.';

  @override
  String get emailOtherAccount => 'Use another account';

  @override
  String get emailConfirmAction => 'Confirm';

  @override
  String get changePassword => 'Change password';

  @override
  String get changePasswordDone => 'Password changed.';

  @override
  String get changePasswordForgot => 'Forgot it? Send me a link';

  @override
  String get deletePasswordTitle => 'Your password';

  @override
  String get deletePasswordBody =>
      'Enter your password to confirm account deletion.';

  @override
  String get emailTaken =>
      'This email is linked to another Talqin account, possibly through Google. Sign in the way you signed up.';

  @override
  String reciterSurahsOnPhone(int count) {
    return '$count of 114 surahs';
  }

  @override
  String get reciterNotDownloaded => 'Not downloaded yet';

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
      'Choose the surahs you want to listen to offline. They\'ll stay on your device until you delete them.';

  @override
  String get reciterSelectAll => 'Select all';

  @override
  String get reciterDownloaded => 'Downloaded';

  @override
  String reciterDownloadSelected(String size) {
    return 'Download selected · $size';
  }

  @override
  String get reciterDownloadAskTitle => 'Download selected surahs?';

  @override
  String reciterDownloadAskBody(String size) {
    return 'About $size. Keep the app open until the download finishes. The screen will stay on automatically. If you leave the app, the download will resume when you return. You can stop it anytime, and what you\'ve downloaded will stay on your device.';
  }

  @override
  String get reciterDownloadGo => 'Download';

  @override
  String get reciterDownloadDone => 'Download complete.';

  @override
  String get reciterDownloadFailed =>
      'Download stopped. Check your internet connection and try again. What you\'ve downloaded will stay on your device.';

  @override
  String get reciterDownloadBusy =>
      'Another reciter\'s audio is downloading. Please wait for it to finish.';

  @override
  String get reciterNotForDownload =>
      'Couldn\'t load this reciter\'s audio. Check your internet connection.';

  @override
  String get reciterDelete => 'Delete this reciter\'s audio from your device';

  @override
  String get reciterDeleteBody =>
      'All of this reciter\'s audio will be deleted from your device, including anything you\'ve downloaded or listened to. It will download again when you listen.';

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
  String get planByPages => 'Pages per day';

  @override
  String get planPagesLabel => 'Pages per day';

  @override
  String get planPagesHelp =>
      'Each lesson covers only one surah. If a surah ends halfway through a page, the next surah starts a new lesson.';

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
      'Test your memorization with challenges like a teacher\'s quiz';

  @override
  String get howChTitle => 'How do the challenges work?';

  @override
  String get howChRange =>
      'Select the surahs, juz or hizbs you\'ve memorized, or enter page or ayah numbers. The questions come from your selection, which you can change anytime.';

  @override
  String get howChPick =>
      'Tap a challenge, choose the passage, then select the level or number of questions if available. Tap “Start” when you\'re ready.';

  @override
  String get howChAnswerTitle => 'Answer';

  @override
  String get howChAnswer =>
      'Recite the answer from memory while Talqin listens. For “Finish the ayah” and “Where is this ayah?”, just tap your answer. No recitation needed.';

  @override
  String get howChHelpTitle => 'If you forget';

  @override
  String get howChHelp =>
      'Press and hold a hidden word to reveal it, or tap “Hint” or “Show me” for questions you answer by reciting.';

  @override
  String get howChWeak =>
      'Ayahs you got wrong or needed help with appear at the top of the challenges page. Practise them, and they\'ll disappear once you recite them without help.';

  @override
  String get howChPoints =>
      'Earn points for every challenge you finish, and collect badges as you progress.';

  @override
  String get chHidden => 'Test your memory';

  @override
  String get chHiddenHelp =>
      'Recite a passage of your choice with the words hidden';

  @override
  String get chFlash => 'Show, then hide';

  @override
  String get chFlashHelp =>
      'Ayahs appear for a few seconds, then disappear. Recite them from memory';

  @override
  String get chPageStarts => 'Page starts';

  @override
  String get chPageStartsHelp =>
      'We give you a page number. Recite how it starts';

  @override
  String get chNextAyah => 'Recite the next ayah';

  @override
  String get chNextAyahHelp => 'We show you an ayah. Recite the next one';

  @override
  String get chFinishAyah => 'Finish the ayah';

  @override
  String get chFinishAyahHelp =>
      'We show you an unfinished ayah. Choose how it ends';

  @override
  String get chSimilar => 'Similar ayahs';

  @override
  String get chSimilarHelp =>
      'Recite the ayah without mixing it up with similar ones';

  @override
  String get chWhereIs => 'Where is this ayah?';

  @override
  String get chWhereIsHelp =>
      'Choose the surah, juz, hizb or page. No recitation needed';

  @override
  String get chRangeTitle => 'What I\'ve memorized';

  @override
  String get chStepRange => 'Choose what you\'ve memorized';

  @override
  String get chStepGames => 'Choose a challenge';

  @override
  String get chRangeHelp =>
      'Select the surahs, juz or hizbs you\'ve memorized. You can choose more than one. Or enter page or ayah numbers, then save.';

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
  String get chInsideChosen => 'Faded items are already part of your selection';

  @override
  String get chRangeNone => 'Nothing selected yet';

  @override
  String get chSearchSurah => 'Search by surah name or number';

  @override
  String get chNoSurahFound => 'No surah found by that name';

  @override
  String get chClearAll => 'Clear all';

  @override
  String get chNotHere =>
      'This passage isn\'t in the Mushaf. Check the numbers.';

  @override
  String chWillAdd(String what) {
    return 'Will be added when you save: $what';
  }

  @override
  String get chRangeFirst =>
      'First, select what you\'ve memorized so we can ask questions about it.';

  @override
  String get chFromPlans => 'Add what I\'ve memorized in my plans';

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
  String get chWhichPassage => 'Which passage do you want to test yourself on?';

  @override
  String get chPlayIn => 'Questions from';

  @override
  String get chAllMemorized => 'Everything I\'ve memorized';

  @override
  String get chOneStretch => 'A passage I choose';

  @override
  String get chLevel => 'Level';

  @override
  String get chEasy => 'Easy';

  @override
  String get chMedium => 'Medium';

  @override
  String get chHard => 'Hard';

  @override
  String get chEasyHelp => 'The first and last words of each ayah are visible';

  @override
  String get chMediumHelp => 'Only the first word of each ayah is visible';

  @override
  String get chHardHelp => 'All words are hidden';

  @override
  String get chFlashLong => 'Long';

  @override
  String get chFlashMid => 'Medium';

  @override
  String get chFlashShort => 'Quick look';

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
  String get chPickHelp =>
      'Choose what you\'d like to be quizzed on. You can select more than one.';

  @override
  String get chLevelOneAnswer =>
      'Some levels are off because every answer in them would be the same.';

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
      'Ayahs you needed help with. Review them, and they\'ll disappear from the list once you recite them without help.';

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
  String get chWeakAside => 'Mark as mastered';

  @override
  String get chPractise => 'Recite';

  @override
  String chShowAll(int n) {
    return 'Show all ($n)';
  }

  @override
  String get chShowLess => 'Show less';

  @override
  String get chRecords => 'Your stats';

  @override
  String get chRightAnswers => 'Correct answers';

  @override
  String get chPlayed => 'Challenges completed';

  @override
  String get chBadgeFirst => 'First step';

  @override
  String get chBadgeFirstHelp => 'Completed your first challenge';

  @override
  String get chBadgeAll => 'Explorer';

  @override
  String get chBadgeAllHelp => 'Tried every challenge';

  @override
  String get chBadgeDaily7 => 'A steady week';

  @override
  String get chBadgeDaily7Help =>
      'Completed the daily challenge 7 days in a row';

  @override
  String get chBadgeDaily30 => 'A steady month';

  @override
  String get chBadgeDaily30Help =>
      'Completed the daily challenge 30 days in a row';

  @override
  String get chBadgeRight100 => 'A hundred answers';

  @override
  String get chBadgeRight100Help => 'Gave 100 correct answers';

  @override
  String get chBadgeSimilar => 'Look-alike master';

  @override
  String get chBadgeSimilarHelp => 'Recited 25 similar ayahs correctly';

  @override
  String get chBadgeHardPage => 'A page from memory';

  @override
  String get chBadgeHardPageHelp =>
      'Recited a whole page on Hard without any help';

  @override
  String get chBadgeHardHizb => 'Hizb memorizer';

  @override
  String get chBadgeHardHizbHelp =>
      'Recited a whole hizb on Hard with a score of 90 or more';

  @override
  String get chBadgeHardJuz => 'Juz memorizer';

  @override
  String get chBadgeHardJuzHelp =>
      'A whole juz on Hard with a score of 90 or more';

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
  String get chResult1 => 'Good, keep reviewing!';

  @override
  String get chResult0 => 'Needs more review';

  @override
  String chScore(int score) {
    return '$score out of 100';
  }

  @override
  String chPassageDetails(int done, int total) {
    return 'You recited $done of $total words without help';
  }

  @override
  String chRoundDetails(int right, int total) {
    return '$right of $total correct';
  }

  @override
  String get chResultWeak => 'Ayahs to review';

  @override
  String get chResultWeakHelp =>
      'Added to “Needs review” on the challenges page.';

  @override
  String get chAgain => 'Try again';

  @override
  String get chBackToChallenges => 'Back to challenges';

  @override
  String get chNoPassage => 'Couldn\'t show this passage. Choose another one.';

  @override
  String get chNoQuestions =>
      'Not enough questions from your memorized ayahs. Add more to “What I memorize”.';

  @override
  String get chNoSimilar =>
      'No look-alike ayahs in what you’ve memorized. Add more surahs to “What I memorize”.';

  @override
  String chMemorizeNow(int seconds) {
    return 'Memorize them. They’ll disappear in ${seconds}s.';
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
      'The words will disappear, and listening will start automatically.';

  @override
  String get chReady => 'I\'m ready';

  @override
  String get chQuietPaused =>
      'Listening paused after a long silence. Nothing was lost. Tap the microphone to pick up where you left off.';

  @override
  String get chQuietPausedRound =>
      'Listening paused after a long silence. Tap the microphone to answer, or use a hint.';

  @override
  String get chSkippedHint =>
      'You skipped some words (in red). Recite them to finish.';

  @override
  String get chGapHint =>
      'You skipped one or more ayahs. Recite them to finish.';

  @override
  String get chReciteHint =>
      'Recite from memory. The words will appear as you go. Press and hold a word to see it.';

  @override
  String get chPausedHint => 'Paused. Tap the microphone to continue.';

  @override
  String get chStartHint => 'Tap the microphone and recite from memory';

  @override
  String get chFinish => 'Finish';

  @override
  String get chPause => 'Pause';

  @override
  String chAskPage(int page) {
    return 'Recite the beginning of page $page';
  }

  @override
  String get chAskNext => 'Recite the ayah that comes next';

  @override
  String get chAskSimilar =>
      'Recite the next ayah, and watch out for its look-alikes.';

  @override
  String get chRight => 'Well done!';

  @override
  String get chWrong => 'That\'s not the ayah we asked for';

  @override
  String chWrongAt(String where) {
    return 'You recited from another passage: $where';
  }

  @override
  String chWrongAlike(String where) {
    return 'You mixed it up with a similar ayah: $where';
  }

  @override
  String chWentPast(String where) {
    return 'We heard you at $where, but didn’t clearly hear the ayah we asked for. Tap the microphone and recite it.';
  }

  @override
  String get chHint => 'Hint';

  @override
  String get chShowMe => 'Show answer';

  @override
  String get chSeeResult => 'See results';

  @override
  String get chListeningRound => 'Listening… recite your answer';

  @override
  String get chTapToAnswer => 'Tap the microphone and recite your answer';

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
      'The last word is hidden, and the choices are quite different from it';

  @override
  String get chFinishMediumHelp =>
      'The last word is hidden, and the choices rhyme with it';

  @override
  String get chFinishHardHelp =>
      'The last two words are hidden, and the choices are very similar to them';

  @override
  String get badgesLessons => 'Lessons and recitation';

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
  String get noticesEmpty => 'No notifications yet';

  @override
  String get noticesEmptyHelp =>
      'You’ll see your new badges, the levels you reach, and what’s new in Talqin here.';

  @override
  String noticeLevel(int n) {
    return 'You reached level $n';
  }

  @override
  String get noticeLevelHelp => 'Well done! Tap to see your points and badges.';

  @override
  String noticeUpdate(String version) {
    return 'New Talqin version: $version';
  }

  @override
  String get noticeUpdateHelp => 'Update the app to see what’s new.';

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
  String get stepTestWhole => 'Practice reciting the lesson from memory';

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
  String get stepsAll => 'All steps';

  @override
  String get stepsAllHelp => 'Tap any step to go to it.';

  @override
  String stepsPart(int n, int total) {
    return 'Part $n of $total';
  }

  @override
  String get stepsBefore => 'Before you start';

  @override
  String get stepsEnd => 'To finish';

  @override
  String get stepsHere => 'You\'re here';

  @override
  String get introWhat => 'What you\'ll do';

  @override
  String introTimes(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n times',
      two: 'twice',
      one: 'once',
    );
    return '$_temp0';
  }

  @override
  String introListen(String times) {
    return 'Listen to the reciter $times';
  }

  @override
  String introRepeat(String times) {
    return 'Repeat with the text in front of you $times';
  }

  @override
  String introRepeatFade(String times) {
    return 'Repeat them $times as the text gradually fades';
  }

  @override
  String introTest(String times) {
    return 'Recite them from memory $times';
  }

  @override
  String introTestHints(String times) {
    return 'Recite them from memory $times, with fewer hints each time';
  }

  @override
  String get introRecite => 'Recite all the ayahs from memory to earn stars';

  @override
  String get introGoListen => 'Start listening';

  @override
  String get introGoRepeat => 'Start repeating';

  @override
  String get introGoRecite => 'Start reciting';

  @override
  String get introText => 'Show the text first';

  @override
  String get introHide => 'Don\'t show this card in the following steps';

  @override
  String get testHint =>
      'The text is hidden. Recite from memory, and the words will appear as you go. Press and hold a word to see it.';

  @override
  String get holdAyahTip =>
      'Press and hold an ayah to listen to it on its own or read its tafsir.';

  @override
  String get planWay => 'Memorization method';

  @override
  String get wayWhole => 'The whole lesson';

  @override
  String get wayParts => 'Parts, then the whole';

  @override
  String get wayLinked => 'Linked parts';

  @override
  String get wayAyahs => 'Ayah by ayah, with linking';

  @override
  String get wayWholeHelp =>
      'Listen to the whole lesson and repeat it, then recite it from memory.';

  @override
  String get wayPartsHelp =>
      'Three parts: listen to each one and repeat it, then repeat them all together.';

  @override
  String get wayLinkedHelp =>
      'Three parts: listen to each one, repeat it and link it to the earlier parts, then repeat them all together.';

  @override
  String get wayAyahsHelp =>
      'Listen to each ayah and repeat it, then link it to the ayahs before it.';

  @override
  String get wayFade => 'The text gradually fades';

  @override
  String get wayFadeParts => 'Parts with fading text';

  @override
  String get wayFadeHelp =>
      'Repeat the lesson as the text gradually fades, then recite it with fewer hints each time.';

  @override
  String get wayFadePartsHelp =>
      'Three parts: repeat each as the text gradually fades, then recite it with hints and link it to the previous parts.';

  @override
  String get wayForWhole => 'For short lessons';

  @override
  String get wayForParts => 'For longer lessons';

  @override
  String get wayForLinked =>
      'If you tend to forget the beginning by the time you reach the end';

  @override
  String get wayForAyahs => 'If you prefer to take your time memorizing';

  @override
  String get wayForFade => 'If you memorize by looking at the text';

  @override
  String get wayForFadeParts =>
      'If you memorize by looking at the text, for longer lessons';

  @override
  String get wayTagLink => 'With linking';

  @override
  String get wayTagFade => 'Fading text';

  @override
  String get wayTagHints => 'Fewer hints';

  @override
  String get wayFadeOption => 'Hide the text gradually';

  @override
  String get wayHintsOption => 'Fewer hints each time';

  @override
  String planSumLessons(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n lessons',
      one: '1 lesson',
    );
    return '$_temp0';
  }

  @override
  String planSumDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String planSummary(String what, String lessons, String days) {
    return 'You\'ll memorize $what over $lessons and complete the plan in about $days.';
  }

  @override
  String get mapTitle => 'Your memorization map';

  @override
  String get mapHelp =>
      'Each square represents a juz and fills up as you memorize it. Tap a juz to see its surahs.';

  @override
  String get mapFirm => 'Well established';

  @override
  String get mapFresh => 'Recently memorized';

  @override
  String get mapWeak => 'Due for review';

  @override
  String get mapReviewNow => 'Review now';

  @override
  String get mapNone => 'Nothing memorized here yet';

  @override
  String get wayMine => 'My methods';

  @override
  String get wayNew => 'Create a method';

  @override
  String get wayEditOwn => 'Edit';

  @override
  String wayDeleteAsk(String name) {
    return 'Delete “$name”? Any plans you made with it will stay as they are.';
  }

  @override
  String get wayThisPlan => 'This plan\'s way';

  @override
  String get wayTitleNew => 'New method';

  @override
  String get wayTitleEdit => 'Edit method';

  @override
  String get wayName => 'Method name';

  @override
  String wayNameDefault(int n) {
    return 'My method $n';
  }

  @override
  String get wayCut => 'Lesson sections';

  @override
  String get wayCutWhole => 'Whole';

  @override
  String get wayCutParts => 'Parts';

  @override
  String get wayCutAyahs => 'Ayahs';

  @override
  String get wayPartsCount => 'Number of parts';

  @override
  String get wayAyahsAPart => 'Ayahs per part';

  @override
  String get wayCutHelpWhole =>
      'Work through the whole lesson at once, as usual.';

  @override
  String get wayCutHelpParts =>
      'Parts of similar length, ending at the end of an ayah or at a pause in a long ayah.';

  @override
  String get wayCutHelpAyahs =>
      'Each part has one or a few ayahs. If the last part is very short, it joins the one before it.';

  @override
  String get wayFirst => 'First, listen to the whole lesson';

  @override
  String get wayEachPart => 'For each part';

  @override
  String get wayTheLesson => 'The lesson';

  @override
  String get wayListen => 'Listen to the reciter';

  @override
  String get wayRepeat => 'Repeat with the text';

  @override
  String get wayTest => 'Practice reciting from memory';

  @override
  String get wayLink => 'Link each new part';

  @override
  String get wayLinkNone => 'No linking';

  @override
  String get wayLinkAll => 'With all earlier parts';

  @override
  String get wayLinkPrevious => 'With the previous part';

  @override
  String get wayLinkRepeat => 'Repeat them together';

  @override
  String get wayEnd => 'Finally, repeat the whole lesson';

  @override
  String get wayLast =>
      'The last step is always to recite the whole lesson from memory. This is where you earn stars.';

  @override
  String get waySteps => 'Lesson steps';

  @override
  String wayExample(String lesson) {
    return 'Example: $lesson';
  }

  @override
  String wayExamplePage(String lesson) {
    return 'Example: a whole page, $lesson';
  }

  @override
  String get wayFirstLesson => 'Your first lesson';

  @override
  String get wayShowSteps => 'See an example';

  @override
  String wayShort(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'This lesson is short, so it\'s split into just $n parts.',
      one: 'This lesson is short, so you\'ll memorize it all at once.',
    );
    return '$_temp0';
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
  String wayShowRest(int n) {
    return 'Show the other steps ($n)';
  }

  @override
  String wayPartIs(int n, String ayahs) {
    return 'Part $n: $ayahs';
  }

  @override
  String get waySave => 'Save and use';

  @override
  String get wayGuideTitle => 'Create your own method';

  @override
  String get wayGuide =>
      'Choose how to memorize your lesson: all at once, in parts of similar length, or ayah by ayah. For each part, set how many times to listen to the reciter, repeat with the text, and, if you like, recite from memory. Link each new part to the earlier ones to help you remember them together, then repeat the whole lesson at the end.\n\nFor example: one page a day in three parts. Listen to each part 3 times and repeat it 10 times. After each new part, repeat it with the earlier ones 5 times. At the end, repeat the whole page 10 times, then recite it from memory.\n\nYou\'ll see the numbered steps just as they\'ll appear in your lessons. Your method is saved for future plans.';

  @override
  String waySumParts(int n) {
    return '$n parts';
  }

  @override
  String waySumAyahs(int n) {
    return '$n ayahs per part';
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
      'Memorize the whole lesson at once, or learn it part by part and link the parts together. Choose a ready-made method or create your own in “Way of memorizing”.';

  @override
  String get wayRestore => 'Restore original';

  @override
  String wayEditReady(String name) {
    return 'Edit “$name”';
  }

  @override
  String get planOrReady => 'Or choose a ready-made plan';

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
      'On these days, you\'ll review instead of memorizing anything new. Work through what you\'ve memorized in turn, up to your daily limit.';

  @override
  String get planReviewNone => 'No review-only days';

  @override
  String get planReviewMost => 'Daily review limit';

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
    return 'Today is for review only. Review everything you\'ve memorized ($what).';
  }

  @override
  String reviewDayShare(String what) {
    return 'Today is for review only. Review $what of what you\'ve memorized, and leave the rest for the next review days.';
  }

  @override
  String get reviewDayDone => 'You\'ve finished today\'s review.';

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
    return '$done of $all recited';
  }

  @override
  String get adhkarAllSaid =>
      'You\'ve finished the adhkar. May Allah accept them from you.';

  @override
  String get adhkarAgain => 'Start again';

  @override
  String get adhkarTap => 'Tap each dhikr as you say it.';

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
      'The adhkar are quoted directly from the hadith books listed with them, and the ayahs are in the Warsh narration. Hadiths not found in al-Bukhari or Muslim were graded sahih or hasan by al-Albani, or have a grading in the Encyclopedia of Prophetic Hadiths.';

  @override
  String get adhkarHadith => 'Hadith text';

  @override
  String get pageAbout => 'About this page';

  @override
  String get learnArabic => 'The texts in this section are in Arabic.';

  @override
  String get learnAyah => 'From the ayah';

  @override
  String get learnOpenAyah => 'Open in the Mushaf';

  @override
  String get learnMore => 'Read more';

  @override
  String get learnLess => 'Show less';

  @override
  String get wordsNote =>
      'The ayahs, their numbering, and word meanings here follow the Hafs ‘an ‘Asim narration. Some words and their meanings may differ in the Warsh narration.';

  @override
  String get wordsCredit =>
      'Word meanings: Tafsir Center for Quranic Studies (tafsir.net). Ayah text: tanzil.net.';

  @override
  String wordsAyah(int n) {
    return 'Ayah $n (Hafs numbering)';
  }

  @override
  String get wordsAll => 'All ayah words';

  @override
  String get wordsFewer => 'Hide known words';

  @override
  String get asbabNote =>
      'Narrations on the reasons for the revelation of the ayahs, with their sources. From the Tafsir Center for Quranic Studies. Ayahs in parentheses appear as in the book, in the Hafs narration.';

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
      'Published books on the rules of the Warsh narration. They don\'t replace a skilled teacher.';

  @override
  String bookDownload(String mb) {
    return 'Download book ($mb MB)';
  }

  @override
  String get bookOnce => 'Download once and read offline anytime.';

  @override
  String get bookFailed =>
      'Couldn\'t download the book. Check your internet connection and try again.';

  @override
  String bookPages(int n) {
    return '$n pages';
  }

  @override
  String get bookGoTo => 'Go to a page';

  @override
  String get bookPageNumber => 'Enter page number';

  @override
  String bookPage(int n, int all) {
    return 'Page $n of $all';
  }

  @override
  String get bookNext => 'Next page';

  @override
  String get bookBefore => 'Previous page';

  @override
  String get bookUnreadable => 'Couldn\'t open the book.';

  @override
  String get learnAzraq => 'Tariq al-Azraq';

  @override
  String get mutunAll => 'General tajweed texts, not specific to Warsh';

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
  String get mutunHideHelp => 'Tap a verse to reveal it as you memorize.';

  @override
  String mutunNext(String title) {
    return 'Next chapter: $title';
  }

  @override
  String get mutunCredit =>
      'The texts of al-Jazariyyah and the Tuhfah are taken from two carefully edited copies on ketabonline.com. If you spot a mistake, please let us know.';

  @override
  String get hadithExplain => 'Hadith explanation';

  @override
  String get hadithLessons => 'What we learn';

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
      'Source: the Encyclopedia of Prophetic Hadiths (HadeethEnc.com). Texts are quoted as they appear in the source.';

  @override
  String get homeMemorizeTile => 'Memorize';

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
  String get revAllDone => 'You\'ve finished today\'s review';

  @override
  String get todayStartReview => 'Start review';

  @override
  String get todayGoOnReview => 'Continue review';

  @override
  String get todayReviewDone => 'Well done! You\'ve finished today\'s review.';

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
  String get revStartHelp => 'Add what you memorized to review it.';

  @override
  String get revToday => 'Today\'s review';

  @override
  String get revNear => 'Recent memorization';

  @override
  String get revNearNone => 'Nothing to review here today';

  @override
  String get revFar => 'Older memorization';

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
  String get revFarDone =>
      'You\'ve finished today\'s review of older memorization.';

  @override
  String get revFarMore => 'You can review the next portion too.';

  @override
  String get revFarNone =>
      'What you memorize moves into older memorization after 30 days.';

  @override
  String get revWeak =>
      'To strengthen your memory, review it daily until you can recite it without looking.';

  @override
  String get revRecite => 'Recite';

  @override
  String get revSelf => 'I reviewed it myself';

  @override
  String get revSelfDone => 'Marked as reviewed';

  @override
  String revSelfAsk(String name) {
    return 'Did you review $name yourself?';
  }

  @override
  String get revSelfYes => 'Yes, I did';

  @override
  String get revUndo => 'Undo';

  @override
  String get revMine => 'Your memorization';

  @override
  String get revMineHelp =>
      'What you\'ve memorized in your plans and what you add here from earlier memorization.';

  @override
  String revMineAmount(String juz) {
    return 'About $juz of 30 juz';
  }

  @override
  String get revMineEmpty => 'Nothing added yet';

  @override
  String get revMineAdd => 'Add memorization';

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
  String get revMineRecent => 'Memorized recently';

  @override
  String get revMineLong => 'Memorized a while ago';

  @override
  String get revRemove => 'Remove';

  @override
  String get revAddTitle => 'What do you know by heart?';

  @override
  String get revAddWhole => 'The whole Quran';

  @override
  String get revAddJuzs => 'Juz';

  @override
  String get revAddHizbs => 'Hizbs';

  @override
  String get revAddSurahs => 'Surahs';

  @override
  String get revAddWhen => 'When did you memorize it?';

  @override
  String get revAddLongHelp => 'Goes straight into older memorization.';

  @override
  String get revAddRecentHelp =>
      'If you memorized it in the last 30 days, you\'ll review it in recent memorization first.';

  @override
  String get revAddButton => 'Add';

  @override
  String get revAmount => 'How much a day?';

  @override
  String get revAmountHelp =>
      'For older memorization. Each portion picks up where the last one left off.';

  @override
  String get revQuarter => 'A quarter of a hizb';

  @override
  String get revHalf => 'Half a hizb';

  @override
  String get revCustom => 'Custom';

  @override
  String get revCustomTitle => 'Custom amount';

  @override
  String get revCustomCount => 'Amount';

  @override
  String get revDays => 'Review days';

  @override
  String get revDaysHelp =>
      'Choose your review days. On days off, anything due for review waits until your next review day.';

  @override
  String get revHowTitle => 'How does review work?';

  @override
  String get revHowMine =>
      'Add what you know by heart: the whole Quran, juzs, hizbs or surahs. Anything you memorize in your plans is added automatically.';

  @override
  String get revHowNear =>
      'You\'ll review what you memorized in the last 30 days after 1, 3, 7, 14 and 30 days. If you peek at any words, you\'ll review it sooner.';

  @override
  String get revHowFar =>
      'For the rest, you\'ll review one portion each review day, in the amount you choose. Each portion picks up where the last one left off. Once you\'ve reviewed everything, you start again.';

  @override
  String get revHowRecite =>
      'Tap “Recite” and recite from memory with the words hidden. Talqin follows along, and you lose a star for each word you peek at.';

  @override
  String get revHowSelf =>
      'If you reviewed with your teacher or during prayer, choose “I reviewed it myself”.';

  @override
  String get revHowWeak =>
      'Anything you peek at in older memorization comes back for review the next day, until you can recite it without looking.';

  @override
  String get revDayNote =>
      'No new lesson today. It\'s a day off from memorizing.';

  @override
  String get revFrom => 'From';

  @override
  String get revTo => 'To';

  @override
  String get revWeakTitle => 'For reinforcement';

  @override
  String revJuzs(int a, int b) {
    return 'Juzs $a–$b';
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
  String get revSetup => 'Set up review';

  @override
  String get revMushaf => 'Review from';

  @override
  String get revSetupSave => 'Save';

  @override
  String get revNothingToday => 'Nothing to review today';

  @override
  String get revDaysNone => 'No review days';

  @override
  String get revDaysNoneHelp =>
      'You haven\'t selected any review days, so nothing you\'ve memorized will come back for review.';

  @override
  String get revRestToday => 'Today isn\'t a review day';

  @override
  String get memDays => 'Memorizing days';

  @override
  String get memDaysAll => 'Every day';

  @override
  String get memDaysNone =>
      'No memorizing days selected, so there are no new lessons.';

  @override
  String get memDaysHelp =>
      'These days apply to all your plans. You\'ll get a new lesson only on these days. You can set review days on the review page.';

  @override
  String get navContact => 'Contact us';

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
  String get tourShow => 'Take a page tour';

  @override
  String get tourSection => 'Getting to know the app';

  @override
  String get tourAgain => 'App tour';

  @override
  String get tourAgainHelp => 'Show the tour again whenever you open a page.';

  @override
  String get tourHomeQuran => 'Recite with the Mushaf';

  @override
  String get tourHomeQuranText =>
      'Tap Continue, then the microphone, and recite: Talqin follows you word by word.';

  @override
  String get tourHomeQuick => 'Index and search';

  @override
  String get tourHomeQuickText =>
      'Browse the surahs, search for ayahs, and keep bookmarks to go back to your places easily.';

  @override
  String get tourHomeWird => 'Your day';

  @override
  String get tourHomeWirdText =>
      'Set your daily wird, follow your progress in your statistics, and fortify yourself with adhkar.';

  @override
  String get tourHomeMemorize => 'Memorization and review';

  @override
  String get tourHomeMemorizeText =>
      'Memorize and review every day, test your memorization, discover similar ayahs, and follow your mistakes and progress.';

  @override
  String get tourHomeLearn => 'Learn and understand';

  @override
  String get tourHomeLearnText =>
      'Discover tools and sources that help you understand the Quran and go deeper into its meanings.';

  @override
  String get tourHomeBell => 'Notifications';

  @override
  String get tourHomeBellText => 'Here you get the app\'s notifications.';

  @override
  String get tourQuranMic => 'Tap and recite';

  @override
  String get tourQuranMicText =>
      'Tap and start reciting from anywhere. Talqin will find your place and follow along.';

  @override
  String get tourQuranPage => 'The page';

  @override
  String get tourQuranPageText =>
      'Swipe to turn pages, press and hold an ayah for its options, or tap once for full screen.';

  @override
  String get tourQuranSwipe => 'Turning pages';

  @override
  String get tourQuranSwipeText => 'Swipe to turn pages.';

  @override
  String get tourQuranScrollText => 'Scroll to turn pages.';

  @override
  String get tourQuranFull => 'Full screen';

  @override
  String get tourQuranFullText =>
      'Tap the page once for full screen, and again to come back.';

  @override
  String get tourQuranHold => 'An ayah\'s options';

  @override
  String get tourQuranHoldText => 'Press and hold an ayah for its options.';

  @override
  String get tourQuranOptions => 'Recitation options';

  @override
  String get tourQuranOptionsText =>
      'Hide: recite from memory. Ayah frame: boxes your ayah. Mistakes: mistake detection.';

  @override
  String get tourQuranTools => 'Page tools';

  @override
  String get tourQuranToolsText =>
      'Change the page\'s look, add bookmarks, or search.';

  @override
  String get tourQuranSurah => 'About the surah';

  @override
  String get tourQuranSurahText =>
      'Tap the surah\'s name to learn its names, its theme and its virtues.';

  @override
  String get tourLessonSteps => 'Lesson steps';

  @override
  String get tourLessonStepsText =>
      'Listen, repeat, then recite from memory. The green step shows where you are.';

  @override
  String get tourLessonMic => 'Start here';

  @override
  String get tourLessonMicText =>
      'Tap ▶ to listen, or the microphone to repeat and recite.';

  @override
  String get tourLessonPage => 'The ayahs';

  @override
  String get tourLessonPageText =>
      'Press and hold an ayah to hear it or read its tafsir.';

  @override
  String get tourReviewReciteWhat => 'Recite from memory';

  @override
  String get tourReviewReciteWhatText =>
      'The text is hidden. Each word appears as you say it.';

  @override
  String get tourReviewReciteMicText =>
      'Tap the microphone and recite from memory.';

  @override
  String get tourReviewRecitePeek => 'If you forget';

  @override
  String get tourReviewRecitePeekText =>
      'Hold a word to reveal it. It costs one star.';

  @override
  String get tourReviewSetup => 'Memorized passages and review settings';

  @override
  String get tourReviewStartText =>
      'Add what you’ve memorized, choose how much to review each day, then tap Save.';

  @override
  String get tourReviewTodayText =>
      'Tap Start the review and recite from memory.';

  @override
  String get tourReviewTodayLaterText =>
      'Your daily review appears here. Tap Start review when it\'s due.';

  @override
  String get tourReviewNearText =>
      'Review what you’ve memorized recently until it sticks.';

  @override
  String get tourReviewFarText =>
      'Review a portion of what you’ve memorized in the past each day, until you’ve covered it all.';

  @override
  String get tourReviewItem => 'Recite or mark as reviewed';

  @override
  String get tourReviewItemText =>
      'Tap Recite here, or Reviewed it myself if you’ve already reviewed it with your teacher, for example.';

  @override
  String get tourReviewSetupText =>
      'Tap to update what you’ve memorized and how much you review each day.';

  @override
  String get tourPlansReadyText => 'Tap a plan to get started.';

  @override
  String get tourPlansNewText => 'Or create your own.';

  @override
  String get tourPlansTodayText => 'Tap Start the lesson.';

  @override
  String get tourPlansPlan => 'Your plan';

  @override
  String get tourPlansPlanText =>
      'See your progress and next lesson here. Tap ⋮ to edit or delete the plan.';

  @override
  String get tourPlansDaysText => 'The days you get a new lesson.';

  @override
  String get tourChSuggestText => 'A suggestion for what to start with now.';

  @override
  String get tourChRangeText => 'Tap to select what you’ve memorized.';

  @override
  String get tourChGamesText => 'Tap a challenge to start it.';

  @override
  String get tourChWeakText =>
      'Recite the ayahs you stumbled on until they stick.';

  @override
  String get tourChpWords => 'Hidden words';

  @override
  String get tourChpWordsText =>
      'Words appear as you recite. If you forget one, hold it to reveal it.';

  @override
  String get tourChpMicText =>
      'Tap the microphone and recite from memory, then tap Finish to see your result.';

  @override
  String get tourChrAsk => 'The question';

  @override
  String get tourChrMicText => 'Tap the microphone and answer by reciting.';

  @override
  String get tourNpWayText =>
      'Choose how you memorize each lesson. Not sure? Choose \"The whole lesson\".';

  @override
  String get tourNpGoText => 'Tap here to start your first lesson.';

  @override
  String get tourWirdPickText =>
      'Your wird is tracked automatically as you recite.';

  @override
  String get tourWirdToday => 'Today\'s wird';

  @override
  String get tourWirdTodayText =>
      'Your progress today. Read your wird without the microphone? Tap I finished my wird.';

  @override
  String get tourWirdGoalText => 'Change the length of your wird any time.';

  @override
  String get tourWirdRemindText => 'At the time you choose.';

  @override
  String get tourFindMic => 'Find by reciting';

  @override
  String get tourFindMicText =>
      'Tap the microphone and recite what you remember of the ayah.';

  @override
  String get tourSearchType => 'Type what you look for';

  @override
  String get tourSearchTypeText =>
      'A surah\'s name, a page number or words of an ayah.';

  @override
  String get tourMutSurahText =>
      'Choose a surah to explore its similar verses.';

  @override
  String get tourMutCard => 'An ayah and its similar verses';

  @override
  String get tourMutCardText =>
      'The words that differ are highlighted. Tap an ayah to open it.';

  @override
  String get tourMutReviewText =>
      'The similar verses are hidden so you can recall them yourself.';

  @override
  String get tourAdhkar => 'Counting adhkar';

  @override
  String get tourAdhkarText =>
      'Tap the dhikr each time you say it to keep count.';

  @override
  String get tourChFlash => 'Memorize them before they disappear';

  @override
  String get tourChFlashText =>
      'Memorize them, then recite from memory once they disappear. The timer won’t start until you close this.';

  @override
  String get tourChPageStartsText =>
      'Recite the start of the requested page from memory.';

  @override
  String get tourChNextText => 'Recite the next ayah.';

  @override
  String get tourChSimilarText =>
      'Recite the next ayah without mixing it up with similar verses.';

  @override
  String get tourChWhere => 'Read the ayah';

  @override
  String get tourChWhereText => 'Read it, then choose where it appears.';

  @override
  String get tourChPick => 'Choose an answer';

  @override
  String get tourChPickText => 'Tap your answer, then tap Next.';

  @override
  String get tourChFinish => 'Ayah with a missing ending';

  @override
  String get tourChFinishText => 'Remember how this ayah ends.';

  @override
  String get tourChFinishPickText =>
      'Choose the correct ending, then tap Next.';

  @override
  String get tourHomeBar => 'Your account and settings';

  @override
  String get tourHomeBarText =>
      'Find your account and settings here, or send us a message.';

  @override
  String get tourPlansRemindText => 'At the time you choose.';

  @override
  String get tourBadges => 'Your badges and level';

  @override
  String get tourBadgesText =>
      'What you’ve earned through lessons and challenges.';

  @override
  String get tourChRecordsText => 'Your challenge results.';

  @override
  String get tourNpMushafText => 'The Mushaf you memorize from.';

  @override
  String get tourNpWhatText => 'Choose what you want to memorize.';

  @override
  String get tourNpPaceText =>
      'Set a daily number of ayahs or pages, or choose a date to finish memorizing.';

  @override
  String get tourNpDaysText => 'You’ll get a new lesson only on these days.';

  @override
  String get tourNpReadyText => 'Or start a ready-made plan in one tap.';

  @override
  String get memoAlsoReview =>
      'Change what you memorized on the review page too?';

  @override
  String get memoAlsoReviewText =>
      'Do you want to change what you memorized on the review page too?';

  @override
  String get memoAlsoChallenges =>
      'Change what you memorized on the challenges page too?';

  @override
  String get memoAlsoChallengesText =>
      'Do you want to change what you memorized on the challenges page too?';

  @override
  String get memoDontAsk => 'Don’t ask me again';

  @override
  String get memoYes => 'Yes';

  @override
  String get memoNo => 'No';

  @override
  String get memoPickHelp =>
      'Select what you’ve memorized, even if the surahs are scattered, then tap Add.';

  @override
  String get memoHadFaded =>
      'The faded parts are already in your memorized passages';

  @override
  String get memoHadAll => 'This is already in what you memorized';

  @override
  String get chNoMistakesYet =>
      'Talqin doesn\'t detect mistakes yet; it only follows your recitation.';

  @override
  String chRoundDetailsVoice(int right, int total) {
    return '$right of $total recited';
  }
}
