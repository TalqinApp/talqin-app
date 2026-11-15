import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
  ];

  /// No description provided for @appName.
  ///
  /// In ar, this message translates to:
  /// **'Talqin - تلقين'**
  String get appName;

  /// The home screen's big line
  ///
  /// In ar, this message translates to:
  /// **'اتلُ، وتلقين يتابعك كلمةً كلمة'**
  String get homeHeadline;

  /// No description provided for @homeChoose.
  ///
  /// In ar, this message translates to:
  /// **'ماذا تريد أن تفعل؟'**
  String get homeChoose;

  /// No description provided for @continueTitle.
  ///
  /// In ar, this message translates to:
  /// **'تابع من حيث توقفت'**
  String get continueTitle;

  /// No description provided for @startFatiha.
  ///
  /// In ar, this message translates to:
  /// **'ابدأ من سورة الفاتحة'**
  String get startFatiha;

  /// No description provided for @continueAction.
  ///
  /// In ar, this message translates to:
  /// **'تابع'**
  String get continueAction;

  /// No description provided for @tileSurahTitle.
  ///
  /// In ar, this message translates to:
  /// **'سورة أو صفحة'**
  String get tileSurahTitle;

  /// No description provided for @tileSurahHelp.
  ///
  /// In ar, this message translates to:
  /// **'اختر من أين تبدأ'**
  String get tileSurahHelp;

  /// No description provided for @tileFindHelp.
  ///
  /// In ar, this message translates to:
  /// **'اتلُ آيةً ونجد موضعها'**
  String get tileFindHelp;

  /// No description provided for @tileMistakesHelp.
  ///
  /// In ar, this message translates to:
  /// **'يكشف أخطاءك في التلاوة'**
  String get tileMistakesHelp;

  /// No description provided for @comingSoon.
  ///
  /// In ar, this message translates to:
  /// **'قريبًا'**
  String get comingSoon;

  /// No description provided for @mistakesSoonTitle.
  ///
  /// In ar, this message translates to:
  /// **'كشف الأخطاء غير متاح الآن'**
  String get mistakesSoonTitle;

  /// No description provided for @mistakesSoonBody.
  ///
  /// In ar, this message translates to:
  /// **'خادم كشف الأخطاء لا يجيب الآن. تابع تلاوتك بالتتبّع، وحاول بعد قليل.'**
  String get mistakesSoonBody;

  /// No description provided for @modeMemorizeTitle.
  ///
  /// In ar, this message translates to:
  /// **'كشف الأخطاء'**
  String get modeMemorizeTitle;

  /// No description provided for @modeMemorizeShort.
  ///
  /// In ar, this message translates to:
  /// **'التسميع'**
  String get modeMemorizeShort;

  /// No description provided for @modeMemorizeHelp.
  ///
  /// In ar, this message translates to:
  /// **'اتلُ من حفظك أو من المصحف: يتبعك النص كلمةً كلمة، وتُلوَّن كل كلمة فيها خطأ.'**
  String get modeMemorizeHelp;

  /// No description provided for @modeMemorizeNote.
  ///
  /// In ar, this message translates to:
  /// **'يكشف الأخطاء في الحروف والتشكيل، والكلمات المتروكة والزائدة.'**
  String get modeMemorizeNote;

  /// No description provided for @modeFollowTitle.
  ///
  /// In ar, this message translates to:
  /// **'تتبّع التلاوة'**
  String get modeFollowTitle;

  /// No description provided for @modeFollowShort.
  ///
  /// In ar, this message translates to:
  /// **'تتبّع'**
  String get modeFollowShort;

  /// No description provided for @modeFollowHelp.
  ///
  /// In ar, this message translates to:
  /// **'اتلُ من حفظك أو من المصحف: يتبعك النص كلمةً كلمة.'**
  String get modeFollowHelp;

  /// No description provided for @modeFollowNote.
  ///
  /// In ar, this message translates to:
  /// **'تتبّع فقط، دون كشف الأخطاء.'**
  String get modeFollowNote;

  /// No description provided for @modeFindTitle.
  ///
  /// In ar, this message translates to:
  /// **'ابحث عن آية'**
  String get modeFindTitle;

  /// No description provided for @modeFindShort.
  ///
  /// In ar, this message translates to:
  /// **'ابحث'**
  String get modeFindShort;

  /// No description provided for @modeFindHelp.
  ///
  /// In ar, this message translates to:
  /// **'اتلُ آيةً أو بضع كلمات، فتظهر كل المواضع التي فيها، ثم اضغط على ما تريد منها.'**
  String get modeFindHelp;

  /// No description provided for @disclaimer.
  ///
  /// In ar, this message translates to:
  /// **'هذا التطبيق يعمل بالذكاء الاصطناعي وما زال في إصداراته الأولى وقد يخطئ، وهو للإعانة فقط ولا يجب الاعتماد عليه 100% أو تقديمه بديلاً عن معلّم متقن ومجاز.'**
  String get disclaimer;

  /// No description provided for @disclaimerTapWord.
  ///
  /// In ar, this message translates to:
  /// **'اضغط على الكلمة واستمع إلى تلاوتك لتتأكّد بنفسك.'**
  String get disclaimerTapWord;

  /// No description provided for @deviceReady.
  ///
  /// In ar, this message translates to:
  /// **'جاهز'**
  String get deviceReady;

  /// No description provided for @deviceLoading.
  ///
  /// In ar, this message translates to:
  /// **'جارٍ التجهيز {percent}%'**
  String deviceLoading(int percent);

  /// No description provided for @deviceChecking.
  ///
  /// In ar, this message translates to:
  /// **'جارٍ التجهيز…'**
  String get deviceChecking;

  /// No description provided for @deviceServer.
  ///
  /// In ar, this message translates to:
  /// **'التتبّع عبر الإنترنت'**
  String get deviceServer;

  /// No description provided for @deviceSlow.
  ///
  /// In ar, this message translates to:
  /// **'التتبّع عبر الإنترنت'**
  String get deviceSlow;

  /// No description provided for @deviceError.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر التجهيز'**
  String get deviceError;

  /// No description provided for @startTitle.
  ///
  /// In ar, this message translates to:
  /// **'من أين تبدأ؟'**
  String get startTitle;

  /// No description provided for @startAuto.
  ///
  /// In ar, this message translates to:
  /// **'تُحدَّد تلقائيًا من تلاوتك'**
  String get startAuto;

  /// No description provided for @startAutoHelp.
  ///
  /// In ar, this message translates to:
  /// **'ابدأ من أي موضع، وسيُعرف موضعك بعد بضع كلمات.'**
  String get startAutoHelp;

  /// No description provided for @searchSurah.
  ///
  /// In ar, this message translates to:
  /// **'ابحث عن سورة'**
  String get searchSurah;

  /// No description provided for @searchHint.
  ///
  /// In ar, this message translates to:
  /// **'اسم سورة أو رقم صفحة'**
  String get searchHint;

  /// No description provided for @goToPage.
  ///
  /// In ar, this message translates to:
  /// **'انتقل إلى الصفحة {page}'**
  String goToPage(int page);

  /// No description provided for @noSurahFound.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد سورة بهذا الاسم'**
  String get noSurahFound;

  /// No description provided for @ayahCount.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{آية واحدة} =2{آيتان} few{{count} آيات} other{{count} آية}}'**
  String ayahCount(int count);

  /// No description provided for @pageN.
  ///
  /// In ar, this message translates to:
  /// **'صفحة {page}'**
  String pageN(int page);

  /// No description provided for @juzN.
  ///
  /// In ar, this message translates to:
  /// **'الجزء {juz}'**
  String juzN(int juz);

  /// No description provided for @ayahN.
  ///
  /// In ar, this message translates to:
  /// **'الآية {ayah}'**
  String ayahN(int ayah);

  /// No description provided for @ayahRange.
  ///
  /// In ar, this message translates to:
  /// **'الآيات {from}–{to}'**
  String ayahRange(int from, int to);

  /// No description provided for @basmala.
  ///
  /// In ar, this message translates to:
  /// **'البسملة'**
  String get basmala;

  /// No description provided for @istiadha.
  ///
  /// In ar, this message translates to:
  /// **'الاستعاذة'**
  String get istiadha;

  /// No description provided for @surahName.
  ///
  /// In ar, this message translates to:
  /// **'سورة {name}'**
  String surahName(String name);

  /// No description provided for @startReciting.
  ///
  /// In ar, this message translates to:
  /// **'ابدأ التلاوة'**
  String get startReciting;

  /// No description provided for @stop.
  ///
  /// In ar, this message translates to:
  /// **'إيقاف'**
  String get stop;

  /// No description provided for @statusIdle.
  ///
  /// In ar, this message translates to:
  /// **'جاهز'**
  String get statusIdle;

  /// No description provided for @statusListening.
  ///
  /// In ar, this message translates to:
  /// **'يستمع…'**
  String get statusListening;

  /// No description provided for @statusFinishing.
  ///
  /// In ar, this message translates to:
  /// **'ينهي آخر مقطع…'**
  String get statusFinishing;

  /// No description provided for @statusConnecting.
  ///
  /// In ar, this message translates to:
  /// **'يتصل…'**
  String get statusConnecting;

  /// No description provided for @placeFound.
  ///
  /// In ar, this message translates to:
  /// **'تعرّفنا على الموضع'**
  String get placeFound;

  /// No description provided for @elsewhereAsk.
  ///
  /// In ar, this message translates to:
  /// **'تلاوتك الآن من {surah}، الآية {ayah}. أتنتقل إليها؟'**
  String elsewhereAsk(String surah, int ayah);

  /// No description provided for @goThere.
  ///
  /// In ar, this message translates to:
  /// **'انتقل'**
  String get goThere;

  /// No description provided for @stayHere.
  ///
  /// In ar, this message translates to:
  /// **'ابقَ هنا'**
  String get stayHere;

  /// No description provided for @placeGuess.
  ///
  /// In ar, this message translates to:
  /// **'الموضع المحتمل ({percent}%)، استمر في التلاوة…'**
  String placeGuess(int percent);

  /// No description provided for @notPlacedYet.
  ///
  /// In ar, this message translates to:
  /// **'لم يتحدد الموضع بعد، استمر في التلاوة…'**
  String get notPlacedYet;

  /// No description provided for @startToShowText.
  ///
  /// In ar, this message translates to:
  /// **'اضغط على الميكروفون وابدأ التلاوة، وسيظهر النص هنا.'**
  String get startToShowText;

  /// No description provided for @hideText.
  ///
  /// In ar, this message translates to:
  /// **'إخفاء النص'**
  String get hideText;

  /// No description provided for @hideTextHelp.
  ///
  /// In ar, this message translates to:
  /// **'تظهر كل كلمة عند تلاوتها'**
  String get hideTextHelp;

  /// No description provided for @textSize.
  ///
  /// In ar, this message translates to:
  /// **'حجم الخط'**
  String get textSize;

  /// No description provided for @countOk.
  ///
  /// In ar, this message translates to:
  /// **'صحيحة'**
  String get countOk;

  /// No description provided for @countTashkeel.
  ///
  /// In ar, this message translates to:
  /// **'تشكيل'**
  String get countTashkeel;

  /// No description provided for @countLetter.
  ///
  /// In ar, this message translates to:
  /// **'حرف'**
  String get countLetter;

  /// No description provided for @countMissing.
  ///
  /// In ar, this message translates to:
  /// **'متروكة'**
  String get countMissing;

  /// No description provided for @countUnsure.
  ///
  /// In ar, this message translates to:
  /// **'غير متأكد'**
  String get countUnsure;

  /// No description provided for @countExtra.
  ///
  /// In ar, this message translates to:
  /// **'زائدة'**
  String get countExtra;

  /// No description provided for @tapWordHint.
  ///
  /// In ar, this message translates to:
  /// **'اضغط على كلمة لتسمع تلاوتك لها، وعلى الملوّنة لترى الخطأ'**
  String get tapWordHint;

  /// No description provided for @followTapHint.
  ///
  /// In ar, this message translates to:
  /// **'اضغط مطوّلًا على كلمة لتستمع إلى آيتها أو تبدأ منها'**
  String get followTapHint;

  /// No description provided for @stopTitle.
  ///
  /// In ar, this message translates to:
  /// **'إيقاف التلاوة؟'**
  String get stopTitle;

  /// No description provided for @stopBody.
  ///
  /// In ar, this message translates to:
  /// **'سيتوقف تلقين عن متابعة تلاوتك.'**
  String get stopBody;

  /// No description provided for @keepReciting.
  ///
  /// In ar, this message translates to:
  /// **'متابعة التلاوة'**
  String get keepReciting;

  /// No description provided for @summaryTitle.
  ///
  /// In ar, this message translates to:
  /// **'نتيجة التسميع'**
  String get summaryTitle;

  /// No description provided for @summaryWords.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =0{لم تُسمع كلمات} =1{كلمة واحدة} =2{كلمتان} few{{count} كلمات} other{{count} كلمة}}'**
  String summaryWords(int count);

  /// No description provided for @summaryMistakes.
  ///
  /// In ar, this message translates to:
  /// **'ما يحتاج إلى مراجعة'**
  String get summaryMistakes;

  /// No description provided for @summaryNoMistakes.
  ///
  /// In ar, this message translates to:
  /// **'لم تُكشف أخطاء، أحسنت!'**
  String get summaryNoMistakes;

  /// No description provided for @summaryNothing.
  ///
  /// In ar, this message translates to:
  /// **'لم يُسمع شيء بعد.'**
  String get summaryNothing;

  /// No description provided for @newRecitation.
  ///
  /// In ar, this message translates to:
  /// **'تسميع جديد'**
  String get newRecitation;

  /// No description provided for @done.
  ///
  /// In ar, this message translates to:
  /// **'تم'**
  String get done;

  /// No description provided for @showResult.
  ///
  /// In ar, this message translates to:
  /// **'النتيجة'**
  String get showResult;

  /// No description provided for @verdictOk.
  ///
  /// In ar, this message translates to:
  /// **'صحيحة'**
  String get verdictOk;

  /// No description provided for @verdictTashkeel.
  ///
  /// In ar, this message translates to:
  /// **'خطأ في التشكيل'**
  String get verdictTashkeel;

  /// No description provided for @verdictLetter.
  ///
  /// In ar, this message translates to:
  /// **'خطأ في حرف'**
  String get verdictLetter;

  /// No description provided for @verdictMissing.
  ///
  /// In ar, this message translates to:
  /// **'كلمة متروكة'**
  String get verdictMissing;

  /// No description provided for @verdictUnsure.
  ///
  /// In ar, this message translates to:
  /// **'غير متأكد'**
  String get verdictUnsure;

  /// No description provided for @verdictExtra.
  ///
  /// In ar, this message translates to:
  /// **'كلمة زائدة'**
  String get verdictExtra;

  /// No description provided for @helpTashkeel.
  ///
  /// In ar, this message translates to:
  /// **'الحروف صحيحة، لكن حركةً أو شدّةً أو مدًّا طبيعيًّا جاء مختلفًا.'**
  String get helpTashkeel;

  /// No description provided for @helpLetter.
  ///
  /// In ar, this message translates to:
  /// **'سُمع حرفٌ مختلف، أو نقص حرف، أو زاد.'**
  String get helpLetter;

  /// No description provided for @helpMissing.
  ///
  /// In ar, this message translates to:
  /// **'لم تُسمع هذه الكلمة في تلاوتك.'**
  String get helpMissing;

  /// No description provided for @helpExtra.
  ///
  /// In ar, this message translates to:
  /// **'سُمع كلامٌ ليس في الآية بين كلمتين.'**
  String get helpExtra;

  /// No description provided for @modelUnsure.
  ///
  /// In ar, this message translates to:
  /// **'النموذج غير متأكد'**
  String get modelUnsure;

  /// No description provided for @expected.
  ///
  /// In ar, this message translates to:
  /// **'الصحيح'**
  String get expected;

  /// No description provided for @heardFromYou.
  ///
  /// In ar, this message translates to:
  /// **'ما سُمع منك'**
  String get heardFromYou;

  /// No description provided for @correctWays.
  ///
  /// In ar, this message translates to:
  /// **'القراءات الصحيحة لهذه الكلمة'**
  String get correctWays;

  /// No description provided for @confidence.
  ///
  /// In ar, this message translates to:
  /// **'ثقة النموذج: {percent}%'**
  String confidence(String percent);

  /// No description provided for @playWord.
  ///
  /// In ar, this message translates to:
  /// **'تلاوتك لهذه الكلمة'**
  String get playWord;

  /// No description provided for @playPhrase.
  ///
  /// In ar, this message translates to:
  /// **'المقطع كاملًا'**
  String get playPhrase;

  /// No description provided for @pause.
  ///
  /// In ar, this message translates to:
  /// **'إيقاف مؤقت'**
  String get pause;

  /// No description provided for @resume.
  ///
  /// In ar, this message translates to:
  /// **'متابعة'**
  String get resume;

  /// No description provided for @findPrompt.
  ///
  /// In ar, this message translates to:
  /// **'اضغط على الميكروفون ثم اتلُ آيةً أو بضع كلمات.'**
  String get findPrompt;

  /// No description provided for @findListening.
  ///
  /// In ar, this message translates to:
  /// **'اتلُ بضع كلمات…'**
  String get findListening;

  /// No description provided for @findPlaces.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{موضع واحد: اضغط عليه لتفتحه} =2{موضعان: اضغط على ما تريد} few{{count} مواضع: اضغط على ما تريد} many{{count} موضعًا: اضغط على ما تريد} other{{count} موضع: اضغط على ما تريد}}'**
  String findPlaces(int count);

  /// No description provided for @findNone.
  ///
  /// In ar, this message translates to:
  /// **'لم يتبيّن ما قرأت. اضغط على الميكروفون واتلُ كلمات أكثر.'**
  String get findNone;

  /// No description provided for @findUnsure.
  ///
  /// In ar, this message translates to:
  /// **'إن لم يكن هذا ما قرأت، اضغط على الميكروفون وأعد التلاوة بكلمات أكثر.'**
  String get findUnsure;

  /// No description provided for @errorConnect.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر الاتصال بالخادم. تأكّد من اتصالك بالإنترنت ومن عنوان الخادم في الإعدادات.'**
  String get errorConnect;

  /// No description provided for @errorServer.
  ///
  /// In ar, this message translates to:
  /// **'خطأ في الخادم: {message}'**
  String errorServer(String message);

  /// No description provided for @errorMic.
  ///
  /// In ar, this message translates to:
  /// **'يحتاج تلقين إلى إذن الميكروفون ليستمع إلى تلاوتك.'**
  String get errorMic;

  /// No description provided for @errorMicBusy.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر تشغيل الميكروفون.'**
  String get errorMicBusy;

  /// No description provided for @errorFirstLoad.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر تحميل نص المصحف. يحتاج التطبيق إلى الاتصال بالخادم في أول تشغيل.'**
  String get errorFirstLoad;

  /// No description provided for @retry.
  ///
  /// In ar, this message translates to:
  /// **'إعادة المحاولة'**
  String get retry;

  /// No description provided for @openSettings.
  ///
  /// In ar, this message translates to:
  /// **'الإعدادات'**
  String get openSettings;

  /// No description provided for @settingsTitle.
  ///
  /// In ar, this message translates to:
  /// **'الإعدادات'**
  String get settingsTitle;

  /// No description provided for @sectionAppearance.
  ///
  /// In ar, this message translates to:
  /// **'المظهر'**
  String get sectionAppearance;

  /// No description provided for @language.
  ///
  /// In ar, this message translates to:
  /// **'اللغة'**
  String get language;

  /// No description provided for @theme.
  ///
  /// In ar, this message translates to:
  /// **'السمة'**
  String get theme;

  /// No description provided for @themeSystem.
  ///
  /// In ar, this message translates to:
  /// **'تلقائي'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In ar, this message translates to:
  /// **'فاتح'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In ar, this message translates to:
  /// **'داكن'**
  String get themeDark;

  /// No description provided for @quranTextSize.
  ///
  /// In ar, this message translates to:
  /// **'حجم خط المصحف'**
  String get quranTextSize;

  /// No description provided for @sectionReciting.
  ///
  /// In ar, this message translates to:
  /// **'التلاوة'**
  String get sectionReciting;

  /// No description provided for @haptics.
  ///
  /// In ar, this message translates to:
  /// **'الاهتزاز'**
  String get haptics;

  /// No description provided for @hapticsHelp.
  ///
  /// In ar, this message translates to:
  /// **'عند البدء والإيقاف ومعرفة الموضع'**
  String get hapticsHelp;

  /// No description provided for @sectionDevice.
  ///
  /// In ar, this message translates to:
  /// **'التتبّع'**
  String get sectionDevice;

  /// No description provided for @deviceSwitch.
  ///
  /// In ar, this message translates to:
  /// **'تتبّع التلاوة'**
  String get deviceSwitch;

  /// No description provided for @deviceSwitchHelp.
  ///
  /// In ar, this message translates to:
  /// **'يتابع تلقين تلاوتك كلمة بكلمة.'**
  String get deviceSwitchHelp;

  /// No description provided for @deviceSpeed.
  ///
  /// In ar, this message translates to:
  /// **'جاهز · الأداء {score}'**
  String deviceSpeed(String score);

  /// No description provided for @sectionServer.
  ///
  /// In ar, this message translates to:
  /// **'الخادم'**
  String get sectionServer;

  /// No description provided for @serverAddress.
  ///
  /// In ar, this message translates to:
  /// **'عنوان الخادم'**
  String get serverAddress;

  /// No description provided for @serverAddressHelp.
  ///
  /// In ar, this message translates to:
  /// **'عنوان واجهة تلقين، مثل http://192.168.1.10:8000'**
  String get serverAddressHelp;

  /// No description provided for @testConnection.
  ///
  /// In ar, this message translates to:
  /// **'اختبار الاتصال'**
  String get testConnection;

  /// No description provided for @connectionOk.
  ///
  /// In ar, this message translates to:
  /// **'متصل: {name}'**
  String connectionOk(String name);

  /// No description provided for @connectionFailed.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر الاتصال'**
  String get connectionFailed;

  /// No description provided for @save.
  ///
  /// In ar, this message translates to:
  /// **'حفظ'**
  String get save;

  /// No description provided for @cancel.
  ///
  /// In ar, this message translates to:
  /// **'إلغاء'**
  String get cancel;

  /// No description provided for @close.
  ///
  /// In ar, this message translates to:
  /// **'إغلاق'**
  String get close;

  /// No description provided for @riwayah.
  ///
  /// In ar, this message translates to:
  /// **'الرواية'**
  String get riwayah;

  /// No description provided for @sectionAbout.
  ///
  /// In ar, this message translates to:
  /// **'عن التطبيق'**
  String get sectionAbout;

  /// No description provided for @versionN.
  ///
  /// In ar, this message translates to:
  /// **'الإصدار {version}'**
  String versionN(String version);

  /// No description provided for @aboutSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'الإصدار، الرواية، التراخيص'**
  String get aboutSubtitle;

  /// No description provided for @licenses.
  ///
  /// In ar, this message translates to:
  /// **'التراخيص'**
  String get licenses;

  /// No description provided for @licensesHelp.
  ///
  /// In ar, this message translates to:
  /// **'الخطوط والرسم والبرمجيات مفتوحة المصدر التي يستعملها تلقين'**
  String get licensesHelp;

  /// No description provided for @countsTitle.
  ///
  /// In ar, this message translates to:
  /// **'ما سُمع حتى الآن'**
  String get countsTitle;

  /// No description provided for @welcomeTitle.
  ///
  /// In ar, this message translates to:
  /// **'أهلًا بك في تلقين'**
  String get welcomeTitle;

  /// No description provided for @setupChecking.
  ///
  /// In ar, this message translates to:
  /// **'يتصل بالخادم…'**
  String get setupChecking;

  /// No description provided for @setupServerOk.
  ///
  /// In ar, this message translates to:
  /// **'متصل بالخادم'**
  String get setupServerOk;

  /// No description provided for @setupServerFailed.
  ///
  /// In ar, this message translates to:
  /// **'الخادم غير متاح، فيعمل التتبّع والبحث دونه. أما التسميع وكشف الأخطاء فيحتاج إلى الخادم: أدخل عنوانه إن كان لديك.'**
  String get setupServerFailed;

  /// No description provided for @setupStart.
  ///
  /// In ar, this message translates to:
  /// **'ابدأ'**
  String get setupStart;

  /// No description provided for @setupStartsMemorize.
  ///
  /// In ar, this message translates to:
  /// **'ستبدأ بسورة الفاتحة في التسميع وكشف الأخطاء.'**
  String get setupStartsMemorize;

  /// No description provided for @setupStartsFollow.
  ///
  /// In ar, this message translates to:
  /// **'ستبدأ بسورة الفاتحة في تتبّع التلاوة، فكشف الأخطاء يحتاج إلى الخادم.'**
  String get setupStartsFollow;

  /// No description provided for @errorNeedsServer.
  ///
  /// In ar, this message translates to:
  /// **'التسميع وكشف الأخطاء يحتاج إلى الخادم، وتعذّر الوصول إليه. أما تتبّع التلاوة فيعمل دونه.'**
  String get errorNeedsServer;

  /// No description provided for @followInstead.
  ///
  /// In ar, this message translates to:
  /// **'تتبّع التلاوة'**
  String get followInstead;

  /// No description provided for @errorEarLoading.
  ///
  /// In ar, this message translates to:
  /// **'يُجهَّز التتبّع ({percent}%). ابدأ بعد قليل.'**
  String errorEarLoading(int percent);

  /// No description provided for @errorEarFailed.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر تجهيز التتبّع. تأكّد من اتصالك بالإنترنت ثم اضغط على الميكروفون مرة أخرى.'**
  String get errorEarFailed;

  /// No description provided for @errorEarSlow.
  ///
  /// In ar, this message translates to:
  /// **'يحتاج التتبّع الآن إلى الإنترنت، وتعذّر الوصول إليه. تأكّد من اتصالك ثم حاول مرة أخرى.'**
  String get errorEarSlow;

  /// No description provided for @statusLoadingModel.
  ///
  /// In ar, this message translates to:
  /// **'جارٍ التجهيز…'**
  String get statusLoadingModel;

  /// No description provided for @loadingModelHint.
  ///
  /// In ar, this message translates to:
  /// **'يُجهَّز التتبّع عند فتح تلقين: ثوانٍ قليلة، ثم يبدأ الاستماع.'**
  String get loadingModelHint;

  /// No description provided for @homeTitle.
  ///
  /// In ar, this message translates to:
  /// **'الرئيسية'**
  String get homeTitle;

  /// No description provided for @backToQuran.
  ///
  /// In ar, this message translates to:
  /// **'العودة إلى المصحف'**
  String get backToQuran;

  /// No description provided for @optionMistakes.
  ///
  /// In ar, this message translates to:
  /// **'الأخطاء'**
  String get optionMistakes;

  /// No description provided for @optionHide.
  ///
  /// In ar, this message translates to:
  /// **'إخفاء'**
  String get optionHide;

  /// No description provided for @mistakesOnHint.
  ///
  /// In ar, this message translates to:
  /// **'كشف الأخطاء مفعّل'**
  String get mistakesOnHint;

  /// No description provided for @mistakesOffHint.
  ///
  /// In ar, this message translates to:
  /// **'كشف الأخطاء متوقف: تتبّع فقط'**
  String get mistakesOffHint;

  /// No description provided for @memorizeTapHint.
  ///
  /// In ar, this message translates to:
  /// **'اضغط على الميكروفون وتسمّع من حفظك'**
  String get memorizeTapHint;

  /// No description provided for @peekHint.
  ///
  /// In ar, this message translates to:
  /// **'اضغط على كلمة مخفية لتراها'**
  String get peekHint;

  /// No description provided for @sectionAccount.
  ///
  /// In ar, this message translates to:
  /// **'الحساب'**
  String get sectionAccount;

  /// No description provided for @accountTitle.
  ///
  /// In ar, this message translates to:
  /// **'حسابك'**
  String get accountTitle;

  /// No description provided for @accountKeepTitle.
  ///
  /// In ar, this message translates to:
  /// **'احفظ تقدّمك'**
  String get accountKeepTitle;

  /// No description provided for @accountWhy.
  ///
  /// In ar, this message translates to:
  /// **'كل ما في تلقين يعمل دون حساب. أما الحساب فيحفظ تقدّمك.'**
  String get accountWhy;

  /// No description provided for @signIn.
  ///
  /// In ar, this message translates to:
  /// **'سجّل الدخول'**
  String get signIn;

  /// No description provided for @signInHelp.
  ///
  /// In ar, this message translates to:
  /// **'ليُحفظ تقدّمك: خطط الحفظ، والورد، والإحصاءات'**
  String get signInHelp;

  /// No description provided for @signInGoogle.
  ///
  /// In ar, this message translates to:
  /// **'المتابعة باستخدام Google'**
  String get signInGoogle;

  /// No description provided for @signingIn.
  ///
  /// In ar, this message translates to:
  /// **'يُسجَّل الدخول…'**
  String get signingIn;

  /// No description provided for @signInFailed.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر تسجيل الدخول. تأكّد من اتصالك بالإنترنت ثم حاول مرة أخرى.'**
  String get signInFailed;

  /// No description provided for @signInUnavailable.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل الدخول غير متاح بعدُ في هذه النسخة.'**
  String get signInUnavailable;

  /// No description provided for @accountSignedInWith.
  ///
  /// In ar, this message translates to:
  /// **'مسجّل الدخول بحساب Google'**
  String get accountSignedInWith;

  /// No description provided for @signOut.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل الخروج'**
  String get signOut;

  /// No description provided for @deleteAccount.
  ///
  /// In ar, this message translates to:
  /// **'حذف الحساب'**
  String get deleteAccount;

  /// No description provided for @deleteAccountHelp.
  ///
  /// In ar, this message translates to:
  /// **'يُحذف حسابك وكل ما حُفظ فيه نهائيًا.'**
  String get deleteAccountHelp;

  /// No description provided for @deleteAccountTitle.
  ///
  /// In ar, this message translates to:
  /// **'حذف حسابك؟'**
  String get deleteAccountTitle;

  /// No description provided for @deleteAccountBody.
  ///
  /// In ar, this message translates to:
  /// **'يُحذف حسابك وكل ما حُفظ فيه نهائيًا، ولا يمكن التراجع عن ذلك. قد يطلب منك Google اختيار حسابك مرة أخرى للتأكيد.'**
  String get deleteAccountBody;

  /// No description provided for @deleteAction.
  ///
  /// In ar, this message translates to:
  /// **'احذف'**
  String get deleteAction;

  /// No description provided for @accountDeleted.
  ///
  /// In ar, this message translates to:
  /// **'حُذف حسابك.'**
  String get accountDeleted;

  /// No description provided for @deleteFailed.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر حذف الحساب. تأكّد من اتصالك بالإنترنت ثم حاول مرة أخرى.'**
  String get deleteFailed;

  /// No description provided for @privacyPolicy.
  ///
  /// In ar, this message translates to:
  /// **'سياسة الخصوصية'**
  String get privacyPolicy;

  /// No description provided for @privacyHelp.
  ///
  /// In ar, this message translates to:
  /// **'ما يجمعه تلقين وما يفعل به، على موقعه'**
  String get privacyHelp;

  /// No description provided for @statsTitle.
  ///
  /// In ar, this message translates to:
  /// **'إحصاءاتك'**
  String get statsTitle;

  /// No description provided for @statsSignIn.
  ///
  /// In ar, this message translates to:
  /// **'سجّل الدخول لتُحسب تلاوتك: الوقت والآيات وأيام مواظبتك.'**
  String get statsSignIn;

  /// No description provided for @streakCaption.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{يوم على التوالي} =2{يومان على التوالي} few{أيام على التوالي} many{يومًا على التوالي} other{يوم على التوالي}}'**
  String streakCaption(int count);

  /// No description provided for @streakDays.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =0{ابدأ سلسلتك اليوم} =1{يوم واحد على التوالي} =2{يومان على التوالي} few{{count} أيام على التوالي} many{{count} يومًا على التوالي} other{{count} يوم على التوالي}}'**
  String streakDays(int count);

  /// No description provided for @streakBest.
  ///
  /// In ar, this message translates to:
  /// **'الأطول: {count}'**
  String streakBest(int count);

  /// No description provided for @streakDone.
  ///
  /// In ar, this message translates to:
  /// **'حُسب اليوم في سلسلتك'**
  String get streakDone;

  /// No description provided for @streakKeep.
  ///
  /// In ar, this message translates to:
  /// **'اتلُ آية كاملة اليوم لتبقى سلسلتك'**
  String get streakKeep;

  /// No description provided for @streakStart.
  ///
  /// In ar, this message translates to:
  /// **'اتلُ آية كاملة لتبدأ سلسلتك'**
  String get streakStart;

  /// No description provided for @statsToday.
  ///
  /// In ar, this message translates to:
  /// **'اليوم'**
  String get statsToday;

  /// No description provided for @statsTime.
  ///
  /// In ar, this message translates to:
  /// **'الوقت'**
  String get statsTime;

  /// No description provided for @statsAyahs.
  ///
  /// In ar, this message translates to:
  /// **'الآيات'**
  String get statsAyahs;

  /// No description provided for @statsWords.
  ///
  /// In ar, this message translates to:
  /// **'الكلمات'**
  String get statsWords;

  /// No description provided for @statsDays.
  ///
  /// In ar, this message translates to:
  /// **'أيام التلاوة'**
  String get statsDays;

  /// No description provided for @statsWeek.
  ///
  /// In ar, this message translates to:
  /// **'آخر 7 أيام'**
  String get statsWeek;

  /// No description provided for @statsWeekTotal.
  ///
  /// In ar, this message translates to:
  /// **'المجموع {time}'**
  String statsWeekTotal(String time);

  /// No description provided for @statsCalendar.
  ///
  /// In ar, this message translates to:
  /// **'أيام تلاوتك'**
  String get statsCalendar;

  /// No description provided for @statsLess.
  ///
  /// In ar, this message translates to:
  /// **'أقل'**
  String get statsLess;

  /// No description provided for @statsMore.
  ///
  /// In ar, this message translates to:
  /// **'أكثر'**
  String get statsMore;

  /// No description provided for @statsQuran.
  ///
  /// In ar, this message translates to:
  /// **'ما تلوته من القرآن'**
  String get statsQuran;

  /// No description provided for @statsCoverageWords.
  ///
  /// In ar, this message translates to:
  /// **'{words} من {total} كلمة'**
  String statsCoverageWords(String words, String total);

  /// No description provided for @statsJuzHelp.
  ///
  /// In ar, this message translates to:
  /// **'الأجزاء: يشتدّ لون الجزء كلما تلوت منه أكثر'**
  String get statsJuzHelp;

  /// No description provided for @statsJuzN.
  ///
  /// In ar, this message translates to:
  /// **'الجزء {juz}: {percent}% منه'**
  String statsJuzN(int juz, String percent);

  /// No description provided for @statsTotal.
  ///
  /// In ar, this message translates to:
  /// **'منذ أن بدأت'**
  String get statsTotal;

  /// No description provided for @durationM.
  ///
  /// In ar, this message translates to:
  /// **'{m} د'**
  String durationM(int m);

  /// No description provided for @durationHM.
  ///
  /// In ar, this message translates to:
  /// **'{h} س {m} د'**
  String durationHM(int h, int m);

  /// No description provided for @statsSignInShort.
  ///
  /// In ar, this message translates to:
  /// **'سجّل الدخول لتُحسب أيام تلاوتك'**
  String get statsSignInShort;

  /// No description provided for @wirdTitle.
  ///
  /// In ar, this message translates to:
  /// **'وردك اليومي'**
  String get wirdTitle;

  /// No description provided for @wirdPick.
  ///
  /// In ar, this message translates to:
  /// **'اختر وردك اليومي'**
  String get wirdPick;

  /// No description provided for @wirdPickHelp.
  ///
  /// In ar, this message translates to:
  /// **'دقائق أو صفحات أو آيات كل يوم، مع تذكير'**
  String get wirdPickHelp;

  /// No description provided for @wirdDoneToday.
  ///
  /// In ar, this message translates to:
  /// **'أتممت وردك اليوم'**
  String get wirdDoneToday;

  /// No description provided for @wirdContinue.
  ///
  /// In ar, this message translates to:
  /// **'تابع التلاوة'**
  String get wirdContinue;

  /// No description provided for @wirdGoal.
  ///
  /// In ar, this message translates to:
  /// **'هدفك كل يوم'**
  String get wirdGoal;

  /// No description provided for @statsPages.
  ///
  /// In ar, this message translates to:
  /// **'الصفحات'**
  String get statsPages;

  /// No description provided for @wirdMinutes.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{دقيقة واحدة} =2{دقيقتان} few{{count} دقائق} other{{count} دقيقة}}'**
  String wirdMinutes(int count);

  /// No description provided for @wirdPages.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{صفحة واحدة} =2{صفحتان} few{{count} صفحات} other{{count} صفحة}}'**
  String wirdPages(int count);

  /// No description provided for @wirdOfMinutes.
  ///
  /// In ar, this message translates to:
  /// **'{done} من {goal, plural, =1{دقيقة واحدة} =2{دقيقتين} few{{goal} دقائق} other{{goal} دقيقة}}'**
  String wirdOfMinutes(String done, int goal);

  /// No description provided for @wirdOfPages.
  ///
  /// In ar, this message translates to:
  /// **'{done} من {goal, plural, =1{صفحة واحدة} =2{صفحتين} few{{goal} صفحات} other{{goal} صفحة}}'**
  String wirdOfPages(String done, int goal);

  /// No description provided for @wirdOfAyahs.
  ///
  /// In ar, this message translates to:
  /// **'{done} من {goal, plural, =1{آية واحدة} =2{آيتين} few{{goal} آيات} other{{goal} آية}}'**
  String wirdOfAyahs(String done, int goal);

  /// No description provided for @wirdKhatma.
  ///
  /// In ar, this message translates to:
  /// **'{days, plural, =1{ختمة كل يوم} =2{ختمة كل يومين} few{ختمة كل {days} أيام تقريبًا} many{ختمة كل {days} يومًا تقريبًا} other{ختمة كل {days} يوم تقريبًا}}'**
  String wirdKhatma(int days);

  /// No description provided for @wirdRemind.
  ///
  /// In ar, this message translates to:
  /// **'ذكّرني بوردي'**
  String get wirdRemind;

  /// No description provided for @wirdRemindHelp.
  ///
  /// In ar, this message translates to:
  /// **'كل يوم في {time}، ما لم تُتمّه قبلها'**
  String wirdRemindHelp(String time);

  /// No description provided for @wirdRemindTime.
  ///
  /// In ar, this message translates to:
  /// **'وقت التذكير'**
  String get wirdRemindTime;

  /// No description provided for @wirdRemindDenied.
  ///
  /// In ar, this message translates to:
  /// **'لم يُسمح لتلقين بالإشعارات. اسمح له بها من إعدادات الهاتف لتصلك التذكيرات.'**
  String get wirdRemindDenied;

  /// No description provided for @wirdBattery.
  ///
  /// In ar, this message translates to:
  /// **'إن لم تصلك التذكيرات، اسمح لتلقين بالعمل في الخلفية من إعدادات البطارية في هاتفك.'**
  String get wirdBattery;

  /// No description provided for @wirdStop.
  ///
  /// In ar, this message translates to:
  /// **'إيقاف الورد'**
  String get wirdStop;

  /// No description provided for @wirdReminderBody.
  ///
  /// In ar, this message translates to:
  /// **'حان وقت وردك: {goal}. تابع من حيث توقفت.'**
  String wirdReminderBody(String goal);

  /// No description provided for @wirdChannel.
  ///
  /// In ar, this message translates to:
  /// **'تذكير الورد'**
  String get wirdChannel;

  /// No description provided for @homeSignInTitle.
  ///
  /// In ar, this message translates to:
  /// **'الحفظ والورد والإحصاءات'**
  String get homeSignInTitle;

  /// No description provided for @homeSignInHelp.
  ///
  /// In ar, this message translates to:
  /// **'سجّل الدخول لتبدأ خطة حفظ، وتختار وردك اليومي، وتُحسب تلاوتك'**
  String get homeSignInHelp;

  /// No description provided for @lessonAyah.
  ///
  /// In ar, this message translates to:
  /// **'{surah}: الآية {ayah}'**
  String lessonAyah(String surah, int ayah);

  /// No description provided for @lessonAyahs.
  ///
  /// In ar, this message translates to:
  /// **'{surah}: الآيات {from}–{to}'**
  String lessonAyahs(String surah, int from, int to);

  /// No description provided for @reviewTitle.
  ///
  /// In ar, this message translates to:
  /// **'مراجعة'**
  String get reviewTitle;

  /// No description provided for @reviewHint.
  ///
  /// In ar, this message translates to:
  /// **'سمّعها من حفظك'**
  String get reviewHint;

  /// No description provided for @planLesson.
  ///
  /// In ar, this message translates to:
  /// **'الدرس {n}'**
  String planLesson(int n);

  /// No description provided for @listenHint.
  ///
  /// In ar, this message translates to:
  /// **'استمع إلى {reciter} وتابع الآيات'**
  String listenHint(String reciter);

  /// No description provided for @repeatHint.
  ///
  /// In ar, this message translates to:
  /// **'اضغط على الميكروفون وردّد الآيات والنص ظاهر: كل مرة تبلغ فيها آخرها تُحسب'**
  String get repeatHint;

  /// No description provided for @reciteHint.
  ///
  /// In ar, this message translates to:
  /// **'سمّع من حفظك والنص مخفي: تظهر الكلمات كما تتلوها'**
  String get reciteHint;

  /// No description provided for @audioUnavailable.
  ///
  /// In ar, this message translates to:
  /// **'صوت القارئ غير متاح بعد. تخطَّ الاستماع، أو حاول لاحقًا.'**
  String get audioUnavailable;

  /// No description provided for @reviewDone.
  ///
  /// In ar, this message translates to:
  /// **'راجعت {title}'**
  String reviewDone(String title);

  /// No description provided for @lessonDone.
  ///
  /// In ar, this message translates to:
  /// **'حفظت {title}'**
  String lessonDone(String title);

  /// No description provided for @stepListen.
  ///
  /// In ar, this message translates to:
  /// **'استمع'**
  String get stepListen;

  /// No description provided for @stepRepeat.
  ///
  /// In ar, this message translates to:
  /// **'ردّد'**
  String get stepRepeat;

  /// No description provided for @stepRecite.
  ///
  /// In ar, this message translates to:
  /// **'سمّع'**
  String get stepRecite;

  /// No description provided for @skipSteps.
  ///
  /// In ar, this message translates to:
  /// **'تخطَّ إلى المرحلة التالية'**
  String get skipSteps;

  /// No description provided for @stepBack.
  ///
  /// In ar, this message translates to:
  /// **'المرحلة السابقة'**
  String get stepBack;

  /// No description provided for @countPass.
  ///
  /// In ar, this message translates to:
  /// **'احسب مرة'**
  String get countPass;

  /// No description provided for @peekCost.
  ///
  /// In ar, this message translates to:
  /// **'اضغط على كلمة لتراها، وتنقص بها نجمة'**
  String get peekCost;

  /// No description provided for @peekLimit.
  ///
  /// In ar, this message translates to:
  /// **'يمكنك إظهار {count} كلمات على الأكثر. راجع حفظك لهذه الآيات، ثم سمّعها من جديد.'**
  String peekLimit(int count);

  /// No description provided for @wellDone.
  ///
  /// In ar, this message translates to:
  /// **'أحسنت!'**
  String get wellDone;

  /// No description provided for @pointsN.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{نقطة واحدة} =2{نقطتان} few{{count} نقاط} other{{count} نقطة}}'**
  String pointsN(int count);

  /// No description provided for @badgeNew.
  ///
  /// In ar, this message translates to:
  /// **'وسام جديد'**
  String get badgeNew;

  /// No description provided for @badgesN.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =0{لا أوسمة بعد} =1{وسام واحد} =2{وسامان} few{{count} أوسمة} many{{count} وسامًا} other{{count} وسام}}'**
  String badgesN(int count);

  /// No description provided for @levelN.
  ///
  /// In ar, this message translates to:
  /// **'المستوى {n}'**
  String levelN(int n);

  /// No description provided for @levelLabel.
  ///
  /// In ar, this message translates to:
  /// **'المستوى'**
  String get levelLabel;

  /// No description provided for @levelNext.
  ///
  /// In ar, this message translates to:
  /// **'إلى المستوى التالي: {points}'**
  String levelNext(String points);

  /// No description provided for @pointsHow.
  ///
  /// In ar, this message translates to:
  /// **'نقطة لكل آية تتلوها كاملة، ونقاط لكل استماع وترديد، ولكل درس تحفظه ومراجعة تتمّها، وأكثر كلما زادت النجوم.'**
  String get pointsHow;

  /// No description provided for @achievementsTitle.
  ///
  /// In ar, this message translates to:
  /// **'إنجازاتك'**
  String get achievementsTitle;

  /// No description provided for @badgesTitle.
  ///
  /// In ar, this message translates to:
  /// **'الأوسمة'**
  String get badgesTitle;

  /// No description provided for @badgeEarned.
  ///
  /// In ar, this message translates to:
  /// **'نلته يوم {date}'**
  String badgeEarned(String date);

  /// No description provided for @badgeFirstLesson.
  ///
  /// In ar, this message translates to:
  /// **'أول درس'**
  String get badgeFirstLesson;

  /// No description provided for @badgeFirstLessonWhy.
  ///
  /// In ar, this message translates to:
  /// **'أتممت درسك الأول'**
  String get badgeFirstLessonWhy;

  /// No description provided for @badgeTenLessons.
  ///
  /// In ar, this message translates to:
  /// **'عشرة دروس'**
  String get badgeTenLessons;

  /// No description provided for @badgeTenLessonsWhy.
  ///
  /// In ar, this message translates to:
  /// **'أتممت عشرة دروس'**
  String get badgeTenLessonsWhy;

  /// No description provided for @badgeFirstSurah.
  ///
  /// In ar, this message translates to:
  /// **'سورة كاملة'**
  String get badgeFirstSurah;

  /// No description provided for @badgeFirstSurahWhy.
  ///
  /// In ar, this message translates to:
  /// **'حفظت سورة كاملة'**
  String get badgeFirstSurahWhy;

  /// No description provided for @badgeJuzAmma.
  ///
  /// In ar, this message translates to:
  /// **'جزء عمّ'**
  String get badgeJuzAmma;

  /// No description provided for @badgeJuzAmmaWhy.
  ///
  /// In ar, this message translates to:
  /// **'حفظت جزء عمّ كله'**
  String get badgeJuzAmmaWhy;

  /// No description provided for @badgeReviewer.
  ///
  /// In ar, this message translates to:
  /// **'مراجِع'**
  String get badgeReviewer;

  /// No description provided for @badgeReviewerWhy.
  ///
  /// In ar, this message translates to:
  /// **'أتممت عشر مراجعات'**
  String get badgeReviewerWhy;

  /// No description provided for @badgeChallenge.
  ///
  /// In ar, this message translates to:
  /// **'تحدٍّ'**
  String get badgeChallenge;

  /// No description provided for @badgeChallengeWhy.
  ///
  /// In ar, this message translates to:
  /// **'أتممت تحديًا في موعده'**
  String get badgeChallengeWhy;

  /// No description provided for @badgeStreak7.
  ///
  /// In ar, this message translates to:
  /// **'أسبوع'**
  String get badgeStreak7;

  /// No description provided for @badgeStreak7Why.
  ///
  /// In ar, this message translates to:
  /// **'تلوت سبعة أيام متتالية'**
  String get badgeStreak7Why;

  /// No description provided for @badgeStreak30.
  ///
  /// In ar, this message translates to:
  /// **'شهر'**
  String get badgeStreak30;

  /// No description provided for @badgeStreak30Why.
  ///
  /// In ar, this message translates to:
  /// **'تلوت ثلاثين يومًا متتالية'**
  String get badgeStreak30Why;

  /// No description provided for @badgePages100.
  ///
  /// In ar, this message translates to:
  /// **'مئة صفحة'**
  String get badgePages100;

  /// No description provided for @badgePages100Why.
  ///
  /// In ar, this message translates to:
  /// **'تلوت مئة صفحة'**
  String get badgePages100Why;

  /// No description provided for @badgeKhatma.
  ///
  /// In ar, this message translates to:
  /// **'ختمة'**
  String get badgeKhatma;

  /// No description provided for @badgeKhatmaWhy.
  ///
  /// In ar, this message translates to:
  /// **'تلوت القرآن كله'**
  String get badgeKhatmaWhy;

  /// No description provided for @plansTitle.
  ///
  /// In ar, this message translates to:
  /// **'خطط الحفظ'**
  String get plansTitle;

  /// No description provided for @plansYours.
  ///
  /// In ar, this message translates to:
  /// **'خططك'**
  String get plansYours;

  /// No description provided for @moreBelow.
  ///
  /// In ar, this message translates to:
  /// **'المزيد في الأسفل'**
  String get moreBelow;

  /// No description provided for @plansSignIn.
  ///
  /// In ar, this message translates to:
  /// **'سجّل الدخول لتبدأ خطة حفظ: تستمع إلى القارئ، وتردّد، ثم تسمّع غيبًا.'**
  String get plansSignIn;

  /// No description provided for @planStart.
  ///
  /// In ar, this message translates to:
  /// **'ابدأ خطة حفظ'**
  String get planStart;

  /// No description provided for @planStartHelp.
  ///
  /// In ar, this message translates to:
  /// **'استمع إلى القارئ، ثم ردّد، ثم سمّع غيبًا'**
  String get planStartHelp;

  /// No description provided for @planNew.
  ///
  /// In ar, this message translates to:
  /// **'خطة جديدة'**
  String get planNew;

  /// No description provided for @planDelete.
  ///
  /// In ar, this message translates to:
  /// **'حذف الخطة'**
  String get planDelete;

  /// No description provided for @planEdit.
  ///
  /// In ar, this message translates to:
  /// **'تعديل الخطة'**
  String get planEdit;

  /// No description provided for @planDeleteAsk.
  ///
  /// In ar, this message translates to:
  /// **'حذف هذه الخطة وتقدّمها؟'**
  String get planDeleteAsk;

  /// No description provided for @planLessonsOf.
  ///
  /// In ar, this message translates to:
  /// **'{done} من {total, plural, =1{درس واحد} =2{درسين} few{{total} دروس} many{{total} درسًا} other{{total} درس}}'**
  String planLessonsOf(int done, int total);

  /// No description provided for @planLate.
  ///
  /// In ar, this message translates to:
  /// **'فات موعدها'**
  String get planLate;

  /// No description provided for @planDaysLeft.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =0{اليوم آخر يوم} =1{بقي يوم واحد} =2{بقي يومان} few{بقي {count} أيام} many{بقي {count} يومًا} other{بقي {count} يوم}}'**
  String planDaysLeft(int count);

  /// No description provided for @planFinished.
  ///
  /// In ar, this message translates to:
  /// **'أتممت الخطة كلها'**
  String get planFinished;

  /// No description provided for @planTodayDone.
  ///
  /// In ar, this message translates to:
  /// **'أتممت درس اليوم'**
  String get planTodayDone;

  /// No description provided for @planContinue.
  ///
  /// In ar, this message translates to:
  /// **'تابع الدرس'**
  String get planContinue;

  /// No description provided for @planBegin.
  ///
  /// In ar, this message translates to:
  /// **'ابدأ الدرس'**
  String get planBegin;

  /// No description provided for @reviewsDue.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{مراجعة واحدة اليوم} =2{مراجعتان اليوم} few{{count} مراجعات اليوم} other{{count} مراجعة اليوم}}'**
  String reviewsDue(int count);

  /// No description provided for @presetJuzAmma.
  ///
  /// In ar, this message translates to:
  /// **'جزء عمّ'**
  String get presetJuzAmma;

  /// No description provided for @presetJuzAmmaHelp.
  ///
  /// In ar, this message translates to:
  /// **'من الناس إلى النبأ'**
  String get presetJuzAmmaHelp;

  /// No description provided for @presetMulkWeek.
  ///
  /// In ar, this message translates to:
  /// **'سورة الملك في أسبوع'**
  String get presetMulkWeek;

  /// No description provided for @presetKahfMonth.
  ///
  /// In ar, this message translates to:
  /// **'سورة الكهف في شهر'**
  String get presetKahfMonth;

  /// No description provided for @presetYasinWeeks.
  ///
  /// In ar, this message translates to:
  /// **'سورة يس في أسبوعين'**
  String get presetYasinWeeks;

  /// No description provided for @presetBaqara.
  ///
  /// In ar, this message translates to:
  /// **'سورة البقرة'**
  String get presetBaqara;

  /// No description provided for @planReciter.
  ///
  /// In ar, this message translates to:
  /// **'القارئ'**
  String get planReciter;

  /// No description provided for @planListens.
  ///
  /// In ar, this message translates to:
  /// **'مرات الاستماع في كل درس'**
  String get planListens;

  /// No description provided for @planRepeats.
  ///
  /// In ar, this message translates to:
  /// **'مرات الترديد في كل درس'**
  String get planRepeats;

  /// No description provided for @planReady.
  ///
  /// In ar, this message translates to:
  /// **'خطط جاهزة'**
  String get planReady;

  /// No description provided for @planOwn.
  ///
  /// In ar, this message translates to:
  /// **'أنشئ خطتك'**
  String get planOwn;

  /// No description provided for @planSurah.
  ///
  /// In ar, this message translates to:
  /// **'السورة'**
  String get planSurah;

  /// No description provided for @planAyahsRange.
  ///
  /// In ar, this message translates to:
  /// **'الآيات {from}–{to}'**
  String planAyahsRange(int from, int to);

  /// No description provided for @planByAyahs.
  ///
  /// In ar, this message translates to:
  /// **'آيات كل يوم'**
  String get planByAyahs;

  /// No description provided for @planByDays.
  ///
  /// In ar, this message translates to:
  /// **'موعد للإتمام'**
  String get planByDays;

  /// No description provided for @planAyahsLabel.
  ///
  /// In ar, this message translates to:
  /// **'آيات كل يوم'**
  String get planAyahsLabel;

  /// No description provided for @planDaysLabel.
  ///
  /// In ar, this message translates to:
  /// **'أتمّها في (أيام)'**
  String get planDaysLabel;

  /// No description provided for @planCreate.
  ///
  /// In ar, this message translates to:
  /// **'ابدأ الخطة'**
  String get planCreate;

  /// No description provided for @planPace.
  ///
  /// In ar, this message translates to:
  /// **'الآيات والإيقاع'**
  String get planPace;

  /// No description provided for @planPaceHelp.
  ///
  /// In ar, this message translates to:
  /// **'كم آية في اليوم، أو متى تتمّها.'**
  String get planPaceHelp;

  /// No description provided for @planPaceKept.
  ///
  /// In ar, this message translates to:
  /// **'تبقى الدروس التي أتممتها كما هي، ويبدأ الإيقاع الجديد من الدرس التالي.'**
  String get planPaceKept;

  /// No description provided for @planPerDay.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{آية واحدة كل يوم} =2{آيتان كل يوم} few{{count} آيات كل يوم} other{{count} آية كل يوم}}'**
  String planPerDay(int count);

  /// No description provided for @planInDays.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{تحدٍّ: أتمّها في يوم} =2{تحدٍّ: أتمّها في يومين} few{تحدٍّ: أتمّها في {count} أيام} many{تحدٍّ: أتمّها في {count} يومًا} other{تحدٍّ: أتمّها في {count} يوم}}'**
  String planInDays(int count);

  /// No description provided for @listenAyah.
  ///
  /// In ar, this message translates to:
  /// **'استمع إلى الآية'**
  String get listenAyah;

  /// No description provided for @listenBasmala.
  ///
  /// In ar, this message translates to:
  /// **'استمع إلى البسملة'**
  String get listenBasmala;

  /// No description provided for @listenFromHere.
  ///
  /// In ar, this message translates to:
  /// **'استمع من هنا'**
  String get listenFromHere;

  /// No description provided for @reciteFromHere.
  ///
  /// In ar, this message translates to:
  /// **'اتلُ أنت من هذه الكلمة'**
  String get reciteFromHere;

  /// No description provided for @deleteServerFailed.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر الوصول إلى الخادم لحذف ما حُفظ فيه من تقدّمك، فلم يُحذف شيء. تأكّد من اتصالك بالإنترنت ثم حاول مرة أخرى.'**
  String get deleteServerFailed;

  /// No description provided for @shareTitle.
  ///
  /// In ar, this message translates to:
  /// **'ساعد في تحسين تلقين'**
  String get shareTitle;

  /// No description provided for @shareBody.
  ///
  /// In ar, this message translates to:
  /// **'شارك تلاواتك ليتعلّم تلقين من أصوات كثيرة، فيتابع التلاوة بدقّة أكبر. تُحفظ مع حسابك ويراجعها فريق تلقين. يمكنك إيقاف المشاركة أو حذف ما شاركته متى شئت من صفحة حسابك.'**
  String get shareBody;

  /// No description provided for @shareBodyGuest.
  ///
  /// In ar, this message translates to:
  /// **'شارك تلاواتك ليتعلّم تلقين من أصوات كثيرة، فيتابع التلاوة بدقّة أكبر. تُرسل دون الكشف عن هويتك ويراجعها فريق تلقين. يمكنك إيقاف المشاركة أو حذف ما شاركته متى شئت من صفحة الحساب.'**
  String get shareBodyGuest;

  /// No description provided for @shareWifiNote.
  ///
  /// In ar, this message translates to:
  /// **'تُرسل على شبكة Wi-Fi فقط، ولا يُرسل شيء قبل موافقتك.'**
  String get shareWifiNote;

  /// No description provided for @shareYes.
  ///
  /// In ar, this message translates to:
  /// **'شارك تلاواتي'**
  String get shareYes;

  /// No description provided for @shareNo.
  ///
  /// In ar, this message translates to:
  /// **'ليس الآن'**
  String get shareNo;

  /// No description provided for @recitationsTitle.
  ///
  /// In ar, this message translates to:
  /// **'تلاواتك'**
  String get recitationsTitle;

  /// No description provided for @shareSwitch.
  ///
  /// In ar, this message translates to:
  /// **'مشاركة تلاواتي'**
  String get shareSwitch;

  /// No description provided for @shareSwitchHelp.
  ///
  /// In ar, this message translates to:
  /// **'تُحفظ مع حسابك ويراجعها فريق تلقين.'**
  String get shareSwitchHelp;

  /// No description provided for @shareSwitchHelpGuest.
  ///
  /// In ar, this message translates to:
  /// **'تُرسل دون الكشف عن هويتك ويراجعها فريق تلقين.'**
  String get shareSwitchHelpGuest;

  /// No description provided for @wifiOnly.
  ///
  /// In ar, this message translates to:
  /// **'الإرسال على Wi-Fi فقط'**
  String get wifiOnly;

  /// No description provided for @shareWaiting.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{تلاوة واحدة تنتظر الإرسال} =2{تلاوتان تنتظران الإرسال} few{{count} تلاوات تنتظر الإرسال} other{{count} تلاوة تنتظر الإرسال}}'**
  String shareWaiting(int count);

  /// No description provided for @shareSending.
  ///
  /// In ar, this message translates to:
  /// **'جارٍ الإرسال…'**
  String get shareSending;

  /// No description provided for @aboutYouTitle.
  ///
  /// In ar, this message translates to:
  /// **'عنك (اختياري)'**
  String get aboutYouTitle;

  /// No description provided for @aboutYouHelp.
  ///
  /// In ar, this message translates to:
  /// **'هذا مهمّ لنا: يساعدنا على تحسين النموذج ليتابع كل الأصوات جيدًا.'**
  String get aboutYouHelp;

  /// No description provided for @aboutYouNext.
  ///
  /// In ar, this message translates to:
  /// **'التالي'**
  String get aboutYouNext;

  /// No description provided for @publishTitle.
  ///
  /// In ar, this message translates to:
  /// **'هل ننشرها في مجموعة بيانات مفتوحة؟'**
  String get publishTitle;

  /// No description provided for @publishBody.
  ///
  /// In ar, this message translates to:
  /// **'هل توافق على أن ننشر تسجيلاتك دون الكشف عن هويتك ضمن مجموعة بيانات عامة، لمشاريع مستقبلية ولغيرنا ممن يعملون على تلاوة القرآن؟ يمكنك تغيير ذلك متى شئت من صفحة الحساب.'**
  String get publishBody;

  /// No description provided for @publishYes.
  ///
  /// In ar, this message translates to:
  /// **'نعم، أوافق'**
  String get publishYes;

  /// No description provided for @publishNo.
  ///
  /// In ar, this message translates to:
  /// **'لا'**
  String get publishNo;

  /// No description provided for @publishSwitch.
  ///
  /// In ar, this message translates to:
  /// **'النشر في مجموعة بيانات مفتوحة'**
  String get publishSwitch;

  /// No description provided for @publishSwitchHelp.
  ///
  /// In ar, this message translates to:
  /// **'دون الكشف عن هويتك، لمشاريع مستقبلية ولغيرنا ممن يعملون على تلاوة القرآن.'**
  String get publishSwitchHelp;

  /// No description provided for @sexLabel.
  ///
  /// In ar, this message translates to:
  /// **'الجنس'**
  String get sexLabel;

  /// No description provided for @sexMale.
  ///
  /// In ar, this message translates to:
  /// **'ذكر'**
  String get sexMale;

  /// No description provided for @sexFemale.
  ///
  /// In ar, this message translates to:
  /// **'أنثى'**
  String get sexFemale;

  /// No description provided for @ageLabel.
  ///
  /// In ar, this message translates to:
  /// **'العمر'**
  String get ageLabel;

  /// No description provided for @ageUnder18.
  ///
  /// In ar, this message translates to:
  /// **'أقل من 18'**
  String get ageUnder18;

  /// No description provided for @ageOver50.
  ///
  /// In ar, this message translates to:
  /// **'أكثر من 50'**
  String get ageOver50;

  /// No description provided for @tajweedLabel.
  ///
  /// In ar, this message translates to:
  /// **'التجويد'**
  String get tajweedLabel;

  /// No description provided for @tajweedKnows.
  ///
  /// In ar, this message translates to:
  /// **'أعرف أحكامه'**
  String get tajweedKnows;

  /// No description provided for @tajweedUnknown.
  ///
  /// In ar, this message translates to:
  /// **'لا أعرفها'**
  String get tajweedUnknown;

  /// No description provided for @notSaid.
  ///
  /// In ar, this message translates to:
  /// **'دون تحديد'**
  String get notSaid;

  /// No description provided for @deleteShared.
  ///
  /// In ar, this message translates to:
  /// **'حذف التلاوات التي شاركتها'**
  String get deleteShared;

  /// No description provided for @deleteSharedTitle.
  ///
  /// In ar, this message translates to:
  /// **'حذف تلاواتك المشاركة؟'**
  String get deleteSharedTitle;

  /// No description provided for @deleteSharedBody.
  ///
  /// In ar, this message translates to:
  /// **'تُحذف كل التلاوات التي شاركتها من خوادم تلقين، ولا يمكن التراجع عن ذلك.'**
  String get deleteSharedBody;

  /// No description provided for @sharedDeleted.
  ///
  /// In ar, this message translates to:
  /// **'حُذفت تلاواتك المشاركة.'**
  String get sharedDeleted;

  /// No description provided for @deleteSharedFailed.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر الحذف. تأكّد من اتصالك بالإنترنت ثم حاول مرة أخرى.'**
  String get deleteSharedFailed;

  /// No description provided for @deleteAlsoShared.
  ///
  /// In ar, this message translates to:
  /// **'احذف أيضًا التلاوات التي شاركتها'**
  String get deleteAlsoShared;

  /// No description provided for @deleteAlsoSharedHelp.
  ///
  /// In ar, this message translates to:
  /// **'إن أبقيتها، تبقى لتدريب تلقين دون اسمك أو بريدك، ولا يمكن حذفها بعد ذلك.'**
  String get deleteAlsoSharedHelp;

  /// No description provided for @bookmarks.
  ///
  /// In ar, this message translates to:
  /// **'الإشارات المرجعية'**
  String get bookmarks;

  /// No description provided for @bookmarkAyah.
  ///
  /// In ar, this message translates to:
  /// **'ضع إشارة مرجعية على هذه الآية'**
  String get bookmarkAyah;

  /// No description provided for @bookmarkedAyah.
  ///
  /// In ar, this message translates to:
  /// **'عليها إشارة مرجعية (اضغط للإزالة)'**
  String get bookmarkedAyah;

  /// No description provided for @bookmarkPage.
  ///
  /// In ar, this message translates to:
  /// **'ضع إشارة مرجعية على هذه الصفحة'**
  String get bookmarkPage;

  /// No description provided for @bookmarkedPage.
  ///
  /// In ar, this message translates to:
  /// **'على هذه الصفحة إشارة مرجعية (اضغط للإزالة)'**
  String get bookmarkedPage;

  /// No description provided for @bookmarkDelete.
  ///
  /// In ar, this message translates to:
  /// **'حذف'**
  String get bookmarkDelete;

  /// No description provided for @aiNoteTitle.
  ///
  /// In ar, this message translates to:
  /// **'تنبيه'**
  String get aiNoteTitle;

  /// No description provided for @aiNoteDontShow.
  ///
  /// In ar, this message translates to:
  /// **'لا تُظهر هذا التنبيه مرة أخرى'**
  String get aiNoteDontShow;

  /// No description provided for @aiNoteOk.
  ///
  /// In ar, this message translates to:
  /// **'حسنًا'**
  String get aiNoteOk;

  /// No description provided for @aiNoteIcon.
  ///
  /// In ar, this message translates to:
  /// **'عن كشف الأخطاء'**
  String get aiNoteIcon;

  /// No description provided for @streakGuestHelp.
  ///
  /// In ar, this message translates to:
  /// **'اتلُ كل يوم، وتُحسب لك أيام مواظبتك ووقت تلاوتك'**
  String get streakGuestHelp;

  /// No description provided for @accountFree.
  ///
  /// In ar, this message translates to:
  /// **'مجاني'**
  String get accountFree;

  /// No description provided for @licensesCount.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{ترخيص واحد} =2{ترخيصان} few{{count} تراخيص} many{{count} ترخيصًا} other{{count} ترخيص}}'**
  String licensesCount(int count);

  /// No description provided for @moreRiwayatSoon.
  ///
  /// In ar, this message translates to:
  /// **'روايات أخرى قادمة إن شاء الله'**
  String get moreRiwayatSoon;

  /// No description provided for @updateTitle.
  ///
  /// In ar, this message translates to:
  /// **'إصدار جديد من تلقين'**
  String get updateTitle;

  /// No description provided for @updateWhatsNew.
  ///
  /// In ar, this message translates to:
  /// **'ما الجديد'**
  String get updateWhatsNew;

  /// No description provided for @updateNow.
  ///
  /// In ar, this message translates to:
  /// **'حدّث الآن'**
  String get updateNow;

  /// No description provided for @updateLater.
  ///
  /// In ar, this message translates to:
  /// **'لاحقًا'**
  String get updateLater;

  /// No description provided for @countryLabel.
  ///
  /// In ar, this message translates to:
  /// **'البلد'**
  String get countryLabel;

  /// No description provided for @countrySearch.
  ///
  /// In ar, this message translates to:
  /// **'ابحث عن بلد'**
  String get countrySearch;

  /// No description provided for @ayahBefore.
  ///
  /// In ar, this message translates to:
  /// **'الآية السابقة'**
  String get ayahBefore;

  /// No description provided for @ayahAfter.
  ///
  /// In ar, this message translates to:
  /// **'الآية التالية'**
  String get ayahAfter;

  /// No description provided for @playSpeed.
  ///
  /// In ar, this message translates to:
  /// **'سرعة القراءة'**
  String get playSpeed;

  /// No description provided for @lessonPaused.
  ///
  /// In ar, this message translates to:
  /// **'متوقّف مؤقتًا: اضغط على الميكروفون لتكمل من حيث توقّفت، وما سمّعته يبقى ظاهرًا.'**
  String get lessonPaused;

  /// No description provided for @lessonSkipped.
  ///
  /// In ar, this message translates to:
  /// **'تخطّيت بعض الكلمات (بالأحمر) أو الآيات: سمّعها أيضًا ليتمّ الدرس.'**
  String get lessonSkipped;

  /// No description provided for @startOver.
  ///
  /// In ar, this message translates to:
  /// **'من البداية'**
  String get startOver;

  /// No description provided for @bookmarkRename.
  ///
  /// In ar, this message translates to:
  /// **'سمِّ الإشارة'**
  String get bookmarkRename;

  /// No description provided for @bookmarkNameHint.
  ///
  /// In ar, this message translates to:
  /// **'مثلًا: الورد'**
  String get bookmarkNameHint;

  /// No description provided for @bookmarkPages.
  ///
  /// In ar, this message translates to:
  /// **'الصفحات'**
  String get bookmarkPages;

  /// No description provided for @bookmarkAyahs.
  ///
  /// In ar, this message translates to:
  /// **'الآيات'**
  String get bookmarkAyahs;

  /// No description provided for @bookmarkMoved.
  ///
  /// In ar, this message translates to:
  /// **'«{name}» الآن على الصفحة {page}'**
  String bookmarkMoved(String name, int page);

  /// No description provided for @bookmarkSaveHere.
  ///
  /// In ar, this message translates to:
  /// **'احفظ الصفحة {page} فيها'**
  String bookmarkSaveHere(int page);

  /// No description provided for @bookmarksEmptyPages.
  ///
  /// In ar, this message translates to:
  /// **'لا صفحات بعد. ضع إشارة على هذه الصفحة من الزر أعلاه.'**
  String get bookmarksEmptyPages;

  /// No description provided for @bookmarksEmptyPagesHome.
  ///
  /// In ar, this message translates to:
  /// **'لا صفحات بعد. افتح صفحة وضع عليها إشارة من الشريط العلوي.'**
  String get bookmarksEmptyPagesHome;

  /// No description provided for @bookmarksEmptyAyahs.
  ///
  /// In ar, this message translates to:
  /// **'لا آيات بعد. اضغط على آية لتضع عليها إشارة.'**
  String get bookmarksEmptyAyahs;

  /// No description provided for @undo.
  ///
  /// In ar, this message translates to:
  /// **'تراجع'**
  String get undo;

  /// No description provided for @more.
  ///
  /// In ar, this message translates to:
  /// **'المزيد'**
  String get more;

  /// No description provided for @planPractice.
  ///
  /// In ar, this message translates to:
  /// **'إعدادات التمرين'**
  String get planPractice;

  /// No description provided for @planPracticeHelp.
  ///
  /// In ar, this message translates to:
  /// **'في كل درس: كم مرة تستمع إلى القارئ، وكم مرة تردّد والنص ظاهر.'**
  String get planPracticeHelp;

  /// No description provided for @planReadyHelp.
  ///
  /// In ar, this message translates to:
  /// **'خطط معدّة لك، تبدأ بها بضغطة.'**
  String get planReadyHelp;

  /// No description provided for @planReadyOpen.
  ///
  /// In ar, this message translates to:
  /// **'تصفّح الخطط الجاهزة'**
  String get planReadyOpen;

  /// No description provided for @planReadyList.
  ///
  /// In ar, this message translates to:
  /// **'جزء عمّ، وسورة الملك في أسبوع، والكهف في شهر، وغيرها.'**
  String get planReadyList;

  /// No description provided for @planOwnHelp.
  ///
  /// In ar, this message translates to:
  /// **'اختر سورة وآياتها، وكم آية تحفظ كل يوم أو متى تتمّها.'**
  String get planOwnHelp;

  /// No description provided for @planReadyStarted.
  ///
  /// In ar, this message translates to:
  /// **'بدأتها · {percent}٪'**
  String planReadyStarted(int percent);

  /// No description provided for @planReadyDone.
  ///
  /// In ar, this message translates to:
  /// **'أتممتها'**
  String get planReadyDone;

  /// No description provided for @planReadyContinue.
  ///
  /// In ar, this message translates to:
  /// **'تابعها من خططك'**
  String get planReadyContinue;

  /// No description provided for @presetJuzAmmaAbout.
  ///
  /// In ar, this message translates to:
  /// **'سور جزء عمّ، القصيرة أولًا: من سورة الناس إلى سورة النبأ.'**
  String get presetJuzAmmaAbout;

  /// No description provided for @presetMulkAbout.
  ///
  /// In ar, this message translates to:
  /// **'سورة الملك كاملة في سبعة أيام، بضع آيات كل يوم.'**
  String get presetMulkAbout;

  /// No description provided for @presetKahfAbout.
  ///
  /// In ar, this message translates to:
  /// **'سورة الكهف كاملة في ثلاثين يومًا.'**
  String get presetKahfAbout;

  /// No description provided for @presetYasinAbout.
  ///
  /// In ar, this message translates to:
  /// **'سورة يس كاملة في أربعة عشر يومًا.'**
  String get presetYasinAbout;

  /// No description provided for @presetBaqaraAbout.
  ///
  /// In ar, this message translates to:
  /// **'سورة البقرة على مهل، خمس آيات كل يوم.'**
  String get presetBaqaraAbout;

  /// No description provided for @scrollDownHint.
  ///
  /// In ar, this message translates to:
  /// **'مرّر للأسفل لتنتقل بين الصفحات'**
  String get scrollDownHint;

  /// No description provided for @contactTitle.
  ///
  /// In ar, this message translates to:
  /// **'تواصل معنا'**
  String get contactTitle;

  /// No description provided for @contactSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'سؤال، أو مشكلة، أو اقتراح'**
  String get contactSubtitle;

  /// No description provided for @contactHelp.
  ///
  /// In ar, this message translates to:
  /// **'اكتب لنا سؤالك، أو مشكلة واجهتك، أو اقتراحك، وسنردّ عليك عبر بريدك الإلكتروني.'**
  String get contactHelp;

  /// No description provided for @contactQuestion.
  ///
  /// In ar, this message translates to:
  /// **'سؤال'**
  String get contactQuestion;

  /// No description provided for @contactProblem.
  ///
  /// In ar, this message translates to:
  /// **'مشكلة'**
  String get contactProblem;

  /// No description provided for @contactIdea.
  ///
  /// In ar, this message translates to:
  /// **'اقتراح'**
  String get contactIdea;

  /// No description provided for @contactName.
  ///
  /// In ar, this message translates to:
  /// **'الاسم'**
  String get contactName;

  /// No description provided for @contactEmail.
  ///
  /// In ar, this message translates to:
  /// **'البريد الإلكتروني'**
  String get contactEmail;

  /// No description provided for @contactBadEmail.
  ///
  /// In ar, this message translates to:
  /// **'اكتب بريدًا إلكترونيًا صحيحًا لنردّ عليك.'**
  String get contactBadEmail;

  /// No description provided for @contactRequired.
  ///
  /// In ar, this message translates to:
  /// **'هذا الحقل مطلوب.'**
  String get contactRequired;

  /// No description provided for @contactMessageQuestion.
  ///
  /// In ar, this message translates to:
  /// **'سؤالك'**
  String get contactMessageQuestion;

  /// No description provided for @contactMessageProblem.
  ///
  /// In ar, this message translates to:
  /// **'ما المشكلة؟ ماذا فعلت، وماذا حدث؟'**
  String get contactMessageProblem;

  /// No description provided for @contactMessageIdea.
  ///
  /// In ar, this message translates to:
  /// **'اقتراحك'**
  String get contactMessageIdea;

  /// No description provided for @contactSend.
  ///
  /// In ar, this message translates to:
  /// **'أرسل'**
  String get contactSend;

  /// No description provided for @contactSending.
  ///
  /// In ar, this message translates to:
  /// **'جارٍ الإرسال…'**
  String get contactSending;

  /// No description provided for @contactSent.
  ///
  /// In ar, this message translates to:
  /// **'وصلتنا رسالتك'**
  String get contactSent;

  /// No description provided for @contactSentHelp.
  ///
  /// In ar, this message translates to:
  /// **'شكرًا لك. سنردّ عليك عبر بريدك الإلكتروني في أقرب وقت.'**
  String get contactSentHelp;

  /// No description provided for @contactBack.
  ///
  /// In ar, this message translates to:
  /// **'رجوع'**
  String get contactBack;

  /// No description provided for @contactAnother.
  ///
  /// In ar, this message translates to:
  /// **'أرسل رسالة أخرى'**
  String get contactAnother;

  /// No description provided for @contactNoConnection.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر الإرسال. تأكّد من اتصالك بالإنترنت ثم حاول مرة أخرى.'**
  String get contactNoConnection;

  /// No description provided for @contactCheckFirst.
  ///
  /// In ar, this message translates to:
  /// **'انتظر حتى يكتمل التحقق أعلاه، ثم أرسل.'**
  String get contactCheckFirst;

  /// No description provided for @contactCheckFailed.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر تحميل التحقق. تأكّد من اتصالك بالإنترنت.'**
  String get contactCheckFailed;

  /// No description provided for @contactOnWebsite.
  ///
  /// In ar, this message translates to:
  /// **'راسلنا من موقعنا'**
  String get contactOnWebsite;

  /// No description provided for @errorQuiet.
  ///
  /// In ar, this message translates to:
  /// **'توقّفت الجلسة بسبب عدم النشاط.'**
  String get errorQuiet;

  /// No description provided for @nudgeSignInBody.
  ///
  /// In ar, this message translates to:
  /// **'سجّل الدخول بحساب Google، مجانًا، ليُحفظ تقدّمك: خطط الحفظ والورد والإحصاءات وسلسلة أيامك، وتجدها على كل أجهزتك.'**
  String get nudgeSignInBody;

  /// No description provided for @nudgeLater.
  ///
  /// In ar, this message translates to:
  /// **'لاحقًا'**
  String get nudgeLater;

  /// No description provided for @nudgeNoMore.
  ///
  /// In ar, this message translates to:
  /// **'لا تذكّرني بعد الآن'**
  String get nudgeNoMore;

  /// No description provided for @shareNoMore.
  ///
  /// In ar, this message translates to:
  /// **'لا تسألني مرة أخرى'**
  String get shareNoMore;

  /// No description provided for @planFree.
  ///
  /// In ar, this message translates to:
  /// **'المجانية'**
  String get planFree;

  /// No description provided for @planTrial.
  ///
  /// In ar, this message translates to:
  /// **'التجربة المجانية'**
  String get planTrial;

  /// No description provided for @planBasic.
  ///
  /// In ar, this message translates to:
  /// **'الأساسية'**
  String get planBasic;

  /// No description provided for @planMedium.
  ///
  /// In ar, this message translates to:
  /// **'المتوسطة'**
  String get planMedium;

  /// No description provided for @planPro.
  ///
  /// In ar, this message translates to:
  /// **'الاحترافية'**
  String get planPro;

  /// No description provided for @subTitle.
  ///
  /// In ar, this message translates to:
  /// **'باقتك'**
  String get subTitle;

  /// No description provided for @subPlans.
  ///
  /// In ar, this message translates to:
  /// **'الباقات'**
  String get subPlans;

  /// No description provided for @subNow.
  ///
  /// In ar, this message translates to:
  /// **'باقتك الآن'**
  String get subNow;

  /// No description provided for @subUntil.
  ///
  /// In ar, this message translates to:
  /// **'حتى {date}'**
  String subUntil(String date);

  /// No description provided for @subTrialLeft.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =0{تنتهي تجربتك اليوم} =1{بقي يوم واحد من التجربة} =2{بقي يومان من التجربة} few{بقيت {count} أيام من التجربة} many{بقي {count} يومًا من التجربة} other{بقي {count} يوم من التجربة}}'**
  String subTrialLeft(int count);

  /// No description provided for @subTrialOffer.
  ///
  /// In ar, this message translates to:
  /// **'جرّب كشف الأخطاء مجانًا {days} أيام، حوالي {words} كلمة في اليوم. تبدأ التجربة مع أول تلاوة تُكشف أخطاؤها.'**
  String subTrialOffer(int days, int words);

  /// No description provided for @subTrialOver.
  ///
  /// In ar, this message translates to:
  /// **'انتهت تجربتك المجانية. تابع مع إحدى الباقات.'**
  String get subTrialOver;

  /// No description provided for @subWordsLeft.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =0{لا كلمات باقية اليوم} =1{بقيت كلمة واحدة اليوم} =2{بقيت كلمتان اليوم} few{بقيت {count} كلمات اليوم} many{بقيت {count} كلمة اليوم} other{بقيت {count} كلمة اليوم}}'**
  String subWordsLeft(int count);

  /// No description provided for @subHoursLeft.
  ///
  /// In ar, this message translates to:
  /// **'بقي {hours} ساعة هذا الأسبوع'**
  String subHoursLeft(String hours);

  /// No description provided for @subOf.
  ///
  /// In ar, this message translates to:
  /// **'من {total}'**
  String subOf(String total);

  /// No description provided for @subNoLimit.
  ///
  /// In ar, this message translates to:
  /// **'بلا حد'**
  String get subNoLimit;

  /// No description provided for @subResets.
  ///
  /// In ar, this message translates to:
  /// **'يتجدد {when}'**
  String subResets(String when);

  /// No description provided for @subMidnight.
  ///
  /// In ar, this message translates to:
  /// **'عند منتصف الليل'**
  String get subMidnight;

  /// No description provided for @subSunday.
  ///
  /// In ar, this message translates to:
  /// **'يوم الأحد'**
  String get subSunday;

  /// No description provided for @subRefresh.
  ///
  /// In ar, this message translates to:
  /// **'تحديث'**
  String get subRefresh;

  /// No description provided for @subSignIn.
  ///
  /// In ar, this message translates to:
  /// **'سجّل الدخول لترى باقتك، وجرّب كشف الأخطاء مجانًا.'**
  String get subSignIn;

  /// No description provided for @subPrice.
  ///
  /// In ar, this message translates to:
  /// **'{price} دج / الشهر'**
  String subPrice(int price);

  /// No description provided for @subOnWebsite.
  ///
  /// In ar, this message translates to:
  /// **'تُختار الباقات من موقع talqin.app بحسابك نفسه، ثم اضغط «تحديث» هنا.'**
  String get subOnWebsite;

  /// No description provided for @subSubscribe.
  ///
  /// In ar, this message translates to:
  /// **'اشترك'**
  String get subSubscribe;

  /// No description provided for @subPaySoon.
  ///
  /// In ar, this message translates to:
  /// **'الدفع متاح قريبًا. للتجربة الآن، اطلب من فريق تلقين أن يمنحك باقة.'**
  String get subPaySoon;

  /// No description provided for @subYours.
  ///
  /// In ar, this message translates to:
  /// **'باقتك'**
  String get subYours;

  /// No description provided for @subCheckingDown.
  ///
  /// In ar, this message translates to:
  /// **'كشف الأخطاء لا يعمل الآن، وسيعود قريبًا.'**
  String get subCheckingDown;

  /// No description provided for @featFollow.
  ///
  /// In ar, this message translates to:
  /// **'تتبّع التلاوة'**
  String get featFollow;

  /// No description provided for @featMemorization.
  ///
  /// In ar, this message translates to:
  /// **'خطط الحفظ، وسلسلة الأيام، والإحصائيات'**
  String get featMemorization;

  /// No description provided for @featWordsDay.
  ///
  /// In ar, this message translates to:
  /// **'كشف الأخطاء: {count} كلمة في اليوم'**
  String featWordsDay(int count);

  /// No description provided for @featHoursWeek.
  ///
  /// In ar, this message translates to:
  /// **'كشف الأخطاء: {hours} ساعات في الأسبوع'**
  String featHoursWeek(String hours);

  /// No description provided for @featVoiceSession.
  ///
  /// In ar, this message translates to:
  /// **'سماع صوتك عند لمس الكلمة، في التلاوة نفسها'**
  String get featVoiceSession;

  /// No description provided for @featVoiceHistory.
  ///
  /// In ar, this message translates to:
  /// **'سماع أخطائك في التلاوات السابقة'**
  String get featVoiceHistory;

  /// No description provided for @featMistakeStats.
  ///
  /// In ar, this message translates to:
  /// **'حفظ أخطائك وإحصائياتها'**
  String get featMistakeStats;

  /// No description provided for @featFirst.
  ///
  /// In ar, this message translates to:
  /// **'الأولوية في قائمة الانتظار'**
  String get featFirst;

  /// No description provided for @lockedFrom.
  ///
  /// In ar, this message translates to:
  /// **'متاح من الباقة {plan}'**
  String lockedFrom(String plan);

  /// No description provided for @lockedMemorization.
  ///
  /// In ar, this message translates to:
  /// **'خطط الحفظ وسلسلة الأيام والإحصائيات متاحة من الباقة الأساسية.'**
  String get lockedMemorization;

  /// No description provided for @lockedSee.
  ///
  /// In ar, this message translates to:
  /// **'اطّلع على الباقات'**
  String get lockedSee;

  /// No description provided for @lockedVoice.
  ///
  /// In ar, this message translates to:
  /// **'سماع صوتك متاح من الباقة المتوسطة'**
  String get lockedVoice;

  /// No description provided for @notNow.
  ///
  /// In ar, this message translates to:
  /// **'غير متاح الآن'**
  String get notNow;

  /// No description provided for @lineQueue.
  ///
  /// In ar, this message translates to:
  /// **'أنت رقم {position} في قائمة الانتظار، حوالي {wait}. التتبّع مستمر، وتُكشف أخطاء ما تتلوه حين يأتي دورك.'**
  String lineQueue(int position, String wait);

  /// No description provided for @waitSeconds.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{ثانية} =2{ثانيتين} few{{count} ثوانٍ} other{{count} ثانية}}'**
  String waitSeconds(int count);

  /// No description provided for @waitMinutes.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{دقيقة} =2{دقيقتين} few{{count} دقائق} other{{count} دقيقة}}'**
  String waitMinutes(int count);

  /// No description provided for @offBusy.
  ///
  /// In ar, this message translates to:
  /// **'كشف الأخطاء مزدحم الآن. التتبّع مستمر؛ حاول بعد قليل.'**
  String get offBusy;

  /// No description provided for @offFull.
  ///
  /// In ar, this message translates to:
  /// **'كشف الأخطاء ممتلئ الآن. التتبّع مستمر؛ حاول بعد دقائق.'**
  String get offFull;

  /// No description provided for @offDown.
  ///
  /// In ar, this message translates to:
  /// **'توقف كشف الأخطاء الآن. التتبّع مستمر.'**
  String get offDown;

  /// No description provided for @offElsewhere.
  ///
  /// In ar, this message translates to:
  /// **'انتقل كشف الأخطاء إلى تلاوتك الأحدث على الحساب نفسه. التتبّع مستمر.'**
  String get offElsewhere;

  /// No description provided for @offWords.
  ///
  /// In ar, this message translates to:
  /// **'انتهت كلماتك لهذا اليوم، وتتجدد {when}. التتبّع مستمر.'**
  String offWords(String when);

  /// No description provided for @offHours.
  ///
  /// In ar, this message translates to:
  /// **'انتهت ساعاتك لهذا الأسبوع، وتتجدد {when}. التتبّع مستمر.'**
  String offHours(String when);

  /// No description provided for @offPlan.
  ///
  /// In ar, this message translates to:
  /// **'كشف الأخطاء غير متاح في باقتك. التتبّع مستمر.'**
  String get offPlan;

  /// No description provided for @offSignIn.
  ///
  /// In ar, this message translates to:
  /// **'سجّل الدخول لكشف الأخطاء. التتبّع مستمر.'**
  String get offSignIn;

  /// No description provided for @leftWordsShort.
  ///
  /// In ar, this message translates to:
  /// **'بقي {count}'**
  String leftWordsShort(int count);

  /// No description provided for @leftHoursShort.
  ///
  /// In ar, this message translates to:
  /// **'بقي {hours} س'**
  String leftHoursShort(String hours);

  /// No description provided for @needSignIn.
  ///
  /// In ar, this message translates to:
  /// **'سجّل الدخول لكشف الأخطاء'**
  String get needSignIn;

  /// No description provided for @needSignInHelp.
  ///
  /// In ar, this message translates to:
  /// **'بحسابك تجرّب كشف الأخطاء مجانًا {days} أيام.'**
  String needSignInHelp(int days);

  /// No description provided for @needPlan.
  ///
  /// In ar, this message translates to:
  /// **'كشف الأخطاء مع الباقات'**
  String get needPlan;

  /// No description provided for @mistakesTitle.
  ///
  /// In ar, this message translates to:
  /// **'أخطائي'**
  String get mistakesTitle;

  /// No description provided for @mistakesEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لا أخطاء محفوظة بعد. تُحفظ هنا أخطاء تلاواتك {days} يومًا.'**
  String mistakesEmpty(int days);

  /// No description provided for @mistakesStats.
  ///
  /// In ar, this message translates to:
  /// **'الإحصائيات'**
  String get mistakesStats;

  /// No description provided for @mistakesHistory.
  ///
  /// In ar, this message translates to:
  /// **'السجل'**
  String get mistakesHistory;

  /// No description provided for @mistakesWords.
  ///
  /// In ar, this message translates to:
  /// **'أكثر الكلمات خطأً'**
  String get mistakesWords;

  /// No description provided for @mistakesLetters.
  ///
  /// In ar, this message translates to:
  /// **'أكثر الحروف والحركات خطأً'**
  String get mistakesLetters;

  /// No description provided for @mistakesWeeks.
  ///
  /// In ar, this message translates to:
  /// **'أسبوعًا بأسبوع'**
  String get mistakesWeeks;

  /// No description provided for @mistakesPer100.
  ///
  /// In ar, this message translates to:
  /// **'{value} لكل 100 كلمة'**
  String mistakesPer100(String value);

  /// No description provided for @mistakesTimes.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{مرة} =2{مرتان} few{{count} مرات} other{{count} مرة}}'**
  String mistakesTimes(int count);

  /// No description provided for @mistakesDelete.
  ///
  /// In ar, this message translates to:
  /// **'حذف كل أخطائي المحفوظة'**
  String get mistakesDelete;

  /// No description provided for @mistakesDeleteSure.
  ///
  /// In ar, this message translates to:
  /// **'تُحذف كل المقاطع المحفوظة نهائيًا.'**
  String get mistakesDeleteSure;

  /// No description provided for @mistakesLocked.
  ///
  /// In ar, this message translates to:
  /// **'حفظ أخطائك وسماعها وإحصائياتها في الباقة الاحترافية.'**
  String get mistakesLocked;

  /// No description provided for @mistakesMore.
  ///
  /// In ar, this message translates to:
  /// **'المزيد'**
  String get mistakesMore;

  /// No description provided for @mistakesWeekOf.
  ///
  /// In ar, this message translates to:
  /// **'أسبوع {date}'**
  String mistakesWeekOf(String date);

  /// No description provided for @mistakesNeedInternet.
  ///
  /// In ar, this message translates to:
  /// **'كشف الأخطاء مفعّل، ويحتاج إلى الإنترنت: اتصل بالإنترنت لتكشف أخطاءك'**
  String get mistakesNeedInternet;

  /// No description provided for @quotaLow.
  ///
  /// In ar, this message translates to:
  /// **'تنبيه كشف الأخطاء: {left}'**
  String quotaLow(String left);

  /// No description provided for @newTitle.
  ///
  /// In ar, this message translates to:
  /// **'تلاوة جديدة؟'**
  String get newTitle;

  /// No description provided for @newBody.
  ///
  /// In ar, this message translates to:
  /// **'ستُمحى نتيجة التلاوة السابقة من هذه الصفحة. هل اطّلعت عليها؟'**
  String get newBody;

  /// No description provided for @newProSaved.
  ///
  /// In ar, this message translates to:
  /// **'أخطاؤك محفوظة في «أخطائي»، ويمكنك مراجعتها لاحقًا.'**
  String get newProSaved;

  /// No description provided for @newStart.
  ///
  /// In ar, this message translates to:
  /// **'تلاوة جديدة'**
  String get newStart;

  /// No description provided for @mistakesCardHelp.
  ///
  /// In ar, this message translates to:
  /// **'أخطاؤك المحفوظة وإحصائياتها'**
  String get mistakesCardHelp;

  /// No description provided for @lessonNotChecked.
  ///
  /// In ar, this message translates to:
  /// **'لم تُكشف الأخطاء في هذا التسميع: فعّل «الأخطاء» وأنت تسمّع إن كانت باقتك تشمله.'**
  String get lessonNotChecked;

  /// No description provided for @lessonClean.
  ///
  /// In ar, this message translates to:
  /// **'سمّعت بلا أخطاء، ما شاء الله.'**
  String get lessonClean;

  /// No description provided for @lessonMistakes.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{خطأ واحد في هذا التسميع: تراه ملوّنًا في النص.} =2{خطآن في هذا التسميع: تراهما ملوّنين في النص.} few{{count} أخطاء في هذا التسميع: تراها ملوّنة في النص.} other{{count} خطأً في هذا التسميع: تراها ملوّنة في النص.}}'**
  String lessonMistakes(int count);

  /// No description provided for @reportThis.
  ///
  /// In ar, this message translates to:
  /// **'الإبلاغ عن هذا الحكم'**
  String get reportThis;

  /// No description provided for @reportDone.
  ///
  /// In ar, this message translates to:
  /// **'أُبلغ عنه'**
  String get reportDone;

  /// No description provided for @reportWhy.
  ///
  /// In ar, this message translates to:
  /// **'ما الذي حدث؟'**
  String get reportWhy;

  /// No description provided for @reportHeardWrong.
  ///
  /// In ar, this message translates to:
  /// **'قرأتها صحيحة لكنه سمعها خطأً'**
  String get reportHeardWrong;

  /// No description provided for @reportWaqf.
  ///
  /// In ar, this message translates to:
  /// **'لم يراعِ الوقف (أو الوصل)'**
  String get reportWaqf;

  /// No description provided for @reportAnotherWay.
  ///
  /// In ar, this message translates to:
  /// **'قرأتها بوجه صحيح آخر في رواية ورش'**
  String get reportAnotherWay;

  /// No description provided for @reportWrongWord.
  ///
  /// In ar, this message translates to:
  /// **'حكم على كلمة غير التي قرأتها'**
  String get reportWrongWord;

  /// No description provided for @reportNoise.
  ///
  /// In ar, this message translates to:
  /// **'كان هناك ضجيج أو انقطاع في الصوت'**
  String get reportNoise;

  /// No description provided for @reportOther.
  ///
  /// In ar, this message translates to:
  /// **'سبب آخر'**
  String get reportOther;

  /// No description provided for @reportNote.
  ///
  /// In ar, this message translates to:
  /// **'ملاحظة (اختيارية)'**
  String get reportNote;

  /// No description provided for @reportSend.
  ///
  /// In ar, this message translates to:
  /// **'إرسال البلاغ'**
  String get reportSend;

  /// No description provided for @reportWhat.
  ///
  /// In ar, this message translates to:
  /// **'يُرسَل مع البلاغ صوت الكلمة وما سمعه تلقين منها، ليراجعه الفريق.'**
  String get reportWhat;

  /// No description provided for @reportThanks.
  ///
  /// In ar, this message translates to:
  /// **'شكرًا لك، وصلنا بلاغك وسنراجعه.'**
  String get reportThanks;

  /// No description provided for @subExtend.
  ///
  /// In ar, this message translates to:
  /// **'مدّد 30 يومًا'**
  String get subExtend;

  /// No description provided for @subUpgrade.
  ///
  /// In ar, this message translates to:
  /// **'رقِّ إلى هذه الباقة'**
  String get subUpgrade;

  /// No description provided for @subLater.
  ///
  /// In ar, this message translates to:
  /// **'بعد انتهاء باقتك'**
  String get subLater;

  /// No description provided for @subCredit.
  ///
  /// In ar, this message translates to:
  /// **'يُخصم {credit} دج مقابل الأيام الباقية من باقتك، وتبدأ هذه الباقة اليوم لمدة 30 يومًا.'**
  String subCredit(int credit);

  /// No description provided for @subUpgradeHelp.
  ///
  /// In ar, this message translates to:
  /// **'تبدأ هذه الباقة اليوم لمدة 30 يومًا.'**
  String get subUpgradeHelp;

  /// No description provided for @subExtendHelp.
  ///
  /// In ar, this message translates to:
  /// **'30 يومًا تُضاف بعد أيامك الحالية.'**
  String get subExtendHelp;

  /// No description provided for @subLaterHelp.
  ///
  /// In ar, this message translates to:
  /// **'تبدأ بعد انتهاء باقتك الحالية.'**
  String get subLaterHelp;

  /// No description provided for @subPay.
  ///
  /// In ar, this message translates to:
  /// **'{price} دج'**
  String subPay(int price);

  /// No description provided for @launchTitle.
  ///
  /// In ar, this message translates to:
  /// **'تلقين ينطلق: الباقة الاحترافية مجانًا حتى 2027'**
  String get launchTitle;

  /// No description provided for @launchBody.
  ///
  /// In ar, this message translates to:
  /// **'بمناسبة الإطلاق نمنح الباقة الاحترافية مجانًا حتى بداية 2027 لكل قارئ يطلبها، ليجرّب كل شيء: كشف الأخطاء في التلاوة، وسماع صوتك عند لمس الكلمة، وأخطاءك المحفوظة وإحصائياتها، وخطط الحفظ والإحصائيات.'**
  String get launchBody;

  /// No description provided for @launchHow.
  ///
  /// In ar, this message translates to:
  /// **'اطلبها من موقعنا talqin.app/free بحساب Google نفسه الذي تستعمله في التطبيق، ثم ارجع إلى هنا.'**
  String get launchHow;

  /// No description provided for @launchAsk.
  ///
  /// In ar, this message translates to:
  /// **'اطلبها الآن'**
  String get launchAsk;

  /// No description provided for @launchLater.
  ///
  /// In ar, this message translates to:
  /// **'لاحقًا'**
  String get launchLater;

  /// No description provided for @launchOk.
  ///
  /// In ar, this message translates to:
  /// **'حسنًا'**
  String get launchOk;

  /// No description provided for @launchCardTitle.
  ///
  /// In ar, this message translates to:
  /// **'الاحترافية مجانًا حتى 2027'**
  String get launchCardTitle;

  /// No description provided for @launchCardBody.
  ///
  /// In ar, this message translates to:
  /// **'اطلبها من talqin.app/free بحساب Google نفسه، ثم اضغط «تحديث» هنا.'**
  String get launchCardBody;

  /// No description provided for @launchYours.
  ///
  /// In ar, this message translates to:
  /// **'مجانًا بمناسبة الإطلاق'**
  String get launchYours;

  /// No description provided for @subPayFrom.
  ///
  /// In ar, this message translates to:
  /// **'يبدأ الدفع في 2027 إن شاء الله، والمدفوعات لتغطية تكاليف الخوادم ومواصلة تطوير المشروع.'**
  String get subPayFrom;

  /// No description provided for @offFullLaunch.
  ///
  /// In ar, this message translates to:
  /// **'تلقين مجاني في فترة الإطلاق، والخادم ممتلئ الآن بكثرة القرّاء. التتبّع مستمر؛ حاول بعد دقائق.'**
  String get offFullLaunch;

  /// No description provided for @offBusyLaunch.
  ///
  /// In ar, this message translates to:
  /// **'تلقين مجاني في فترة الإطلاق، وقائمة الانتظار طويلة الآن. التتبّع مستمر؛ حاول بعد قليل.'**
  String get offBusyLaunch;

  /// No description provided for @lineQueueLaunch.
  ///
  /// In ar, this message translates to:
  /// **'تلقين مجاني في فترة الإطلاق والقرّاء كثيرون: أنت رقم {position} في قائمة الانتظار، حوالي {wait}. التتبّع مستمر، وتُكشف أخطاء ما تتلوه حين يأتي دورك.'**
  String lineQueueLaunch(int position, String wait);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
