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
  String get homeHeadline => 'Recite, and Talqin follows you word by word';

  @override
  String get homeChoose => 'What would you like to do?';

  @override
  String get continueTitle => 'Continue where you stopped';

  @override
  String get startFatiha => 'Start with Al-Fatihah';

  @override
  String get continueAction => 'Continue';

  @override
  String get tileSurahTitle => 'A surah or page';

  @override
  String get tileSurahHelp => 'Choose where to start';

  @override
  String get tileFindHelp => 'Recite, and we find where it is';

  @override
  String get tileMistakesHelp => 'Finds your recitation mistakes';

  @override
  String get comingSoon => 'Soon';

  @override
  String get mistakesSoonTitle =>
      'Mistake detection is not available right now';

  @override
  String get mistakesSoonBody =>
      'The mistake detection server is not answering right now. Use Follow only meanwhile, and try again in a little while.';

  @override
  String get modeMemorizeTitle => 'Mistake detection';

  @override
  String get modeMemorizeHelp =>
      'Recite from memory or from the page: the text follows you word by word, and each word with a mistake is coloured.';

  @override
  String get modeMemorizeNote =>
      'Finds mistakes in letters and tashkeel, and missed or extra words.';

  @override
  String get modeFollowTitle => 'Follow only';

  @override
  String get modeFollowHelp =>
      'Recite from memory or from the page: the text follows you word by word.';

  @override
  String get modeFollowNote => 'Follow only, without mistake detection.';

  @override
  String get modeFindTitle => 'Find an ayah';

  @override
  String get modeFindHelp =>
      'Recite an ayah or a few words: every place with them shows, then tap the one you want.';

  @override
  String get disclaimer =>
      'This app uses AI and is still in its first versions, so it can be wrong. It is only a help: do not rely on it 100% or use it instead of a skilled, licensed teacher.';

  @override
  String get disclaimerTapWord =>
      'Tap a word and listen to your recitation to check for yourself.';

  @override
  String get deviceReady => 'Ready';

  @override
  String deviceLoading(int percent) {
    return 'Getting ready $percent%';
  }

  @override
  String get deviceChecking => 'Getting ready…';

  @override
  String get deviceServer => 'Following online';

  @override
  String get deviceSlow => 'Following online';

  @override
  String get deviceError => 'Could not get ready';

  @override
  String get startTitle => 'Where do you start?';

  @override
  String get startAuto => 'Found from your recitation';

  @override
  String get startAutoHelp =>
      'Start anywhere: your place is found after a few words.';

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
  String get statusIdle => 'Ready';

  @override
  String get statusListening => 'Listening…';

  @override
  String get statusFinishing => 'Finishing the last phrase…';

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
  String get startToShowText =>
      'Tap the microphone and start reciting: the text shows here.';

  @override
  String get hideText => 'Hide the text';

  @override
  String get hideTextHelp => 'Each word shows as you say it';

  @override
  String get textSize => 'Text size';

  @override
  String get countOk => 'Correct';

  @override
  String get countTashkeel => 'Tashkeel';

  @override
  String get countLetter => 'Letter';

  @override
  String get countMissing => 'Missed';

  @override
  String get countUnsure => 'Unsure';

  @override
  String get countExtra => 'Extra';

  @override
  String get tapWordHint =>
      'Tap a word to hear how you said it, a coloured one to see the mistake';

  @override
  String get followTapHint =>
      'Hold a word to listen to its ayah or start from it';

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
      'The letters are right, but a vowel, a shadda or a natural madd came out differently.';

  @override
  String get helpLetter =>
      'A different letter was heard, or a letter was missing or added.';

  @override
  String get helpMissing => 'This word was not heard in your recitation.';

  @override
  String get helpExtra =>
      'Words that are not in the ayah were heard between two words.';

  @override
  String get modelUnsure => 'the model is not sure';

  @override
  String get expected => 'Correct';

  @override
  String get heardFromYou => 'What you said';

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
      'Tap the microphone, then recite an ayah or a few words.';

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
  String get errorConnect =>
      'Could not reach the server. Check your internet connection.';

  @override
  String errorServer(String message) {
    return 'Server error: $message';
  }

  @override
  String get errorMic =>
      'Talqin needs the microphone to listen to your recitation.';

  @override
  String get errorMicBusy => 'The microphone could not start.';

  @override
  String get errorFirstLoad =>
      'Could not load the Mushaf text. The app needs the server the first time it starts.';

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
  String get sectionReciting => 'Reciting';

  @override
  String get haptics => 'Vibration';

  @override
  String get hapticsHelp => 'When starting, stopping and finding your place';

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
  String get close => 'Close';

  @override
  String get riwayah => 'Riwayah';

  @override
  String get sectionAbout => 'About';

  @override
  String versionN(String version) {
    return 'Version $version';
  }

  @override
  String get licenses => 'Licenses';

  @override
  String get licensesHelp =>
      'The fonts, the drawing and the open-source software Talqin uses';

  @override
  String get countsTitle => 'Heard so far';

  @override
  String get setupStart => 'Start';

  @override
  String get errorNeedsServer =>
      'Could not reach the mistake detection server. Check your internet connection, or recite with Follow only: it works without the server.';

  @override
  String get followInstead => 'Follow only';

  @override
  String errorEarLoading(int percent) {
    return 'Following is getting ready ($percent%). Start again in a moment.';
  }

  @override
  String get errorEarFailed =>
      'Following could not get ready. Check your internet connection, then press the microphone again.';

  @override
  String get errorEarSlow =>
      'Following needs the internet now, and it cannot be reached. Check your connection, then try again.';

  @override
  String get statusLoadingModel => 'Getting ready…';

  @override
  String get loadingModelHint =>
      'Following gets ready when Talqin opens: a few seconds, then listening starts.';

  @override
  String get homeTitle => 'Home';

  @override
  String get backToQuran => 'Back to the Mushaf';

  @override
  String get optionMistakes => 'Mistakes';

  @override
  String get optionHide => 'Hide';

  @override
  String get mistakesOnHint => 'Mistake detection on';

  @override
  String get mistakesOffHint => 'Mistake detection off: Follow only';

  @override
  String get memorizeTapHint =>
      'Press the mic and recite: mistakes show in colour';

  @override
  String get peekHint => 'Hold a hidden word to see it';

  @override
  String get accountTitle => 'Your account';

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
  String get signOut => 'Sign out';

  @override
  String get deleteAccount => 'Delete account';

  @override
  String get deleteAccountHelp =>
      'Your account and everything kept in it are deleted for good.';

  @override
  String get deleteAccountTitle => 'Delete your account?';

  @override
  String get deleteAccountBody =>
      'Your account and everything kept in it are deleted for good: this cannot be undone. You may be asked to sign in again to confirm.';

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
  String get statsSignIn =>
      'Sign in to have your recitation counted: the time, the ayahs and your streak of days.';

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
      zero: 'Start your streak today',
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
  String get streakKeep => 'Recite one whole ayah today to keep your streak';

  @override
  String get streakStart => 'Recite one whole ayah to start your streak';

  @override
  String get statsToday => 'Today';

  @override
  String get statsTime => 'Time';

  @override
  String get statsAyahs => 'Ayahs';

  @override
  String get statsWords => 'Words';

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
  String get statsSignInShort => 'Sign in to count your days of recitation';

  @override
  String get wirdTitle => 'Your daily wird';

  @override
  String get wirdPick => 'Choose your daily wird';

  @override
  String get wirdPickHelp => 'Minutes, pages or ayahs a day, with a reminder';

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
  String get wirdRemind => 'Remind me';

  @override
  String wirdRemindHelp(String time) {
    return 'Every day at $time, unless it is done by then';
  }

  @override
  String get wirdRemindTime => 'Reminder time';

  @override
  String get wirdRemindDenied =>
      'Talqin may not show notifications. Allow them in the phone\'s settings to get reminders.';

  @override
  String get wirdBattery =>
      'If reminders do not arrive, let Talqin run in the background in your phone\'s battery settings.';

  @override
  String get wirdStop => 'Stop the wird';

  @override
  String wirdReminderBody(String goal) {
    return 'Time for your wird: $goal. Pick up where you stopped.';
  }

  @override
  String get wirdChannel => 'Wird reminders';

  @override
  String get homeSignInTitle => 'Memorization, wird and statistics';

  @override
  String get homeSignInHelp =>
      'Sign in to start a memorization plan, choose a daily wird and have your recitation counted';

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
  String get reviewHint => 'Recite it from memory';

  @override
  String planLesson(int n) {
    return 'Lesson $n';
  }

  @override
  String listenHint(String reciter) {
    return 'Listen to $reciter and follow the ayahs';
  }

  @override
  String get repeatHint =>
      'Press the mic and recite with the text showing: each time you reach the end counts';

  @override
  String get reciteHint =>
      'Recite from memory with the text hidden: the words show as you recite them';

  @override
  String get audioUnavailable =>
      'The reciter\'s audio is not available yet. Skip listening, or try again later.';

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
  String get peekCost => 'Hold a word to see it, for a star';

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
    return 'To the next level: $points';
  }

  @override
  String get pointsHow =>
      'A point for each ayah you recite whole, and points for each listen and repeat, each lesson learned and review done, more with more stars.';

  @override
  String get achievementsTitle => 'Your achievements';

  @override
  String get badgesTitle => 'Badges';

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
  String get badgeJuzAmma => 'Juz Amma';

  @override
  String get badgeJuzAmmaWhy => 'You memorized all of Juz Amma';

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
  String get badgeStreak30Why => 'You recited thirty days in a row';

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
  String get plansSignIn =>
      'Sign in to start a memorization plan: listen to the reciter, repeat, then recite from memory.';

  @override
  String get planStart => 'Start a memorization plan';

  @override
  String get planStartHelp =>
      'Listen to the reciter, then repeat, then recite from memory';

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
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total lessons',
      one: '1 lesson',
    );
    return '$done of $_temp0';
  }

  @override
  String get planLate => 'Past its day';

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
  String get presetJuzAmmaHelp => 'From An-Nas to An-Naba';

  @override
  String get presetMulkWeek => 'Al-Mulk in a week';

  @override
  String get presetKahfMonth => 'Al-Kahf in a month';

  @override
  String get presetYasinWeeks => 'Ya-Sin in two weeks';

  @override
  String get presetBaqara => 'Al-Baqarah';

  @override
  String get planReciter => 'Reciter';

  @override
  String get planListens => 'Times to listen in each lesson';

  @override
  String get planRepeats => 'Times to repeat in each lesson';

  @override
  String get planReady => 'Ready plans';

  @override
  String get planOwn => 'Create your plan';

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
  String get planPace => 'Ayahs and pace';

  @override
  String get planPaceHelp => 'How many ayahs a day, or when to finish.';

  @override
  String get planPaceKept =>
      'The lessons you did stay as they are: the new pace starts from the next lesson.';

  @override
  String planPerDay(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ayahs a day',
      one: '1 ayah a day',
    );
    return '$_temp0';
  }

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
      'The server could not be reached to delete the progress it keeps, so nothing was deleted. Check your internet connection, then try again.';

  @override
  String get shareSwitch => 'Share my recitations';

  @override
  String get shareSwitchHelp =>
      'Kept with your account and reviewed by the Talqin team.';

  @override
  String get shareSwitchHelpGuest =>
      'Sent anonymously and reviewed by the Talqin team.';

  @override
  String get aboutYouTitle => 'About you (optional)';

  @override
  String get aboutYouHelp =>
      'This is important for us: it helps us improve the model so it follows every voice well.';

  @override
  String get publishSwitch => 'Publish in an open dataset';

  @override
  String get publishSwitchHelp =>
      'Anonymously, for future projects and for others working on Quran recitation.';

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
  String get tajweedKnows => 'I know its rules';

  @override
  String get tajweedUnknown => 'I don\'t';

  @override
  String get notSaid => 'Not said';

  @override
  String get deleteShared => 'Ask us to delete the recitations I shared';

  @override
  String contactDeleteShared(String id) {
    return 'Please delete the recitations I shared with Talqin.\n\nApp install id: $id';
  }

  @override
  String get deleteAlsoShared => 'Also delete the recitations I shared';

  @override
  String get deleteAlsoSharedHelp =>
      'If you keep them, they stay to train Talqin without your name or email, and can no longer be deleted afterwards.';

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
  String get aiNoteTitle => 'Please note';

  @override
  String get aiNoteDontShow => 'Don\'t show this again';

  @override
  String get aiNoteOk => 'OK';

  @override
  String get aiNoteIcon => 'About finding mistakes';

  @override
  String get streakGuestHelp =>
      'Recite every day: your days in a row and today\'s reciting time';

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
  String get lessonPaused =>
      'Paused: tap the microphone to go on from where you stopped. What you recited stays shown.';

  @override
  String get lessonSkipped =>
      'You skipped some words (in red) or ayahs: recite them too to finish the lesson.';

  @override
  String get startOver => 'Start over';

  @override
  String get bookmarkRename => 'Name the bookmark';

  @override
  String get bookmarkNameHint => 'For example: wird';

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
  String get bookmarksEmptyPages =>
      'No pages yet. Bookmark this page with the button above.';

  @override
  String get bookmarksEmptyPagesHome =>
      'No pages yet. Open a page and bookmark it from its top bar.';

  @override
  String get bookmarksEmptyAyahs => 'No ayahs yet. Tap an ayah to bookmark it.';

  @override
  String get undo => 'Undo';

  @override
  String get more => 'More';

  @override
  String get planPractice => 'Practice settings';

  @override
  String get planPracticeHelp =>
      'How many times you listen to the reciter, how many times he says each ayah, and how many times you repeat, in each lesson.';

  @override
  String get planReadyHelp => 'Plans made for you, started with one tap.';

  @override
  String get planReadyOpen => 'Browse the ready plans';

  @override
  String get planReadyList =>
      'Juz Amma, Al-Mulk in a week, Al-Kahf in a month, and more.';

  @override
  String get planOwnHelp =>
      'Pick a surah, a juz or more, and how many ayahs a day or when to finish.';

  @override
  String planReadyStarted(int percent) {
    return 'Started · $percent%';
  }

  @override
  String get planReadyDone => 'Done';

  @override
  String get planReadyContinue => 'Go on with it from your plans';

  @override
  String get presetJuzAmmaAbout =>
      'The surahs of Juz Amma, the short ones first: from An-Nas to An-Naba.';

  @override
  String get presetMulkAbout =>
      'All of Al-Mulk in seven days, a few ayahs a day.';

  @override
  String get presetKahfAbout => 'All of Al-Kahf in thirty days.';

  @override
  String get presetYasinAbout => 'All of Ya-Sin in fourteen days.';

  @override
  String get presetBaqaraAbout =>
      'Al-Baqarah at an easy pace, five ayahs a day.';

  @override
  String get scrollDownHint => 'Scroll down to go from page to page';

  @override
  String get contactTitle => 'Contact us';

  @override
  String get contactSubtitle => 'A question, a problem or an idea';

  @override
  String get contactHelp =>
      'Write to us with a question, a problem you ran into, or an idea. We answer by email.';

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
  String get contactBadEmail => 'Enter a valid email, so we can answer you.';

  @override
  String get contactRequired => 'This is needed.';

  @override
  String get contactMessageQuestion => 'Your question';

  @override
  String get contactMessageProblem =>
      'What went wrong? What did you do, and what happened?';

  @override
  String get contactMessageIdea => 'Your idea';

  @override
  String get contactSend => 'Send';

  @override
  String get contactSending => 'Sending…';

  @override
  String get contactSent => 'We got your message';

  @override
  String get contactSentHelp => 'Thank you. We will answer you by email soon.';

  @override
  String get contactBack => 'Back';

  @override
  String get contactAnother => 'Send another message';

  @override
  String get contactNoConnection =>
      'Could not send it. Check your internet connection, then try again.';

  @override
  String get errorQuiet => 'Session stopped because of inactivity.';

  @override
  String get shareNoMore => 'Don\'t ask me again';

  @override
  String get planFree => 'Free';

  @override
  String get planTrial => 'Free trial';

  @override
  String get planBasic => 'Basic';

  @override
  String get planMedium => 'Medium';

  @override
  String get planPro => 'Pro';

  @override
  String get subTitle => 'Your plan';

  @override
  String get subPlans => 'The plans';

  @override
  String get subNow => 'Your plan now';

  @override
  String subUntil(String date) {
    return 'Until $date';
  }

  @override
  String subTrialLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days of trial left',
      one: '1 day of trial left',
      zero: 'Your trial ends today',
    );
    return '$_temp0';
  }

  @override
  String subTrialOffer(int days, int words) {
    return 'Try mistake detection free for $days days, about $words words a day. The trial starts with your first checked recitation.';
  }

  @override
  String get subTrialOver => 'Your free trial is over. Go on with a plan.';

  @override
  String subWordsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count words left today',
      one: '1 word left today',
      zero: 'No words left today',
    );
    return '$_temp0';
  }

  @override
  String subHoursLeft(String hours) {
    return '$hours hours left this week';
  }

  @override
  String subOf(String total) {
    return 'of $total';
  }

  @override
  String get subNoLimit => 'No limit';

  @override
  String subResets(String when) {
    return 'Back $when';
  }

  @override
  String get subMidnight => 'at midnight';

  @override
  String get subSunday => 'on Sunday';

  @override
  String get subRefresh => 'Refresh';

  @override
  String get subSignIn =>
      'Sign in to see your plan, and try mistake detection free.';

  @override
  String subPrice(int price) {
    return '$price DA a month';
  }

  @override
  String get subOnWebsite =>
      'Plans are chosen on talqin.app with the same account; then tap Refresh here.';

  @override
  String get subSubscribe => 'Subscribe';

  @override
  String get subPaySoon =>
      'Payment opens soon. To try a plan now, ask the Talqin team to give you one.';

  @override
  String get subYours => 'Yours';

  @override
  String get subCheckingDown =>
      'Mistake detection is not working right now; it will be back soon.';

  @override
  String get featFollow => 'Recitation following';

  @override
  String get featMemorization => 'Memorization plans, streaks and statistics';

  @override
  String featWordsDay(int count) {
    return 'Mistake detection: $count words a day';
  }

  @override
  String featHoursWeek(String hours) {
    return 'Mistake detection: $hours hours a week';
  }

  @override
  String get featVoiceSession =>
      'Hear your own voice for a tapped word, in the same recitation';

  @override
  String get featVoiceHistory => 'Hear your mistakes from past recitations';

  @override
  String get featMistakeStats => 'Your mistakes kept, with their statistics';

  @override
  String get featFirst => 'First in the waiting line';

  @override
  String lockedFrom(String plan) {
    return 'Available from $plan';
  }

  @override
  String get lockedMemorization =>
      'Memorization plans, streaks and statistics come with Basic.';

  @override
  String get lockedSee => 'See the plans';

  @override
  String get lockedVoice => 'Hearing your own voice comes with Medium';

  @override
  String get notNow => 'Not now';

  @override
  String lineQueue(int position, String wait) {
    return 'You are number $position in line, about $wait. Following goes on; what you recite is checked when your turn comes.';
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
      'Mistake detection is busy right now. Following goes on; try again soon.';

  @override
  String get offFull =>
      'Mistake detection is full right now. Following goes on; try again in a few minutes.';

  @override
  String get offDown => 'Mistake detection stopped for now. Following goes on.';

  @override
  String get offElsewhere =>
      'Mistake detection moved to your newer recitation on the same account. Following goes on.';

  @override
  String offWords(String when) {
    return 'Today\'s words are used up; they come back $when. Following goes on.';
  }

  @override
  String offHours(String when) {
    return 'This week\'s hours are used up; they come back $when. Following goes on.';
  }

  @override
  String get offPlan =>
      'Your plan has no mistake detection. Following goes on.';

  @override
  String get offSignIn => 'Sign in for mistake detection. Following goes on.';

  @override
  String leftWordsShort(int count) {
    return '$count left';
  }

  @override
  String leftHoursShort(String hours) {
    return '$hours h left';
  }

  @override
  String get needSignIn => 'Sign in for mistake detection';

  @override
  String needSignInHelp(int days) {
    return 'With your account, try mistake detection free for $days days.';
  }

  @override
  String get needPlan => 'Mistake detection comes with a plan';

  @override
  String get mistakesTitle => 'My mistakes';

  @override
  String mistakesEmpty(int days) {
    return 'No saved mistakes yet. Your recitations\' mistakes are kept here for $days days.';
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
  String get mistakesDeleteSure => 'All the saved clips are deleted for good.';

  @override
  String get mistakesLocked =>
      'Saving, hearing and counting your mistakes comes with Pro.';

  @override
  String get mistakesMore => 'More';

  @override
  String get mistakesClipFailed =>
      'Could not load the sound. Check your internet connection, then try again.';

  @override
  String mistakesWeekOf(String date) {
    return 'Week of $date';
  }

  @override
  String get mistakesNeedInternet =>
      'Mistake detection on: it needs the internet, connect to check your mistakes';

  @override
  String quotaLow(String left) {
    return 'Mistake detection: $left';
  }

  @override
  String get newTitle => 'A new recitation?';

  @override
  String get newBody =>
      'The last recitation\'s result will be cleared from this page. Did you see it?';

  @override
  String get newProSaved =>
      'Your mistakes are saved in My mistakes: you can review them later.';

  @override
  String get newStart => 'New recitation';

  @override
  String get mistakesCardHelp => 'Your saved mistakes and their statistics';

  @override
  String get lessonNotChecked =>
      'Mistake detection was off in this recitation: turn on Mistakes while you recite, if your plan has it.';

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
  String get reportThis => 'Report this verdict';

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
  String get reportWhat =>
      'The sound of the phrase you said the word in, and what Talqin heard, go with the report, for the team to look at.';

  @override
  String get reportThanks =>
      'Thank you: your report was sent, and we will look at it.';

  @override
  String get subExtend => '30 more days';

  @override
  String get subUpgrade => 'Upgrade';

  @override
  String get subLater => 'After your plan';

  @override
  String subCredit(int credit) {
    return '$credit DA off for the days left of your plan; this one starts today, for 30 days.';
  }

  @override
  String get subUpgradeHelp => 'This plan starts today, for 30 days.';

  @override
  String get subExtendHelp => '30 days added after your current ones.';

  @override
  String get subLaterHelp => 'It starts when your current plan ends.';

  @override
  String subPay(int price) {
    return '$price DA';
  }

  @override
  String get launchBody =>
      'For the launch, every reader who asks gets the Pro plan free until 1 January 2027, to try everything: mistake detection, hearing your own voice on a tapped word, your saved mistakes and their statistics, memorization plans and statistics.';

  @override
  String get launchHow =>
      'Ask for it on our website, talqin.app/free, with the same Google account you use in the app, then come back here.';

  @override
  String get launchAsk => 'Ask for it';

  @override
  String get launchCardTitle => 'Pro free until 2027';

  @override
  String get launchCardBody =>
      'Ask for it on talqin.app/free with the same Google account, then tap Refresh here.';

  @override
  String get launchYours => 'Free for the launch';

  @override
  String get subPayFrom =>
      'Payments start in 2027, God willing. They pay for the servers and the project\'s continued development.';

  @override
  String get offFullLaunch =>
      'Talqin is free during the launch, and many readers are checking now: the server is full. Following goes on; try again in a few minutes.';

  @override
  String get offBusyLaunch =>
      'Talqin is free during the launch, and the waiting line is long now. Following goes on; try again in a little while.';

  @override
  String lineQueueLaunch(int position, String wait) {
    return 'Talqin is free during the launch and many readers are checking: you are number $position in line, about $wait. Following goes on; what you recite is checked when your turn comes.';
  }

  @override
  String get appShortName => 'Talqin';

  @override
  String get next => 'Continue';

  @override
  String get introBody =>
      'It follows you as you recite, finds your mistakes after each pause, and helps you keep your wird and your memorization.';

  @override
  String get introFollow => 'Follows you';

  @override
  String get introMistakes => 'Finds mistakes';

  @override
  String get introWird => 'Wird and memorization';

  @override
  String get demoFollowPrompt => 'Tap the microphone and recite this ayah:';

  @override
  String get demoFollowReady => 'One moment, getting ready to listen…';

  @override
  String get demoFollowDone =>
      'Well done! That is how Talqin follows you through the whole Mushaf.';

  @override
  String get demoFollowTitle => 'Talqin follows your recitation';

  @override
  String get demoFollowBody =>
      'Recite from memory or from the Mushaf, and Talqin follows you word by word. Try it now!';

  @override
  String get demoCantRecite => 'I can\'t recite aloud right now';

  @override
  String get demoChecking => 'Checking your recitation';

  @override
  String get demoExample => 'An example of mistake detection';

  @override
  String get demoWritten => 'Written';

  @override
  String get demoSaid => 'You said';

  @override
  String get demoMistakesTitle => 'Your mistakes, after each pause';

  @override
  String get demoMistakesBody =>
      'Recite an ayah or a passage: when you pause, Talqin checks what you said, then colours the words you got wrong: a changed letter or vowel, a word left out or added. Mistake detection comes with the plans.';

  @override
  String get demoTajweedSoon =>
      'Tajweed mistakes (how the letters are pronounced) are not detected yet; we are working on it.';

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
      'A daily wird with a reminder, memorization plans that bring your reviews back on time, and statistics and streaks that keep you going.';

  @override
  String get demoWirdNote =>
      'Everything you recite counts in your statistics by itself.';

  @override
  String get signUpTitle => 'Create your free account';

  @override
  String get signUpBody =>
      'Your account keeps your wird, your plans, your statistics and your progress, on all your devices.';

  @override
  String get signUpWithout => 'Continue without an account';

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
      'Choose the text size that is easy on your eyes while you recite.';

  @override
  String get mushafStart => 'Start now';

  @override
  String get mushafWarsh => 'Warsh from Nafi\'';

  @override
  String get mushafFont => 'In the King Fahd Complex\'s Warsh Mushaf font';

  @override
  String mushafPages(int pages) {
    return '$pages pages';
  }

  @override
  String get settingAskNew => 'Ask before a new recitation';

  @override
  String get settingAskNewHelp =>
      'Before a new recitation clears the last one\'s result';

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
  String get settingRemindSignIn => 'Sign in to set your wird reminder';

  @override
  String get sectionDownloads => 'Downloads';

  @override
  String get settingAudio => 'Reciters\' audio on your phone';

  @override
  String settingAudioSize(String size) {
    return '$size MB';
  }

  @override
  String get settingAudioHelp =>
      'The ayahs you hear are kept to play without internet';

  @override
  String get settingAudioClear => 'Delete';

  @override
  String get settingAudioClearTitle => 'Delete the reciters\' audio?';

  @override
  String get settingAudioClearBody =>
      'The ayahs kept on your phone are deleted; each is downloaded again when you listen to it.';

  @override
  String get sectionPrivacy => 'Privacy';

  @override
  String get giftTitle => 'A launch gift for you';

  @override
  String get giftBody =>
      'For Talqin\'s launch, the Pro plan is free for every reader who asks for it, to try everything.';

  @override
  String giftUntil(String date) {
    return 'Free until $date';
  }

  @override
  String get giftFree => 'Free';

  @override
  String get giftMistakes => 'Mistake detection';

  @override
  String get giftVoice => 'Hearing your own voice on a tapped word';

  @override
  String get giftSaved => 'Your saved mistakes and their statistics';

  @override
  String get giftPlans => 'Memorization plans and statistics';

  @override
  String get giftFrom => 'With our best wishes, the Talqin team';

  @override
  String get giftAsk => 'Ask for it on talqin.app/free';

  @override
  String get giftSameAccount =>
      'With the same Google account you use in the app, then come back here.';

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
  String get aboutWhy2 =>
      'So we started where the need was, to help fill this gap.';

  @override
  String get aboutSupportTitle => 'Support Talqin';

  @override
  String get aboutSupport1 =>
      'Following your recitation in the Mushaf is free for everyone. The plans (memorization plans, statistics and mistake checking) are there to support the project and its team: to pay for the servers and keep developing Talqin.';

  @override
  String get aboutSupport2 =>
      'A subscription is not a price for reciting the Quran; it helps this work go on and benefit others. We ask Allah to give you a share in its reward.';

  @override
  String get aboutSharingTitle => 'Your recitations and open data';

  @override
  String get aboutSharing =>
      'If you wish, share your recitations with us: they are used to train and improve the model, and the more voices and ages it learns from, the more accurate it becomes.';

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
  String get shareIsOn => 'On: thank you';

  @override
  String get shareIsOff => 'Off';

  @override
  String get shareWhy =>
      'Your recitations help Talqin\'s model hear every voice and follow it more accurately, and help us improve it for every reader, so that the benefit reaches everyone.';

  @override
  String get shareOffTitle => 'Stop sharing your recitations?';

  @override
  String get shareOffBody =>
      'Your recitations help Talqin\'s model improve and help us develop it for every reader, so that the benefit reaches everyone. What you shared before stays until you ask for it to be deleted.';

  @override
  String get shareKeep => 'Keep sharing';

  @override
  String get shareStop => 'Stop';

  @override
  String get shareThanks => 'Thank you! Your recitations help Talqin improve.';

  @override
  String get demoHideTitle => 'Recite from memory';

  @override
  String get demoHideBody =>
      'Hide the text with the “Hide” button and recite from memory: each word shows as you say it, so you know where you are without seeing what comes next.';

  @override
  String get mushafMaarifah => 'Dar Al-Maarifah tajweed Mushaf';

  @override
  String get mushafMaarifahHelp =>
      'Its scanned pages with the tajweed colours, in Warsh. Each page is downloaded when you read it.';

  @override
  String get mushafDownload => 'The Mushaf on your phone';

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
  String get readingSideways => 'With the phone on its side';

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
  String get turnSideways => 'Turn the screen sideways';

  @override
  String get turnUpright => 'Turn the screen upright';

  @override
  String get readingImages => 'Dar Al-Maarifah Mushaf';

  @override
  String get readingImagesHelp =>
      'The Mushaf\'s pages, with the tajweed colours';

  @override
  String get readingText => 'King Fahd Complex text';

  @override
  String get readingTextHelp => 'Quran text';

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
  String get signInGithub => 'Continue with GitHub';

  @override
  String get signInOtherWay =>
      'This email already has a Talqin account another way (Google, GitHub, or email and password): sign in with that.';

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
      'Each lesson comes back for review after a day, then after 3, 7, 14 and 30 days, until it is firm in your memory.';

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
  String planPracticeNow(int listens, int ayahRepeats, int repeats) {
    return 'Listen $listens · each ayah ×$ayahRepeats · Repeat $repeats';
  }

  @override
  String get lessonRemind => 'Remind me of my lessons';

  @override
  String lessonRemindHelp(String time) {
    return 'We remind you of your lessons every day at $time';
  }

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
      'To see reminders on the lock screen, allow it in the phone\'s settings';

  @override
  String get openBatterySettings => 'Battery settings';

  @override
  String get settingLessonRemindHelp =>
      'A daily reminder of your memorization lessons';

  @override
  String get planAyahRepeats => 'Each ayah said, while listening';

  @override
  String get wirdPickShort => 'Choose one';

  @override
  String get streakGuestShort => 'Recite every day';

  @override
  String streakShort(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
      zero: 'Start today',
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
  String get tafsirTitle => 'Tafsir';

  @override
  String get tafsirInApp => 'in the app';

  @override
  String get tafsirOffline =>
      'This tafsir downloads the first time you read it, and that could not be done now.';

  @override
  String get tafsirUseMuyassar => 'Read al-Muyassar (no internet needed)';

  @override
  String get tafsirNotes => 'Notes';

  @override
  String get tafsirSource =>
      'Source: Tafsir Center for Quranic Studies (tafsir.net)';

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
  String get emailSignInHelp =>
      'Sign in with the email and password of your Talqin account.';

  @override
  String get emailSignUpHelp =>
      'We\'ll send a link to your email to confirm it\'s yours; then your account is ready.';

  @override
  String get emailResetHelp =>
      'Write your account\'s email: we\'ll send it a link to choose a new password.';

  @override
  String get emailName => 'Your name';

  @override
  String get emailNameRequired => 'Write your name.';

  @override
  String get emailAddress => 'Email';

  @override
  String get emailProviders =>
      'From a known provider: Gmail, Outlook, Hotmail, Yahoo, iCloud… Temporary addresses are not accepted.';

  @override
  String get emailBadFormat => 'This email address is not valid.';

  @override
  String get emailBadProvider =>
      'Addresses from this provider are not accepted. Use Gmail, Outlook, Hotmail, Yahoo, iCloud or another known provider.';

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
    return 'We sent a link to $email. Open it to confirm this email is yours, then come back here.';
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
}
