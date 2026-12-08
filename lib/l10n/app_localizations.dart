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

  /// No description provided for @homeTools.
  ///
  /// In ar, this message translates to:
  /// **'أدوات التطبيق'**
  String get homeTools;

  /// No description provided for @navAccount.
  ///
  /// In ar, this message translates to:
  /// **'حسابي'**
  String get navAccount;

  /// No description provided for @continueTitle.
  ///
  /// In ar, this message translates to:
  /// **'تابع من حيث توقفت'**
  String get continueTitle;

  /// No description provided for @startFatiha.
  ///
  /// In ar, this message translates to:
  /// **'ابدأ التلاوة'**
  String get startFatiha;

  /// No description provided for @continueAction.
  ///
  /// In ar, this message translates to:
  /// **'تابع'**
  String get continueAction;

  /// No description provided for @tileSurahTitle.
  ///
  /// In ar, this message translates to:
  /// **'الفهرس'**
  String get tileSurahTitle;

  /// No description provided for @mistakesComingTitle.
  ///
  /// In ar, this message translates to:
  /// **'كشف الأخطاء قريبًا'**
  String get mistakesComingTitle;

  /// No description provided for @mistakesComingBody.
  ///
  /// In ar, this message translates to:
  /// **'نعمل على تحسين دقة نموذج الذكاء الاصطناعي في اكتشاف أخطاء التلاوة. وستتوفر هذه الميزة قريبًا بإذن الله. وإلى ذلك الحين، يمكنك استخدام التطبيق لمتابعة تلاوتك كلمةً بكلمة.'**
  String get mistakesComingBody;

  /// No description provided for @mistakesSoonBadge.
  ///
  /// In ar, this message translates to:
  /// **'غير متاح حاليًا، قريبًا إن شاء الله'**
  String get mistakesSoonBadge;

  /// No description provided for @mistakesSoonTitle.
  ///
  /// In ar, this message translates to:
  /// **'كشف الأخطاء غير متاح الآن'**
  String get mistakesSoonTitle;

  /// No description provided for @mistakesSoonBody.
  ///
  /// In ar, this message translates to:
  /// **'الخادم لا يستجيب الآن. اتلُ بالتتبّع، وجرّب بعد قليل.'**
  String get mistakesSoonBody;

  /// No description provided for @modeMemorizeTitle.
  ///
  /// In ar, this message translates to:
  /// **'كشف الأخطاء'**
  String get modeMemorizeTitle;

  /// No description provided for @modeFollowTitle.
  ///
  /// In ar, this message translates to:
  /// **'التتبّع فقط'**
  String get modeFollowTitle;

  /// No description provided for @modeFindTitle.
  ///
  /// In ar, this message translates to:
  /// **'ابحث عن آية'**
  String get modeFindTitle;

  /// No description provided for @modeFindHelp.
  ///
  /// In ar, this message translates to:
  /// **'اتلُ بضع كلمات من أي آية، ويمكنك الضغط عليها للانتقال إليها.'**
  String get modeFindHelp;

  /// No description provided for @disclaimer.
  ///
  /// In ar, this message translates to:
  /// **'يعمل اكتشاف الأخطاء بالذكاء الاصطناعي، وما زال في مراحله الأولى؛ لذلك قد يخطئ. هو وسيلة لمساعدتك، ولا يغنيك عن التعلّم على يد شيخ متقن.'**
  String get disclaimer;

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
  /// **'ابحث عن سورة'**
  String get startTitle;

  /// No description provided for @startAuto.
  ///
  /// In ar, this message translates to:
  /// **'ابدأ من أي موضع'**
  String get startAuto;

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

  /// No description provided for @hizbN.
  ///
  /// In ar, this message translates to:
  /// **'الحزب {hizb}'**
  String hizbN(int hizb);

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

  /// No description provided for @statusSearchStart.
  ///
  /// In ar, this message translates to:
  /// **'اتلُ من أي موضع…'**
  String get statusSearchStart;

  /// No description provided for @statusSearching.
  ///
  /// In ar, this message translates to:
  /// **'يبحث عن موضعك…'**
  String get statusSearching;

  /// No description provided for @statusListening.
  ///
  /// In ar, this message translates to:
  /// **'يستمع…'**
  String get statusListening;

  /// No description provided for @statusFinishing.
  ///
  /// In ar, this message translates to:
  /// **'ينهي تحليل آخر مقطع…'**
  String get statusFinishing;

  /// No description provided for @statusConnecting.
  ///
  /// In ar, this message translates to:
  /// **'يتصل…'**
  String get statusConnecting;

  /// No description provided for @elsewhereAsk.
  ///
  /// In ar, this message translates to:
  /// **'أنت تتلو من {surah}، الآية {ayah}. ننتقل إليها؟'**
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
  /// **'ربما هنا ({percent}%)، واصل التلاوة…'**
  String placeGuess(int percent);

  /// No description provided for @notPlacedYet.
  ///
  /// In ar, this message translates to:
  /// **'لم نجد موضعك بعد، واصل التلاوة…'**
  String get notPlacedYet;

  /// No description provided for @startToShowText.
  ///
  /// In ar, this message translates to:
  /// **'اضغط على الميكروفون وابدأ التلاوة.'**
  String get startToShowText;

  /// No description provided for @hideText.
  ///
  /// In ar, this message translates to:
  /// **'إخفاء النص'**
  String get hideText;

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
  /// **'الحروف'**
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
  /// **'اضغط على أي كلمة لتسمع تلاوتك.'**
  String get tapWordHint;

  /// No description provided for @followTapHint.
  ///
  /// In ar, this message translates to:
  /// **'اضغط مطوّلًا على كلمة لعرض خيارات الآية'**
  String get followTapHint;

  /// No description provided for @stopTitle.
  ///
  /// In ar, this message translates to:
  /// **'إيقاف التلاوة؟'**
  String get stopTitle;

  /// No description provided for @stopBody.
  ///
  /// In ar, this message translates to:
  /// **'سيتوقف الاستماع إلى تلاوتك.'**
  String get stopBody;

  /// No description provided for @keepReciting.
  ///
  /// In ar, this message translates to:
  /// **'أكمل التلاوة'**
  String get keepReciting;

  /// No description provided for @summaryTitle.
  ///
  /// In ar, this message translates to:
  /// **'نتيجة التسميع'**
  String get summaryTitle;

  /// No description provided for @summaryWords.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =0{لم نسمع كلمات} =1{كلمة واحدة} =2{كلمتان} few{{count} كلمات} other{{count} كلمة}}'**
  String summaryWords(int count);

  /// No description provided for @summaryMistakes.
  ///
  /// In ar, this message translates to:
  /// **'ما يحتاج إلى مراجعة'**
  String get summaryMistakes;

  /// No description provided for @summaryNoMistakes.
  ///
  /// In ar, this message translates to:
  /// **'لم نجد أي أخطاء، أحسنت!'**
  String get summaryNoMistakes;

  /// No description provided for @summaryNothing.
  ///
  /// In ar, this message translates to:
  /// **'لم نسمع شيئًا بعد.'**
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
  /// **'خطأ في الحروف'**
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
  /// **'الحروف صحيحة، لكن أخطأت في التشكيل.'**
  String get helpTashkeel;

  /// No description provided for @helpLetter.
  ///
  /// In ar, this message translates to:
  /// **'سمع التطبيق حروف مختلفة.'**
  String get helpLetter;

  /// No description provided for @helpMissing.
  ///
  /// In ar, this message translates to:
  /// **'لم نسمع هذه الكلمة منك.'**
  String get helpMissing;

  /// No description provided for @helpExtra.
  ///
  /// In ar, this message translates to:
  /// **'سمع التطبيق كلامًا خارجًا عن نص الآية بين كلمتين.'**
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
  /// **'ما سمعه التطبيق'**
  String get heardFromYou;

  /// No description provided for @correctWays.
  ///
  /// In ar, this message translates to:
  /// **'الأوجه الصحيحة لهذه الكلمة'**
  String get correctWays;

  /// No description provided for @confidence.
  ///
  /// In ar, this message translates to:
  /// **'نسبة التأكد: {percent}%'**
  String confidence(String percent);

  /// No description provided for @playWord.
  ///
  /// In ar, this message translates to:
  /// **'الكلمة بصوتك'**
  String get playWord;

  /// No description provided for @playPhrase.
  ///
  /// In ar, this message translates to:
  /// **'المقطع كاملًا'**
  String get playPhrase;

  /// No description provided for @reciterUnavailable.
  ///
  /// In ar, this message translates to:
  /// **'صوت القارئ غير متاح الآن. تحقّق من اتصالك بالإنترنت.'**
  String get reciterUnavailable;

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
  /// **'اضغط على الميكروفون واتلُ بضع كلمات.'**
  String get findPrompt;

  /// No description provided for @findSearching.
  ///
  /// In ar, this message translates to:
  /// **'يبحث عن الآية…'**
  String get findSearching;

  /// No description provided for @findListening.
  ///
  /// In ar, this message translates to:
  /// **'اتلُ بضع كلمات…'**
  String get findListening;

  /// No description provided for @findPlaces.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{موضع واحد، اضغط عليه لتفتحه} =2{موضعان، اختر أحدهما} few{{count} مواضع، اختر أحدها} many{{count} موضعًا، اختر أحدها} other{{count} موضع، اختر أحدها}}'**
  String findPlaces(int count);

  /// No description provided for @findNone.
  ///
  /// In ar, this message translates to:
  /// **'لم يتعرف التطبيق على ما قرأت. أعد المحاولة بكلمات أكثر.'**
  String get findNone;

  /// No description provided for @findUnsure.
  ///
  /// In ar, this message translates to:
  /// **'ليس هذا ما قرأت؟ أعد المحاولة بكلمات أكثر.'**
  String get findUnsure;

  /// No description provided for @errorConnect.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر الاتصال بالخادم. تحقّق من اتصالك بالإنترنت.'**
  String get errorConnect;

  /// No description provided for @errorServer.
  ///
  /// In ar, this message translates to:
  /// **'خطأ في الخادم: {message}'**
  String errorServer(String message);

  /// No description provided for @errorMic.
  ///
  /// In ar, this message translates to:
  /// **'اسمح للتطبيق باستخدام الميكروفون.'**
  String get errorMic;

  /// No description provided for @errorMicBusy.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر تشغيل الميكروفون.'**
  String get errorMicBusy;

  /// No description provided for @errorFirstLoad.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر تحميل المصحف. يحتاج التطبيق إلى الإنترنت لتحميل المصحف.'**
  String get errorFirstLoad;

  /// No description provided for @retry.
  ///
  /// In ar, this message translates to:
  /// **'أعد المحاولة'**
  String get retry;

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

  /// No description provided for @pageLook.
  ///
  /// In ar, this message translates to:
  /// **'مظهر الصفحة'**
  String get pageLook;

  /// No description provided for @pageColors.
  ///
  /// In ar, this message translates to:
  /// **'ألوان التجويد'**
  String get pageColors;

  /// No description provided for @pageColorsHelp.
  ///
  /// In ar, this message translates to:
  /// **'إخفاء وإظهار ألوان التجويد'**
  String get pageColorsHelp;

  /// No description provided for @pageFrame.
  ///
  /// In ar, this message translates to:
  /// **'الإطار ومفتاح الألوان'**
  String get pageFrame;

  /// No description provided for @pageFrameHelp.
  ///
  /// In ar, this message translates to:
  /// **'إظهار أو إخفاؤه إطار المصحف'**
  String get pageFrameHelp;

  /// No description provided for @pageMargins.
  ///
  /// In ar, this message translates to:
  /// **'هوامش الصفحة'**
  String get pageMargins;

  /// No description provided for @pageMarginsHelp.
  ///
  /// In ar, this message translates to:
  /// **'إظهار الهامش الأبيض حول النص، أو إخفاؤه لتكبير الكلمات'**
  String get pageMarginsHelp;

  /// No description provided for @pageWarmth.
  ///
  /// In ar, this message translates to:
  /// **'درجة الاصفرار'**
  String get pageWarmth;

  /// No description provided for @pageWarmthHelp.
  ///
  /// In ar, this message translates to:
  /// **'خلفية بلون دافئ ومريح للعين'**
  String get pageWarmthHelp;

  /// No description provided for @textLookTitle.
  ///
  /// In ar, this message translates to:
  /// **'لون الصفحة'**
  String get textLookTitle;

  /// No description provided for @textLookApp.
  ///
  /// In ar, this message translates to:
  /// **'كالتطبيق'**
  String get textLookApp;

  /// No description provided for @textLookWarm.
  ///
  /// In ar, this message translates to:
  /// **'دافئ'**
  String get textLookWarm;

  /// No description provided for @otherButtons.
  ///
  /// In ar, this message translates to:
  /// **'أزرار أخرى'**
  String get otherButtons;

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
  /// **'عند البدء والإيقاف وعند إيجاد موضعك'**
  String get hapticsHelp;

  /// No description provided for @sounds.
  ///
  /// In ar, this message translates to:
  /// **'صوت البدء والإيقاف'**
  String get sounds;

  /// No description provided for @soundsHelp.
  ///
  /// In ar, this message translates to:
  /// **'صوت خفيف هادئ عند بدء التلاوة وإيقافها'**
  String get soundsHelp;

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

  /// No description provided for @licenses.
  ///
  /// In ar, this message translates to:
  /// **'التراخيص'**
  String get licenses;

  /// No description provided for @licensesHelp.
  ///
  /// In ar, this message translates to:
  /// **'المصادر والأدوات المستخدمة في التطبيق'**
  String get licensesHelp;

  /// No description provided for @countsTitle.
  ///
  /// In ar, this message translates to:
  /// **'ما سمعه التطبيق حتى الآن'**
  String get countsTitle;

  /// No description provided for @setupStart.
  ///
  /// In ar, this message translates to:
  /// **'ابدأ'**
  String get setupStart;

  /// No description provided for @errorNeedsServer.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر الوصول إلى خادم كشف الأخطاء. تحقّق من اتصالك بالإنترنت، أو اتلُ بالتتبّع فقط.'**
  String get errorNeedsServer;

  /// No description provided for @followInstead.
  ///
  /// In ar, this message translates to:
  /// **'التتبّع فقط'**
  String get followInstead;

  /// No description provided for @errorEarLoading.
  ///
  /// In ar, this message translates to:
  /// **'تجهيز التتبّع ({percent}%)، ابدأ بعد لحظات.'**
  String errorEarLoading(int percent);

  /// No description provided for @errorEarFailed.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر تجهيز التتبّع. تحقّق من الإنترنت وحاول مجددًا.'**
  String get errorEarFailed;

  /// No description provided for @errorEarSlow.
  ///
  /// In ar, this message translates to:
  /// **'يحتاج جهازك إلى الإنترنت لتشغيل ميزة تتبّع التلاوة. تحقّق من اتصالك بالإنترنت وأعد المحاولة.'**
  String get errorEarSlow;

  /// No description provided for @statusLoadingModel.
  ///
  /// In ar, this message translates to:
  /// **'جارٍ التجهيز…'**
  String get statusLoadingModel;

  /// No description provided for @homeTitle.
  ///
  /// In ar, this message translates to:
  /// **'الرئيسية'**
  String get homeTitle;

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
  /// **'كشف الأخطاء متوقف، تتبّع فقط'**
  String get mistakesOffHint;

  /// No description provided for @memorizeTapHint.
  ///
  /// In ar, this message translates to:
  /// **'اضغط على الميكروفون واتلُ'**
  String get memorizeTapHint;

  /// No description provided for @peekHint.
  ///
  /// In ar, this message translates to:
  /// **'اضغط مطولًا على كلمة مخفية لتراها'**
  String get peekHint;

  /// No description provided for @signIn.
  ///
  /// In ar, this message translates to:
  /// **'سجّل الدخول'**
  String get signIn;

  /// No description provided for @signInGoogle.
  ///
  /// In ar, this message translates to:
  /// **'المتابعة باستخدام Google'**
  String get signInGoogle;

  /// No description provided for @signingIn.
  ///
  /// In ar, this message translates to:
  /// **'جارٍ تسجيل الدخول…'**
  String get signingIn;

  /// No description provided for @signInFailed.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر تسجيل الدخول. تحقّق من الإنترنت وأعد المحاولة.'**
  String get signInFailed;

  /// No description provided for @signInUnavailable.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل الدخول غير متاح في هذه النسخة.'**
  String get signInUnavailable;

  /// No description provided for @deviceAskTitlePhone.
  ///
  /// In ar, this message translates to:
  /// **'حسابك مفتوح على هاتف آخر'**
  String get deviceAskTitlePhone;

  /// No description provided for @deviceAskTitleWeb.
  ///
  /// In ar, this message translates to:
  /// **'حسابك مفتوح في متصفح آخر'**
  String get deviceAskTitleWeb;

  /// No description provided for @deviceAskBody.
  ///
  /// In ar, this message translates to:
  /// **'يُفتح الحساب على هاتف واحد ومتصفح واحد في الوقت نفسه. إن تابعت هنا، يُسجَّل خروجك من الجهاز الآخر.'**
  String get deviceAskBody;

  /// No description provided for @deviceContinue.
  ///
  /// In ar, this message translates to:
  /// **'تابع هنا'**
  String get deviceContinue;

  /// No description provided for @deviceOffline.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر ذلك الآن. تأكّد من اتصالك بالإنترنت ثم أعد المحاولة.'**
  String get deviceOffline;

  /// No description provided for @deviceReplacedTitle.
  ///
  /// In ar, this message translates to:
  /// **'سُجِّل خروجك من هذا الجهاز'**
  String get deviceReplacedTitle;

  /// No description provided for @deviceReplacedBody.
  ///
  /// In ar, this message translates to:
  /// **'فُتح حسابك على جهاز آخر، والحساب يُفتح على هاتف واحد ومتصفح واحد في الوقت نفسه. سجّل الدخول من جديد لتتابع هنا.'**
  String get deviceReplacedBody;

  /// No description provided for @webAndroidTitle.
  ///
  /// In ar, this message translates to:
  /// **'تلقين على Google Play'**
  String get webAndroidTitle;

  /// No description provided for @webAndroidBody.
  ///
  /// In ar, this message translates to:
  /// **'على هاتف أندرويد، حمّل تطبيق تلقين من Google Play: يتابع تلاوتك على هاتفك نفسه، وبأداء أفضل.'**
  String get webAndroidBody;

  /// No description provided for @webAndroidButton.
  ///
  /// In ar, this message translates to:
  /// **'حمّل التطبيق من Google Play'**
  String get webAndroidButton;

  /// No description provided for @fullScreen.
  ///
  /// In ar, this message translates to:
  /// **'ملء الشاشة'**
  String get fullScreen;

  /// No description provided for @mutTitle.
  ///
  /// In ar, this message translates to:
  /// **'المتشابهات'**
  String get mutTitle;

  /// No description provided for @mutCardHelp.
  ///
  /// In ar, this message translates to:
  /// **'آيات تتشابه ألفاظها، وما يفرّق بينها'**
  String get mutCardHelp;

  /// No description provided for @mutHelp.
  ///
  /// In ar, this message translates to:
  /// **'آيات تتشابه ألفاظها فيخلط بينها الحافظ. الكلمات التي تختلف ملوّنة، ولمسة على آية تفتحها في المصحف.'**
  String get mutHelp;

  /// No description provided for @mutSurah.
  ///
  /// In ar, this message translates to:
  /// **'السورة'**
  String get mutSurah;

  /// No description provided for @mutReview.
  ///
  /// In ar, this message translates to:
  /// **'وضع المراجعة'**
  String get mutReview;

  /// No description provided for @mutReviewHelp.
  ///
  /// In ar, this message translates to:
  /// **'تُخفى المتشابهات حتى تتذكرها بنفسك'**
  String get mutReviewHelp;

  /// No description provided for @mutWholeSurah.
  ///
  /// In ar, this message translates to:
  /// **'كل متشابهات سورة {name}'**
  String mutWholeSurah(String name);

  /// No description provided for @mutNone.
  ///
  /// In ar, this message translates to:
  /// **'لا متشابهات مسجّلة هنا.'**
  String get mutNone;

  /// No description provided for @mutShow.
  ///
  /// In ar, this message translates to:
  /// **'اعرض المتشابهات ({count})'**
  String mutShow(int count);

  /// No description provided for @mutAyahRange.
  ///
  /// In ar, this message translates to:
  /// **'الآيات {from}–{to}'**
  String mutAyahRange(int from, int to);

  /// No description provided for @mutAyahPart.
  ///
  /// In ar, this message translates to:
  /// **'من الآية {ayah}'**
  String mutAyahPart(int ayah);

  /// No description provided for @mutAyahRangePart.
  ///
  /// In ar, this message translates to:
  /// **'من الآيات {from}–{to}'**
  String mutAyahRangePart(int from, int to);

  /// No description provided for @mutAction.
  ///
  /// In ar, this message translates to:
  /// **'المتشابهات ({count})'**
  String mutAction(int count);

  /// No description provided for @mutNoneAyah.
  ///
  /// In ar, this message translates to:
  /// **'لا متشابهات مسجّلة لهذه الآية'**
  String get mutNoneAyah;

  /// No description provided for @mutCredit.
  ///
  /// In ar, this message translates to:
  /// **'المصدر: بيانات Quran_Mutashabihat_Data من Waqar144 (رخصة CC0)، مبنية على عمل القارئ إدريس العاصم رحمه الله. هي على عدّ حفص، ونُقلت إلى ترقيم ورش ونصّه في تلقين؛ فما يختلف بين الروايتين قد يحتاج مراجعة.'**
  String get mutCredit;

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
  /// **'يحذف حسابك وكل ما فيه نهائيًا.'**
  String get deleteAccountHelp;

  /// No description provided for @deleteAccountTitle.
  ///
  /// In ar, this message translates to:
  /// **'حذف حسابك؟'**
  String get deleteAccountTitle;

  /// No description provided for @deleteAccountBody.
  ///
  /// In ar, this message translates to:
  /// **'هل أنت متأكد من حذف حسابك؟ سيُحذف حسابك وجميع بياناتك نهائيًا، ولا يمكن التراجع عن ذلك.'**
  String get deleteAccountBody;

  /// No description provided for @deleteAction.
  ///
  /// In ar, this message translates to:
  /// **'احذف'**
  String get deleteAction;

  /// No description provided for @accountDeleted.
  ///
  /// In ar, this message translates to:
  /// **'تم حذف الحساب.'**
  String get accountDeleted;

  /// No description provided for @deleteFailed.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر حذف الحساب. تحقّق من الإنترنت وأعد المحاولة.'**
  String get deleteFailed;

  /// No description provided for @statsTitle.
  ///
  /// In ar, this message translates to:
  /// **'إحصائياتك'**
  String get statsTitle;

  /// No description provided for @statsSignIn.
  ///
  /// In ar, this message translates to:
  /// **'سجّل الدخول لمتابعة وقت تلاوتك والآيات التي قرأتها وأيام التزامك.'**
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
  /// **'اليوم محسوب في سلسلتك'**
  String get streakDone;

  /// No description provided for @streakKeep.
  ///
  /// In ar, this message translates to:
  /// **'اتلُ ولو آية واحدة كل يوم للحفاظ على استمرارية سلسلتك'**
  String get streakKeep;

  /// No description provided for @streakStart.
  ///
  /// In ar, this message translates to:
  /// **'ابدأ سلسلتك بتلاوة القرآن'**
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

  /// No description provided for @statsByJuz.
  ///
  /// In ar, this message translates to:
  /// **'الأجزاء'**
  String get statsByJuz;

  /// No description provided for @statsByHizb.
  ///
  /// In ar, this message translates to:
  /// **'الأحزاب'**
  String get statsByHizb;

  /// No description provided for @statsHizbHelp.
  ///
  /// In ar, this message translates to:
  /// **'يتدرّج لون الحزب بحسب مقدار تلاوتك منه'**
  String get statsHizbHelp;

  /// No description provided for @statsHizbN.
  ///
  /// In ar, this message translates to:
  /// **'الحزب {hizb}: {percent}%'**
  String statsHizbN(int hizb, String percent);

  /// No description provided for @statsJuzHelp.
  ///
  /// In ar, this message translates to:
  /// **'يتدرّج لون الجزء بحسب مقدار تلاوتك منه'**
  String get statsJuzHelp;

  /// No description provided for @statsJuzN.
  ///
  /// In ar, this message translates to:
  /// **'الجزء {juz}: {percent}%'**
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
  /// **'حدّد هدفك اليومي مع التذكير'**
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

  /// No description provided for @wirdCustom.
  ///
  /// In ar, this message translates to:
  /// **'عدد آخر'**
  String get wirdCustom;

  /// No description provided for @wirdCustomTitle.
  ///
  /// In ar, this message translates to:
  /// **'هدف من اختيارك'**
  String get wirdCustomTitle;

  /// No description provided for @wirdCustomMinutes.
  ///
  /// In ar, this message translates to:
  /// **'كم دقيقة كل يوم؟'**
  String get wirdCustomMinutes;

  /// No description provided for @wirdHizbs.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{حزب واحد} =2{حزبان} few{{count} أحزاب} many{{count} حزبًا} other{{count} حزب}}'**
  String wirdHizbs(int count);

  /// No description provided for @wirdJuzs.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{جزء واحد} =2{جزءان} few{{count} أجزاء} many{{count} جزءًا} other{{count} جزء}}'**
  String wirdJuzs(int count);

  /// No description provided for @wirdOfHizbs.
  ///
  /// In ar, this message translates to:
  /// **'{done} من {goal, plural, =1{حزب واحد} =2{حزبين} few{{goal} أحزاب} many{{goal} حزبًا} other{{goal} حزب}}'**
  String wirdOfHizbs(String done, int goal);

  /// No description provided for @wirdOfJuzs.
  ///
  /// In ar, this message translates to:
  /// **'{done} من {goal, plural, =1{جزء واحد} =2{جزأين} few{{goal} أجزاء} many{{goal} جزءًا} other{{goal} جزء}}'**
  String wirdOfJuzs(String done, int goal);

  /// No description provided for @wirdCustomHizbs.
  ///
  /// In ar, this message translates to:
  /// **'كم حزبًا كل يوم؟'**
  String get wirdCustomHizbs;

  /// No description provided for @wirdCustomJuzs.
  ///
  /// In ar, this message translates to:
  /// **'كم جزءًا كل يوم؟'**
  String get wirdCustomJuzs;

  /// No description provided for @wirdCustomPages.
  ///
  /// In ar, this message translates to:
  /// **'كم صفحة كل يوم؟'**
  String get wirdCustomPages;

  /// No description provided for @wirdCustomAyahs.
  ///
  /// In ar, this message translates to:
  /// **'كم آية كل يوم؟'**
  String get wirdCustomAyahs;

  /// No description provided for @wirdCustomRange.
  ///
  /// In ar, this message translates to:
  /// **'من 1 إلى {most}'**
  String wirdCustomRange(int most);

  /// No description provided for @wirdMarkHint.
  ///
  /// In ar, this message translates to:
  /// **'هل قرأت وردك دون استخدام الميكروفون؟'**
  String get wirdMarkHint;

  /// No description provided for @wirdMark.
  ///
  /// In ar, this message translates to:
  /// **'لقد أتممت وردي'**
  String get wirdMark;

  /// No description provided for @wirdMarkedToday.
  ///
  /// In ar, this message translates to:
  /// **'أتممت ورد اليوم'**
  String get wirdMarkedToday;

  /// No description provided for @wirdUnmark.
  ///
  /// In ar, this message translates to:
  /// **'تراجع'**
  String get wirdUnmark;

  /// No description provided for @wirdRemind.
  ///
  /// In ar, this message translates to:
  /// **'ذكّرني بوردي'**
  String get wirdRemind;

  /// No description provided for @wirdRemindHelp.
  ///
  /// In ar, this message translates to:
  /// **'يصلك تذكير يوميًا الساعة {time} لإتمام وردك'**
  String wirdRemindHelp(String time);

  /// No description provided for @wirdRemindTime.
  ///
  /// In ar, this message translates to:
  /// **'وقت التذكير'**
  String get wirdRemindTime;

  /// No description provided for @wirdRemindDenied.
  ///
  /// In ar, this message translates to:
  /// **'الإشعارات غير مفعّلة. فعّلها من إعدادات هاتفك لاستقبال التذكيرات.'**
  String get wirdRemindDenied;

  /// No description provided for @wirdBattery.
  ///
  /// In ar, this message translates to:
  /// **'لضمان وصول التذكيرات، اسمح للتطبيق بالعمل في الخلفية من إعدادات البطارية.'**
  String get wirdBattery;

  /// No description provided for @wirdStop.
  ///
  /// In ar, this message translates to:
  /// **'إيقاف الورد'**
  String get wirdStop;

  /// No description provided for @wirdReminderBody.
  ///
  /// In ar, this message translates to:
  /// **'تذكير بوردك: {goal}. أكمل تلاوتك.'**
  String wirdReminderBody(String goal);

  /// No description provided for @wirdChannel.
  ///
  /// In ar, this message translates to:
  /// **'تذكير الورد'**
  String get wirdChannel;

  /// No description provided for @homeSignInTitle.
  ///
  /// In ar, this message translates to:
  /// **'الحفظ والورد والإحصائيات'**
  String get homeSignInTitle;

  /// No description provided for @homeSignInHelp.
  ///
  /// In ar, this message translates to:
  /// **'سجّل الدخول لإدارة خطط الحفظ والورد اليومي والمزيد'**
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

  /// No description provided for @reviewToday.
  ///
  /// In ar, this message translates to:
  /// **'موعد مراجعتها اليوم: سمّعها من حفظك'**
  String get reviewToday;

  /// No description provided for @reviewLate.
  ///
  /// In ar, this message translates to:
  /// **'فاتك موعد مراجعتها منذ {count, plural, =1{يوم} =2{يومين} few{{count} أيام} many{{count} يومًا} other{{count} يوم}}: سمّعها الآن'**
  String reviewLate(int count);

  /// No description provided for @planLesson.
  ///
  /// In ar, this message translates to:
  /// **'الدرس {n}'**
  String planLesson(int n);

  /// No description provided for @repeatHint.
  ///
  /// In ar, this message translates to:
  /// **'اضغط على الميكروفون وردّد الآيات والنص أمامك. تُحتسب كل مرة تُكملها.'**
  String get repeatHint;

  /// No description provided for @reciteHint.
  ///
  /// In ar, this message translates to:
  /// **'النص مخفي: اضغط على الميكروفون وسمّع الآيات من حفظك.'**
  String get reciteHint;

  /// No description provided for @listenHint.
  ///
  /// In ar, this message translates to:
  /// **'اضغط ▶ في الأسفل واستمع إلى القارئ يتلو الآيات.'**
  String get listenHint;

  /// No description provided for @audioUnavailable.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر تشغيل تلاوة القارئ حاليًا. يمكنك تخطيها أو المحاولة لاحقًا.'**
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
  /// **'المرحلة التالية'**
  String get skipSteps;

  /// No description provided for @stepBack.
  ///
  /// In ar, this message translates to:
  /// **'المرحلة السابقة'**
  String get stepBack;

  /// No description provided for @peekCost.
  ///
  /// In ar, this message translates to:
  /// **'يمكنك إظهار الكلمة بالضغط عليها مطوّلًا، لكن ستخسر نجمة'**
  String get peekCost;

  /// No description provided for @peekLimit.
  ///
  /// In ar, this message translates to:
  /// **'لا يمكنك إظهار أكثر من {count} كلمات. راجع هذه الآيات ثم سمّعها من جديد.'**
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
  /// **'تبقّى للوصول إلى المستوى التالي: {points}'**
  String levelNext(String points);

  /// No description provided for @pointsHow.
  ///
  /// In ar, this message translates to:
  /// **'كل آية تتلوها تمنحك نقطة، وتكسب نقاطًا إضافية بالاستماع والترديد وإكمال الدروس والمراجعات وتحدّيات الحفظ. وكلما جمعت نجومًا أكثر، حصلت على نقاط أكثر.'**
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

  /// No description provided for @badgeAyahs100.
  ///
  /// In ar, this message translates to:
  /// **'مئة آية'**
  String get badgeAyahs100;

  /// No description provided for @badgeAyahs100Why.
  ///
  /// In ar, this message translates to:
  /// **'حفظت مئة آية في دروسك'**
  String get badgeAyahs100Why;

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
  /// **'ثلاثين يومًا من التلاوة دون انقطاع'**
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
  /// **'سجّل الدخول لبدء خطة حفظك: استمع، ردّد، ثم سمّع.'**
  String get plansSignIn;

  /// No description provided for @planStart.
  ///
  /// In ar, this message translates to:
  /// **'ابدأ خطة الحفظ'**
  String get planStart;

  /// No description provided for @planStartHelp.
  ///
  /// In ar, this message translates to:
  /// **'استمع، ردّد، ثم سمّع'**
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
  /// **'هل تريد حذف الخطة وتقدّمك فيها؟'**
  String get planDeleteAsk;

  /// No description provided for @planLessonsOf.
  ///
  /// In ar, this message translates to:
  /// **'الدروس المنجزة: {done} من {total}'**
  String planLessonsOf(int done, int total);

  /// No description provided for @planLate.
  ///
  /// In ar, this message translates to:
  /// **'انتهت مدة التحدي يوم {date}، أكملها الآن'**
  String planLate(String date);

  /// No description provided for @planDaysLeft.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =0{اليوم آخر يوم} =1{بقي يوم واحد} =2{بقي يومان} few{بقي {count} أيام} many{بقي {count} يومًا} other{بقي {count} يوم}}'**
  String planDaysLeft(int count);

  /// No description provided for @planFinished.
  ///
  /// In ar, this message translates to:
  /// **'أتممت الخطة'**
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

  /// No description provided for @presetMulkWeek.
  ///
  /// In ar, this message translates to:
  /// **'سورة الملك'**
  String get presetMulkWeek;

  /// No description provided for @presetKahfMonth.
  ///
  /// In ar, this message translates to:
  /// **'سورة الكهف'**
  String get presetKahfMonth;

  /// No description provided for @presetYasinWeeks.
  ///
  /// In ar, this message translates to:
  /// **'سورة يس'**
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

  /// No description provided for @planSurah.
  ///
  /// In ar, this message translates to:
  /// **'السورة'**
  String get planSurah;

  /// No description provided for @planScopeSurah.
  ///
  /// In ar, this message translates to:
  /// **'سورة'**
  String get planScopeSurah;

  /// No description provided for @planScopeJuz.
  ///
  /// In ar, this message translates to:
  /// **'جزء'**
  String get planScopeJuz;

  /// No description provided for @planScopeSurahs.
  ///
  /// In ar, this message translates to:
  /// **'عدة سور'**
  String get planScopeSurahs;

  /// No description provided for @planScopeJuzs.
  ///
  /// In ar, this message translates to:
  /// **'عدة أجزاء'**
  String get planScopeJuzs;

  /// No description provided for @planJuz.
  ///
  /// In ar, this message translates to:
  /// **'الجزء'**
  String get planJuz;

  /// No description provided for @planFromSurah.
  ///
  /// In ar, this message translates to:
  /// **'من سورة'**
  String get planFromSurah;

  /// No description provided for @planToSurah.
  ///
  /// In ar, this message translates to:
  /// **'إلى سورة'**
  String get planToSurah;

  /// No description provided for @planFromJuz.
  ///
  /// In ar, this message translates to:
  /// **'من الجزء'**
  String get planFromJuz;

  /// No description provided for @planToJuz.
  ///
  /// In ar, this message translates to:
  /// **'إلى الجزء'**
  String get planToJuz;

  /// No description provided for @planJuzBack.
  ///
  /// In ar, this message translates to:
  /// **'ابدأ من آخر الجزء'**
  String get planJuzBack;

  /// No description provided for @planJuzBackHelp.
  ///
  /// In ar, this message translates to:
  /// **'السور الأخيرة أولًا، وكل سورة من أولها'**
  String get planJuzBackHelp;

  /// No description provided for @planScopeHizb.
  ///
  /// In ar, this message translates to:
  /// **'حزب'**
  String get planScopeHizb;

  /// No description provided for @planScopeHizbs.
  ///
  /// In ar, this message translates to:
  /// **'عدة أحزاب'**
  String get planScopeHizbs;

  /// No description provided for @planHizb.
  ///
  /// In ar, this message translates to:
  /// **'الحزب'**
  String get planHizb;

  /// No description provided for @planFromHizb.
  ///
  /// In ar, this message translates to:
  /// **'من الحزب'**
  String get planFromHizb;

  /// No description provided for @planToHizb.
  ///
  /// In ar, this message translates to:
  /// **'إلى الحزب'**
  String get planToHizb;

  /// No description provided for @planHizbBack.
  ///
  /// In ar, this message translates to:
  /// **'ابدأ من آخر الحزب'**
  String get planHizbBack;

  /// No description provided for @planHizbRange.
  ///
  /// In ar, this message translates to:
  /// **'من الحزب {from} إلى الحزب {to}'**
  String planHizbRange(int from, int to);

  /// No description provided for @planSurahRange.
  ///
  /// In ar, this message translates to:
  /// **'من سورة {from} إلى سورة {to}'**
  String planSurahRange(String from, String to);

  /// No description provided for @planJuzRange.
  ///
  /// In ar, this message translates to:
  /// **'من الجزء {from} إلى الجزء {to}'**
  String planJuzRange(int from, int to);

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

  /// No description provided for @planPaceKept.
  ///
  /// In ar, this message translates to:
  /// **'الدروس التي أتممتها تبقى كما هي، والإيقاع الجديد يبدأ من الدرس القادم.'**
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
  /// **'اتلُ من هذه الآية'**
  String get reciteFromHere;

  /// No description provided for @deleteServerFailed.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر الحذف. تحقّق من اتصالك بالإنترنت وحاول مجددًا.'**
  String get deleteServerFailed;

  /// No description provided for @shareSwitch.
  ///
  /// In ar, this message translates to:
  /// **'مشاركة تلاواتي'**
  String get shareSwitch;

  /// No description provided for @shareSwitchHelp.
  ///
  /// In ar, this message translates to:
  /// **'لتطوير وتحسين نموذج الذكاء الاصطناعي.'**
  String get shareSwitchHelp;

  /// No description provided for @shareSwitchHelpGuest.
  ///
  /// In ar, this message translates to:
  /// **'تُرسل دون بياناتك الشخصية.'**
  String get shareSwitchHelpGuest;

  /// No description provided for @aboutYouTitle.
  ///
  /// In ar, this message translates to:
  /// **'عنك (اختياري)'**
  String get aboutYouTitle;

  /// No description provided for @aboutYouHelp.
  ///
  /// In ar, this message translates to:
  /// **'يساعدنا في مراجعة البيانات وتدريب وتحسين النموذج.'**
  String get aboutYouHelp;

  /// No description provided for @publishSwitch.
  ///
  /// In ar, this message translates to:
  /// **'النشر في مجموعة بيانات مفتوحة'**
  String get publishSwitch;

  /// No description provided for @publishSwitchHelp.
  ///
  /// In ar, this message translates to:
  /// **'بشكل مجهول، لمساعدة الباحثين والعاملين على مشاريع قرآنية وإسلامية.'**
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
  /// **'أعرف الأحكام'**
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
  /// **'اطلب حذف التلاوات التي شاركتها'**
  String get deleteShared;

  /// No description provided for @contactDeleteShared.
  ///
  /// In ar, this message translates to:
  /// **'أريد حذف التلاوات التي شاركتها.\n\nمعرّف نسخة التطبيق: {id}'**
  String contactDeleteShared(String id);

  /// No description provided for @deleteAlsoShared.
  ///
  /// In ar, this message translates to:
  /// **'احذف أيضًا التلاوات التي شاركتها'**
  String get deleteAlsoShared;

  /// No description provided for @deleteAlsoSharedHelp.
  ///
  /// In ar, this message translates to:
  /// **'تساعد مشاركة تلاوتك على تحسين دقة نموذج الذكاء الاصطناعي.'**
  String get deleteAlsoSharedHelp;

  /// No description provided for @bookmarks.
  ///
  /// In ar, this message translates to:
  /// **'العلامات'**
  String get bookmarks;

  /// No description provided for @bookmarkAyah.
  ///
  /// In ar, this message translates to:
  /// **'احفظ هذه الآية'**
  String get bookmarkAyah;

  /// No description provided for @bookmarkedAyah.
  ///
  /// In ar, this message translates to:
  /// **'محفوظة (اضغط لإزالتها)'**
  String get bookmarkedAyah;

  /// No description provided for @bookmarkPage.
  ///
  /// In ar, this message translates to:
  /// **'احفظ هذه الصفحة'**
  String get bookmarkPage;

  /// No description provided for @bookmarkedPage.
  ///
  /// In ar, this message translates to:
  /// **'الصفحة محفوظة (اضغط لإزالتها)'**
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
  /// **'لا تُظهره مرة أخرى'**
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
  /// **'داوم على تلاوة القرآن، وتابع عدد أيام التزامك ومدة قراءتك'**
  String get streakGuestHelp;

  /// No description provided for @licensesCount.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{ترخيص واحد} =2{ترخيصان} few{{count} تراخيص} many{{count} ترخيصًا} other{{count} ترخيص}}'**
  String licensesCount(int count);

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

  /// No description provided for @updateRequired.
  ///
  /// In ar, this message translates to:
  /// **'هذا الإصدار من تلقين لم يعد يعمل. حدّث التطبيق لتتابع استعماله.'**
  String get updateRequired;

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
  /// **'سرعة التلاوة'**
  String get playSpeed;

  /// No description provided for @lessonPaused.
  ///
  /// In ar, this message translates to:
  /// **'متوقف. اضغط على الميكروفون للمتابعة.'**
  String get lessonPaused;

  /// No description provided for @lessonSkipped.
  ///
  /// In ar, this message translates to:
  /// **'أكمل تسميع الكلمات والآيات المتبقية لإنهاء الدرس.'**
  String get lessonSkipped;

  /// No description provided for @startOver.
  ///
  /// In ar, this message translates to:
  /// **'من البداية'**
  String get startOver;

  /// No description provided for @bookmarkRename.
  ///
  /// In ar, this message translates to:
  /// **'تسمية العلامة'**
  String get bookmarkRename;

  /// No description provided for @bookmarkNameHint.
  ///
  /// In ar, this message translates to:
  /// **'مثلًا: الورد اليومي'**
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
  /// **'لا توجد صفحات محفوظة بعد.'**
  String get bookmarksEmptyPages;

  /// No description provided for @bookmarksEmptyPagesHome.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد صفحات محفوظة بعد.'**
  String get bookmarksEmptyPagesHome;

  /// No description provided for @bookmarksEmptyAyahs.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد آيات محفوظة بعد.'**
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
  /// **'كم مرة تستمع إلى القارئ، وكم مرة يكرّر كل آية، وكم مرة تردّد، في كل درس.'**
  String get planPracticeHelp;

  /// No description provided for @planReadyHelp.
  ///
  /// In ar, this message translates to:
  /// **'ابدأ بضغطة واحدة.'**
  String get planReadyHelp;

  /// No description provided for @planWhat.
  ///
  /// In ar, this message translates to:
  /// **'ماذا تريد أن تحفظ؟'**
  String get planWhat;

  /// No description provided for @planHowMuch.
  ///
  /// In ar, this message translates to:
  /// **'كم تحفظ كل يوم؟'**
  String get planHowMuch;

  /// No description provided for @planHowMuchHelp.
  ///
  /// In ar, this message translates to:
  /// **'عدد الآيات أو الصفحات كل يوم، أو الأيام التي تتمّها فيها.'**
  String get planHowMuchHelp;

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

  /// No description provided for @presetJuzAmmaAbout.
  ///
  /// In ar, this message translates to:
  /// **'من سورة الناس إلى سورة النبأ، القصيرة أولًا.'**
  String get presetJuzAmmaAbout;

  /// No description provided for @presetMulkAbout.
  ///
  /// In ar, this message translates to:
  /// **'سورة الملك كاملة، صفحة كل يوم.'**
  String get presetMulkAbout;

  /// No description provided for @presetKahfAbout.
  ///
  /// In ar, this message translates to:
  /// **'سورة الكهف كاملة، صفحة كل يوم.'**
  String get presetKahfAbout;

  /// No description provided for @presetYasinAbout.
  ///
  /// In ar, this message translates to:
  /// **'سورة يس كاملة، صفحة كل يوم.'**
  String get presetYasinAbout;

  /// No description provided for @presetBaqaraAbout.
  ///
  /// In ar, this message translates to:
  /// **'سورة البقرة على مهل، صفحة كل يوم.'**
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
  /// **'لا تتردد في مراسلتنا.'**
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
  /// **'أدخل بريد إلكتروني صحيح.'**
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
  /// **'ما الذي حدث؟ أخبرنا بالمشكلة التي واجهتك.'**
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
  /// **'شكرًا لتواصلك معنا، تم استلام رسالتك.'**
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
  /// **'تعذّر الإرسال. تحقّق من الإنترنت وأعد المحاولة.'**
  String get contactNoConnection;

  /// No description provided for @errorQuiet.
  ///
  /// In ar, this message translates to:
  /// **'انتهت الجلسة بسبب عدم النشاط.'**
  String get errorQuiet;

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
  /// **'العادية'**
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
  /// **'جرّب ميزة كشف الأخطاء مجانًا لمدة {days} أيام، نحو {words} كلمة في اليوم.'**
  String subTrialOffer(int days, int words);

  /// No description provided for @subTrialOver.
  ///
  /// In ar, this message translates to:
  /// **'انتهت فترتك التجريبية. اشترك في إحدى الباقات للمتابعة.'**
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
  /// **'سجّل الدخول للاطّلاع على اشتراكك.'**
  String get subSignIn;

  /// No description provided for @subPrice.
  ///
  /// In ar, this message translates to:
  /// **'{price} دج / الشهر'**
  String subPrice(int price);

  /// No description provided for @subOnWebsite.
  ///
  /// In ar, this message translates to:
  /// **'الاشتراك في الباقات يكون من موقعنا بنفس حسابك، ثم اضغط «تحديث» هنا:'**
  String get subOnWebsite;

  /// No description provided for @subOnWebsiteLater.
  ///
  /// In ar, this message translates to:
  /// **'وعند فتح الاشتراكات، يكون الاشتراك من موقعنا بنفس حسابك:'**
  String get subOnWebsiteLater;

  /// No description provided for @subSubscribe.
  ///
  /// In ar, this message translates to:
  /// **'اشترك'**
  String get subSubscribe;

  /// No description provided for @subPaySoon.
  ///
  /// In ar, this message translates to:
  /// **'الباقات مجانية حاليًا بمناسبة إطلاق التطبيق، وستصبح باشتراك شهري لاحقًا لتغطية تكاليف الخوادم ودعم الفريق لمواصلة تطوير التطبيق وتحسينه.'**
  String get subPaySoon;

  /// No description provided for @subYours.
  ///
  /// In ar, this message translates to:
  /// **'باقتك'**
  String get subYours;

  /// No description provided for @subCheckingDown.
  ///
  /// In ar, this message translates to:
  /// **'ميزة كشف الأخطاء غير متاحة حاليًا، ونعمل على إعادتها قريبًا.'**
  String get subCheckingDown;

  /// No description provided for @featMemorization.
  ///
  /// In ar, this message translates to:
  /// **'خطط الحفظ وسلسلة الأيام والإحصائيات'**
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
  /// **'سماع صوتك عند لمس الكلمة'**
  String get featVoiceSession;

  /// No description provided for @featMistakeStats.
  ///
  /// In ar, this message translates to:
  /// **'حفظ أخطائك وإحصائياتها'**
  String get featMistakeStats;

  /// No description provided for @featUnlimited.
  ///
  /// In ar, this message translates to:
  /// **'كشف الأخطاء: غير محدود'**
  String get featUnlimited;

  /// No description provided for @featChallenges.
  ///
  /// In ar, this message translates to:
  /// **'تحدّيات الحفظ: اختبر حفظك، أوائل الصفحات، المتشابهات وغيرها'**
  String get featChallenges;

  /// No description provided for @featFuture.
  ///
  /// In ar, this message translates to:
  /// **'وجميع الميزات القادمة'**
  String get featFuture;

  /// No description provided for @lockedMemorization.
  ///
  /// In ar, this message translates to:
  /// **' خطط الحفظ وسلسلة الأيام والإحصائيات متوفرة ابتداءً من الباقة العادية.'**
  String get lockedMemorization;

  /// No description provided for @lockedSee.
  ///
  /// In ar, this message translates to:
  /// **'عرض الباقات'**
  String get lockedSee;

  /// No description provided for @lockedVoice.
  ///
  /// In ar, this message translates to:
  /// **'سماع تلاوتك متاح من الباقة المتوسطة'**
  String get lockedVoice;

  /// No description provided for @notNow.
  ///
  /// In ar, this message translates to:
  /// **'غير متاح الآن'**
  String get notNow;

  /// No description provided for @lineQueue.
  ///
  /// In ar, this message translates to:
  /// **'أنت رقم {position} في الانتظار (نحو {wait}). تابع تلاوتك، وسنعرض لك الأخطاء إن وجدت فور وصول دورك.'**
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
  /// **'خادم كشف الأخطاء مزدحم الآن، جرّب بعد قليل. يمكنك مواصلة التلاوة دون كشف الأخطاء.'**
  String get offBusy;

  /// No description provided for @offFull.
  ///
  /// In ar, this message translates to:
  /// **'خادم كشف الأخطاء ممتلئ الآن، جرّب بعد قليل. يمكنك مواصلة التلاوة دون كشف الأخطاء. '**
  String get offFull;

  /// No description provided for @offDown.
  ///
  /// In ar, this message translates to:
  /// **'خادم كشف الأخطاء متوقف الآن، جرّب بعد قليل. يمكنك مواصلة التلاوة دون كشف الأخطاء. '**
  String get offDown;

  /// No description provided for @offElsewhere.
  ///
  /// In ar, this message translates to:
  /// **'كشف الأخطاء الآن يتبع أحدث تلاوة لك، يمكنك مواصلة التلاوة.'**
  String get offElsewhere;

  /// No description provided for @offWords.
  ///
  /// In ar, this message translates to:
  /// **'وصلت إلى الحد اليومي لكشف الأخطاء. يتجدد رصيدك {when}، ويمكنك مواصلة التلاوة بدون كشف الأخطاء.'**
  String offWords(String when);

  /// No description provided for @offHours.
  ///
  /// In ar, this message translates to:
  /// **'نفدت ساعاتك لهذا الأسبوع، وتتجدد {when}. يمكنك متابعة التلاوة دون كشف الأخطاء.'**
  String offHours(String when);

  /// No description provided for @offPlan.
  ///
  /// In ar, this message translates to:
  /// **'ميزة كشف الأخطاء غير متاحة في باقتك. يمكنك مواصلة التلاوة دونها.'**
  String get offPlan;

  /// No description provided for @offSignIn.
  ///
  /// In ar, this message translates to:
  /// **'سجّل الدخول لتكشف أخطاءك. يمكنك مواصلة التلاوة.'**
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
  /// **'سجّل الدخول لتكشف أخطاءك'**
  String get needSignIn;

  /// No description provided for @needSignInHelp.
  ///
  /// In ar, this message translates to:
  /// **'التجربة مجانية {days} أيام.'**
  String needSignInHelp(int days);

  /// No description provided for @needSignInPlans.
  ///
  /// In ar, this message translates to:
  /// **'كشف الأخطاء مع الباقات.'**
  String get needSignInPlans;

  /// No description provided for @needPlan.
  ///
  /// In ar, this message translates to:
  /// **'كشف الأخطاء في الباقات'**
  String get needPlan;

  /// No description provided for @mistakesTitle.
  ///
  /// In ar, this message translates to:
  /// **'أخطائي'**
  String get mistakesTitle;

  /// No description provided for @mistakesEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لا أخطاء محفوظة بعد. ستجد هنا أخطاءك لمدة {days} يومًا.'**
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
  /// **'كل أسبوع'**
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
  /// **'ستُحذف كل التسجيلات المحفوظة نهائيًا.'**
  String get mistakesDeleteSure;

  /// No description provided for @mistakesLocked.
  ///
  /// In ar, this message translates to:
  /// **'حفظ أخطائك وسماعها وإحصائياتها متاح في الباقة الاحترافية.'**
  String get mistakesLocked;

  /// No description provided for @mistakesMore.
  ///
  /// In ar, this message translates to:
  /// **'المزيد'**
  String get mistakesMore;

  /// No description provided for @mistakesNeedInternet.
  ///
  /// In ar, this message translates to:
  /// **'كشف الأخطاء يحتاج إلى الإنترنت'**
  String get mistakesNeedInternet;

  /// No description provided for @quotaLow.
  ///
  /// In ar, this message translates to:
  /// **'كشف الأخطاء: {left}'**
  String quotaLow(String left);

  /// No description provided for @newTitle.
  ///
  /// In ar, this message translates to:
  /// **'تلاوة جديدة؟'**
  String get newTitle;

  /// No description provided for @newBody.
  ///
  /// In ar, this message translates to:
  /// **'ستختفي نتيجة التلاوة السابقة. هل رأيتها؟'**
  String get newBody;

  /// No description provided for @newProSaved.
  ///
  /// In ar, this message translates to:
  /// **'أخطاؤك محفوظة في «أخطائي» لتراجعها لاحقًا.'**
  String get newProSaved;

  /// No description provided for @newStart.
  ///
  /// In ar, this message translates to:
  /// **'تلاوة جديدة'**
  String get newStart;

  /// No description provided for @mistakesCardHelp.
  ///
  /// In ar, this message translates to:
  /// **'أخطاءك السابقة وإحصائياتها'**
  String get mistakesCardHelp;

  /// No description provided for @lessonCheckSoon.
  ///
  /// In ar, this message translates to:
  /// **'كشف الأخطاء قريبًا إن شاء الله: نعمل على تحسين نماذجنا.'**
  String get lessonCheckSoon;

  /// No description provided for @lessonNotChecked.
  ///
  /// In ar, this message translates to:
  /// **'لم نكشف الأخطاء هذه المرة. فعّل «الأخطاء» أثناء التسميع إن كانت باقتك تشمله.'**
  String get lessonNotChecked;

  /// No description provided for @lessonClean.
  ///
  /// In ar, this message translates to:
  /// **'سمّعت بلا أخطاء، ما شاء الله.'**
  String get lessonClean;

  /// No description provided for @lessonMistakes.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{خطأ واحد، تراه ملوّنًا في النص.} =2{خطآن، تراهما ملوّنين في النص.} few{{count} أخطاء، تراها ملوّنة في النص.} other{{count} خطأً، تراها ملوّنة في النص.}}'**
  String lessonMistakes(int count);

  /// No description provided for @reportThis.
  ///
  /// In ar, this message translates to:
  /// **'أخطأ التطبيق في الحكم؟'**
  String get reportThis;

  /// No description provided for @reportDone.
  ///
  /// In ar, this message translates to:
  /// **'تم الإبلاغ'**
  String get reportDone;

  /// No description provided for @reportSending.
  ///
  /// In ar, this message translates to:
  /// **'جارٍ إرسال البلاغ…'**
  String get reportSending;

  /// No description provided for @reportWhy.
  ///
  /// In ar, this message translates to:
  /// **'ما الذي حدث؟'**
  String get reportWhy;

  /// No description provided for @reportHeardWrong.
  ///
  /// In ar, this message translates to:
  /// **'قرأتها صحيحة لكنه سمعها خطأ'**
  String get reportHeardWrong;

  /// No description provided for @reportWaqf.
  ///
  /// In ar, this message translates to:
  /// **'لم ينتبه للوقف أو الوصل'**
  String get reportWaqf;

  /// No description provided for @reportAnotherWay.
  ///
  /// In ar, this message translates to:
  /// **'قرأتها بوجه آخر صحيح عند ورش'**
  String get reportAnotherWay;

  /// No description provided for @reportWrongWord.
  ///
  /// In ar, this message translates to:
  /// **'الحكم على كلمة غير التي قرأتها'**
  String get reportWrongWord;

  /// No description provided for @reportNoise.
  ///
  /// In ar, this message translates to:
  /// **'كان هناك ضجيج أو تقطّع في الصوت'**
  String get reportNoise;

  /// No description provided for @reportOther.
  ///
  /// In ar, this message translates to:
  /// **'سبب آخر'**
  String get reportOther;

  /// No description provided for @reportMissed.
  ///
  /// In ar, this message translates to:
  /// **'قرأتها خطأ لكنه عدّها صحيحة'**
  String get reportMissed;

  /// No description provided for @reportNote.
  ///
  /// In ar, this message translates to:
  /// **'ملاحظة (اختيارية)'**
  String get reportNote;

  /// No description provided for @reportSend.
  ///
  /// In ar, this message translates to:
  /// **'أرسل'**
  String get reportSend;

  /// No description provided for @reportWhat.
  ///
  /// In ar, this message translates to:
  /// **'سيتم ارسال التسجيل ليارجعه فريقنا.'**
  String get reportWhat;

  /// No description provided for @reportThanks.
  ///
  /// In ar, this message translates to:
  /// **'شكرًا، وصلنا بلاغك وسنراجعه.'**
  String get reportThanks;

  /// No description provided for @subExtend.
  ///
  /// In ar, this message translates to:
  /// **'مدّد 30 يومًا'**
  String get subExtend;

  /// No description provided for @subUpgrade.
  ///
  /// In ar, this message translates to:
  /// **'انتقل إلى هذه الباقة'**
  String get subUpgrade;

  /// No description provided for @subLater.
  ///
  /// In ar, this message translates to:
  /// **'بعد انتهاء باقتك'**
  String get subLater;

  /// No description provided for @subCredit.
  ///
  /// In ar, this message translates to:
  /// **'نخصم {credit} دج مقابل ما بقي من باقتك، وتبدأ هذه الباقة اليوم لمدة 30 يومًا.'**
  String subCredit(int credit);

  /// No description provided for @subUpgradeHelp.
  ///
  /// In ar, this message translates to:
  /// **'تبدأ هذه الباقة اليوم لمدة 30 يومًا.'**
  String get subUpgradeHelp;

  /// No description provided for @subExtendHelp.
  ///
  /// In ar, this message translates to:
  /// **'تُضاف 30 يومًا بعد أيامك الحالية.'**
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

  /// No description provided for @launchBody.
  ///
  /// In ar, this message translates to:
  /// **'بمناسبة إطلاق تطبيق تلقين، ميزات الحفظ مجانية لفترة محدودة: الخطط، والتحدّيات، وسلسلة الأيام والإحصاءات. وميزات أخرى في الطريق إن شاء الله.'**
  String get launchBody;

  /// No description provided for @launchCardTitle.
  ///
  /// In ar, this message translates to:
  /// **'هدية الإطلاق: ميزات الحفظ مجانًا'**
  String get launchCardTitle;

  /// No description provided for @launchCardBody.
  ///
  /// In ar, this message translates to:
  /// **'احصل عليها مجانًا من هنا.'**
  String get launchCardBody;

  /// No description provided for @launchPlanName.
  ///
  /// In ar, this message translates to:
  /// **'هدية الإطلاق'**
  String get launchPlanName;

  /// No description provided for @launchNowLine.
  ///
  /// In ar, this message translates to:
  /// **'ميزات الحفظ، مجانًا لفترة محدودة'**
  String get launchNowLine;

  /// No description provided for @launchEndedTitle.
  ///
  /// In ar, this message translates to:
  /// **'انتهت فترة الإطلاق'**
  String get launchEndedTitle;

  /// No description provided for @launchEndedBody.
  ///
  /// In ar, this message translates to:
  /// **'شكرًا لمرافقتكم تلقين في فترة إطلاقه. انتهت هدية الإطلاق وعاد حسابكم إلى الخطة المجانية، والخطط متاحة الآن على www.talqin.app'**
  String get launchEndedBody;

  /// No description provided for @launchEndedOk.
  ///
  /// In ar, this message translates to:
  /// **'حسنًا'**
  String get launchEndedOk;

  /// No description provided for @noticeGiftEnds.
  ///
  /// In ar, this message translates to:
  /// **'تنتهي هدية الإطلاق قريبًا'**
  String get noticeGiftEnds;

  /// No description provided for @noticeGiftEndsHelp.
  ///
  /// In ar, this message translates to:
  /// **'حتى {date}'**
  String noticeGiftEndsHelp(String date);

  /// No description provided for @subPayFrom.
  ///
  /// In ar, this message translates to:
  /// **'الباقات مجانية حاليًا بمناسبة إطلاق التطبيق، وستصبح باشتراك شهري لاحقًا لتغطية تكاليف الخوادم ودعم الفريق لمواصلة تطوير التطبيق وتحسينه.'**
  String get subPayFrom;

  /// No description provided for @offFullLaunch.
  ///
  /// In ar, this message translates to:
  /// **'تطبيق تلقين مجاني هذه الفترة، وخادم كشف الأخطاء عليه الظغط الآن. جرّب بعد دقائق، ويمكنك مواصلة التلاوة دون كشف الأخطاء.'**
  String get offFullLaunch;

  /// No description provided for @offBusyLaunch.
  ///
  /// In ar, this message translates to:
  /// **'تلقين مجاني هذه الفترة، فالانتظار طويل الآن. جرّب بعد قليل، ويمكنك مواصلة التلاوة.'**
  String get offBusyLaunch;

  /// No description provided for @lineQueueLaunch.
  ///
  /// In ar, this message translates to:
  /// **'تلقين مجاني هذه الفترة والقرّاء كثيرون: أنت رقم {position} في الانتظار، نحو {wait}. تابع تلاوتك، وسيتم كشف الأخطاء حين يأتي دورك.'**
  String lineQueueLaunch(int position, String wait);

  /// No description provided for @appShortName.
  ///
  /// In ar, this message translates to:
  /// **'تلقين'**
  String get appShortName;

  /// No description provided for @next.
  ///
  /// In ar, this message translates to:
  /// **'التالي'**
  String get next;

  /// No description provided for @introBody.
  ///
  /// In ar, this message translates to:
  /// **'يتابع تلاوتك، ويكشف أخطاءك، ويعينك على وردك وحفظك.'**
  String get introBody;

  /// No description provided for @introFollow.
  ///
  /// In ar, this message translates to:
  /// **'يتابعك'**
  String get introFollow;

  /// No description provided for @introMistakes.
  ///
  /// In ar, this message translates to:
  /// **'يكشف أخطاءك'**
  String get introMistakes;

  /// No description provided for @introWird.
  ///
  /// In ar, this message translates to:
  /// **'وردك وحفظك'**
  String get introWird;

  /// No description provided for @demoFollowPrompt.
  ///
  /// In ar, this message translates to:
  /// **'اضغط على الميكروفون واتلُ هذه الآية:'**
  String get demoFollowPrompt;

  /// No description provided for @demoFollowClear.
  ///
  /// In ar, this message translates to:
  /// **'اتلُ بصوت واضح ليسمعك التطبيق جيدًا.'**
  String get demoFollowClear;

  /// No description provided for @demoFollowReady.
  ///
  /// In ar, this message translates to:
  /// **'لحظة، نجهّز الاستماع…'**
  String get demoFollowReady;

  /// No description provided for @demoFollowDone.
  ///
  /// In ar, this message translates to:
  /// **'أحسنت! هكذا يتابعك تلقين في المصحف كله.'**
  String get demoFollowDone;

  /// No description provided for @demoFollowTitle.
  ///
  /// In ar, this message translates to:
  /// **'ميزة تتبّع التلاوة'**
  String get demoFollowTitle;

  /// No description provided for @demoFollowBody.
  ///
  /// In ar, this message translates to:
  /// **'اتلُ، وتلقين يتابعك كلمة بكلمة. جرّب الآن!'**
  String get demoFollowBody;

  /// No description provided for @demoCantRecite.
  ///
  /// In ar, this message translates to:
  /// **'تخطي'**
  String get demoCantRecite;

  /// No description provided for @demoChecking.
  ///
  /// In ar, this message translates to:
  /// **'يراجع تلاوتك'**
  String get demoChecking;

  /// No description provided for @demoExample.
  ///
  /// In ar, this message translates to:
  /// **'مثال على اكتشاف الأخطاء'**
  String get demoExample;

  /// No description provided for @demoMistakesTitle.
  ///
  /// In ar, this message translates to:
  /// **'أخطاؤك بعد كل وقفة'**
  String get demoMistakesTitle;

  /// No description provided for @demoMistakesBody.
  ///
  /// In ar, this message translates to:
  /// **'اتلُ، ودع تلقين يكشف لك أخطاءك واحدةً تلو الأخرى.'**
  String get demoMistakesBody;

  /// No description provided for @demoTajweedSoon.
  ///
  /// In ar, this message translates to:
  /// **'أخطاء التجويد (طريقة نطق الحروف) لا تُكشف بعد، ونحن نعمل عليها.'**
  String get demoTajweedSoon;

  /// No description provided for @demoStreak.
  ///
  /// In ar, this message translates to:
  /// **'{days} أيام متتالية'**
  String demoStreak(int days);

  /// No description provided for @demoBestStreak.
  ///
  /// In ar, this message translates to:
  /// **'أطول مداومة: {days} يومًا'**
  String demoBestStreak(int days);

  /// No description provided for @demoWirdToday.
  ///
  /// In ar, this message translates to:
  /// **'ورد اليوم'**
  String get demoWirdToday;

  /// No description provided for @demoWirdPages.
  ///
  /// In ar, this message translates to:
  /// **'{done} من {total} صفحات'**
  String demoWirdPages(int done, int total);

  /// No description provided for @demoPlan.
  ///
  /// In ar, this message translates to:
  /// **'خطة الحفظ: سورة الملك'**
  String get demoPlan;

  /// No description provided for @demoReview.
  ///
  /// In ar, this message translates to:
  /// **'مراجعة اليوم'**
  String get demoReview;

  /// No description provided for @demoWirdTitle.
  ///
  /// In ar, this message translates to:
  /// **'حافظ على وردك'**
  String get demoWirdTitle;

  /// No description provided for @demoWirdBody.
  ///
  /// In ar, this message translates to:
  /// **'حدّد وردك اليومي وتلقَّ تذكيراتك، ونظّم حفظك ومراجعتك، وتابع تقدّمك لتستمر في رحلتك مع القرآن.'**
  String get demoWirdBody;

  /// No description provided for @demoWirdBodyWeb.
  ///
  /// In ar, this message translates to:
  /// **'حدّد وردك اليومي، ونظّم حفظك ومراجعتك، وتابع تقدّمك لتستمر في رحلتك مع القرآن.'**
  String get demoWirdBodyWeb;

  /// No description provided for @demoWirdNote.
  ///
  /// In ar, this message translates to:
  /// **'كل تلاوة تُضاف تلقائيًا إلى إحصاءاتك.'**
  String get demoWirdNote;

  /// No description provided for @signUpTitle.
  ///
  /// In ar, this message translates to:
  /// **'أنشئ حسابك مجانًا'**
  String get signUpTitle;

  /// No description provided for @signUpBody.
  ///
  /// In ar, this message translates to:
  /// **'حسابك يحفظ وردك وخططك وإحصاءاتك وتقدّمك على جميع أجهزتك.'**
  String get signUpBody;

  /// No description provided for @signUpWithout.
  ///
  /// In ar, this message translates to:
  /// **'المتابعة بلا حساب'**
  String get signUpWithout;

  /// No description provided for @signUpTerms.
  ///
  /// In ar, this message translates to:
  /// **'بالمتابعة، أنت توافق على'**
  String get signUpTerms;

  /// No description provided for @signUpTermsLink.
  ///
  /// In ar, this message translates to:
  /// **'شروط الاستخدام وسياسة الخصوصية'**
  String get signUpTermsLink;

  /// No description provided for @termsAndPrivacy.
  ///
  /// In ar, this message translates to:
  /// **'الشروط والخصوصية'**
  String get termsAndPrivacy;

  /// No description provided for @mushafTitle.
  ///
  /// In ar, this message translates to:
  /// **'إعدادات المصحف'**
  String get mushafTitle;

  /// No description provided for @mushafBody.
  ///
  /// In ar, this message translates to:
  /// **'اختر حجم الخط المناسب لك.'**
  String get mushafBody;

  /// No description provided for @mushafStart.
  ///
  /// In ar, this message translates to:
  /// **'ابدأ الآن'**
  String get mushafStart;

  /// No description provided for @mushafWarsh.
  ///
  /// In ar, this message translates to:
  /// **'رواية ورش عن نافع'**
  String get mushafWarsh;

  /// No description provided for @mushafFont.
  ///
  /// In ar, this message translates to:
  /// **'بخط مصحف ورش لمجمع الملك فهد لطباعة المصحف الشريف'**
  String get mushafFont;

  /// No description provided for @mushafPages.
  ///
  /// In ar, this message translates to:
  /// **'{pages} صفحة'**
  String mushafPages(int pages);

  /// No description provided for @settingListening.
  ///
  /// In ar, this message translates to:
  /// **'الاستماع'**
  String get settingListening;

  /// No description provided for @settingSpeed.
  ///
  /// In ar, this message translates to:
  /// **'سرعة التلاوة'**
  String get settingSpeed;

  /// No description provided for @sectionQuranLook.
  ///
  /// In ar, this message translates to:
  /// **'مظهر القرآن'**
  String get sectionQuranLook;

  /// No description provided for @settingMushaf.
  ///
  /// In ar, this message translates to:
  /// **'المصحف وحجم الخط'**
  String get settingMushaf;

  /// No description provided for @sectionNotifications.
  ///
  /// In ar, this message translates to:
  /// **'الإشعارات'**
  String get sectionNotifications;

  /// No description provided for @settingRemindHelp.
  ///
  /// In ar, this message translates to:
  /// **'تذكير يومي بوردك'**
  String get settingRemindHelp;

  /// No description provided for @settingRemindSignIn.
  ///
  /// In ar, this message translates to:
  /// **'سجّل الدخول لضبط تذكير وردك اليومي'**
  String get settingRemindSignIn;

  /// No description provided for @sectionDownloads.
  ///
  /// In ar, this message translates to:
  /// **'التنزيلات'**
  String get sectionDownloads;

  /// No description provided for @settingAudio.
  ///
  /// In ar, this message translates to:
  /// **'تلاوات القرّاء على هاتفك'**
  String get settingAudio;

  /// No description provided for @settingAudioSize.
  ///
  /// In ar, this message translates to:
  /// **'{size} ميغابايت'**
  String settingAudioSize(String size);

  /// No description provided for @settingAudioHelp.
  ///
  /// In ar, this message translates to:
  /// **'تُحفظ الآيات التي تسمعها لتُسمع بلا إنترنت'**
  String get settingAudioHelp;

  /// No description provided for @settingAudioClear.
  ///
  /// In ar, this message translates to:
  /// **'حذف'**
  String get settingAudioClear;

  /// No description provided for @settingAudioClearTitle.
  ///
  /// In ar, this message translates to:
  /// **'حذف تلاوات القرّاء؟'**
  String get settingAudioClearTitle;

  /// No description provided for @settingAudioClearBody.
  ///
  /// In ar, this message translates to:
  /// **'تُحذف الآيات المحفوظة على هاتفك، وتُنزَّل من جديد حين تسمعها.'**
  String get settingAudioClearBody;

  /// No description provided for @sectionPrivacy.
  ///
  /// In ar, this message translates to:
  /// **'الخصوصية'**
  String get sectionPrivacy;

  /// No description provided for @giftTitle.
  ///
  /// In ar, this message translates to:
  /// **'هدية الإطلاق'**
  String get giftTitle;

  /// No description provided for @giftBody.
  ///
  /// In ar, this message translates to:
  /// **'بمناسبة إطلاق تطبيق تلقين، ميزات الحفظ مجانية لكل قارئ يطلبها.'**
  String get giftBody;

  /// No description provided for @giftMemorize.
  ///
  /// In ar, this message translates to:
  /// **'ميزات الحفظ'**
  String get giftMemorize;

  /// No description provided for @giftLimited.
  ///
  /// In ar, this message translates to:
  /// **'مجانًا لفترة محدودة'**
  String get giftLimited;

  /// No description provided for @giftGet.
  ///
  /// In ar, this message translates to:
  /// **'احصل عليها مجانًا'**
  String get giftGet;

  /// No description provided for @giftSignIn.
  ///
  /// In ar, this message translates to:
  /// **'سجّل الدخول لتحصل عليها'**
  String get giftSignIn;

  /// No description provided for @giftNoPay.
  ///
  /// In ar, this message translates to:
  /// **'بحسابك، دون أي دفع ولا تجديد.'**
  String get giftNoPay;

  /// No description provided for @giftWonTitle.
  ///
  /// In ar, this message translates to:
  /// **'مبروك!'**
  String get giftWonTitle;

  /// No description provided for @giftWonBody.
  ///
  /// In ar, this message translates to:
  /// **'صارت ميزات الحفظ في تلقين مجانية لك لفترة محدودة. بارك الله في حفظك.'**
  String get giftWonBody;

  /// No description provided for @giftOver.
  ///
  /// In ar, this message translates to:
  /// **'انتهى عرض الإطلاق.'**
  String get giftOver;

  /// No description provided for @giftOffline.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر الحصول عليها الآن. تأكّد من اتصالك بالإنترنت ثم أعد المحاولة.'**
  String get giftOffline;

  /// No description provided for @giftFree.
  ///
  /// In ar, this message translates to:
  /// **'مجانًا'**
  String get giftFree;

  /// No description provided for @giftPlans.
  ///
  /// In ar, this message translates to:
  /// **'خطط الحفظ ودروسها اليومية'**
  String get giftPlans;

  /// No description provided for @giftChallenges.
  ///
  /// In ar, this message translates to:
  /// **'تحدّيات الحفظ'**
  String get giftChallenges;

  /// No description provided for @giftStreaks.
  ///
  /// In ar, this message translates to:
  /// **'سلسلة أيامك المتتالية'**
  String get giftStreaks;

  /// No description provided for @giftStats.
  ///
  /// In ar, this message translates to:
  /// **'إحصاءات حفظك وتلاوتك'**
  String get giftStats;

  /// No description provided for @giftMore.
  ///
  /// In ar, this message translates to:
  /// **'وميزات أخرى في الطريق إن شاء الله'**
  String get giftMore;

  /// No description provided for @giftFrom.
  ///
  /// In ar, this message translates to:
  /// **'مع خالص الدعاء، فريق تلقين'**
  String get giftFrom;

  /// No description provided for @profileTitle.
  ///
  /// In ar, this message translates to:
  /// **'الملف الشخصي'**
  String get profileTitle;

  /// No description provided for @aboutTalqin.
  ///
  /// In ar, this message translates to:
  /// **'عن تلقين'**
  String get aboutTalqin;

  /// No description provided for @sectionTalqin.
  ///
  /// In ar, this message translates to:
  /// **'تلقين'**
  String get sectionTalqin;

  /// No description provided for @followUs.
  ///
  /// In ar, this message translates to:
  /// **'تابعنا'**
  String get followUs;

  /// No description provided for @aboutTalqinHelp.
  ///
  /// In ar, this message translates to:
  /// **'تعرّف على تلقين وهدفه'**
  String get aboutTalqinHelp;

  /// No description provided for @aboutAyahRef.
  ///
  /// In ar, this message translates to:
  /// **'[القمر: 17]'**
  String get aboutAyahRef;

  /// No description provided for @aboutAyahMeaning.
  ///
  /// In ar, this message translates to:
  /// **''**
  String get aboutAyahMeaning;

  /// No description provided for @aboutWhat1.
  ///
  /// In ar, this message translates to:
  /// **'تلقين تطبيق يعينك على تلاوة القرآن الكريم وحفظه ومراجعته برواية ورش عن نافع. ونرجو أن يكون عونًا لك، لا بديلًا عن الشيخ.'**
  String get aboutWhat1;

  /// No description provided for @aboutWhat2.
  ///
  /// In ar, this message translates to:
  /// **'يستمع تلقين إلى تلاوتك ويتابعها كلمةً كلمةً، ويقلّب الصفحات معك، ويعينك على الحفظ بخطط تحددها بنفسك ومراجعات في وقتها، وورد يومي، وكشف أخطاء الحروف والحركات والكلمات، ونحن نعمل جاهدين لتحسينه وإضافة كشف أخطاء التجويد.'**
  String get aboutWhat2;

  /// No description provided for @aboutWhyTitle.
  ///
  /// In ar, this message translates to:
  /// **'لماذا رواية ورش؟'**
  String get aboutWhyTitle;

  /// No description provided for @aboutWhy1.
  ///
  /// In ar, this message translates to:
  /// **'رواية ورش عن نافع هي رواية أكثر أهل شمال إفريقيا وغربها، يتلو بها ملايين المسلمين كل يوم. ومع ذلك لم تحظَ باهتمام كبير في الأدوات الحديثة، والبيانات الصوتية فيها قليلة.'**
  String get aboutWhy1;

  /// No description provided for @aboutWhy2.
  ///
  /// In ar, this message translates to:
  /// **'لذلك بدأنا العمل على سدّ هذه الفجوة.'**
  String get aboutWhy2;

  /// No description provided for @aboutSupportTitle.
  ///
  /// In ar, this message translates to:
  /// **'ادعم تلقين'**
  String get aboutSupportTitle;

  /// No description provided for @aboutSupport1.
  ///
  /// In ar, this message translates to:
  /// **'متابعة التلاوة في المصحف مجانية للجميع. أما الباقات (خطط الحفظ والإحصاءات وكشف الأخطاء) فغايتها دعم المشروع وفريقه: تغطية تكاليف الخوادم، ومواصلة التطوير.'**
  String get aboutSupport1;

  /// No description provided for @aboutSupport2.
  ///
  /// In ar, this message translates to:
  /// **'اشتراكك ليس ثمنًا لتلاوة القرآن، وإنما مساهمة في استمرار هذا العمل ونفعه، نسأل الله أن يكتب لك أجرها.'**
  String get aboutSupport2;

  /// No description provided for @aboutSharingTitle.
  ///
  /// In ar, this message translates to:
  /// **'تلاوتك والبيانات المفتوحة'**
  String get aboutSharingTitle;

  /// No description provided for @aboutSharing.
  ///
  /// In ar, this message translates to:
  /// **'لمن شاء أن يشارك تلاواته معنا، فهي تُستخدم لتدريب النموذج وتحسينه؛ فكلما كانت البيانات كثيرة ومتنوعة من أصوات وأعمار مختلفة، زادت دقة النموذج.'**
  String get aboutSharing;

  /// No description provided for @aboutDua.
  ///
  /// In ar, this message translates to:
  /// **'نسأل الله أن يتقبّل هذا العمل، وأن يجعله خالصًا لوجهه، نافعًا لعباده، وأن يرزقنا وإياكم حسن تلاوة كتابه والعمل به.'**
  String get aboutDua;

  /// No description provided for @shareApp.
  ///
  /// In ar, this message translates to:
  /// **'شارك التطبيق'**
  String get shareApp;

  /// No description provided for @shareAppText.
  ///
  /// In ar, this message translates to:
  /// **'تلقين: اتلُ القرآن، وتلقين يتابعك كلمة بكلمة ويكشف أخطاءك. {link}'**
  String shareAppText(String link);

  /// No description provided for @rateApp.
  ///
  /// In ar, this message translates to:
  /// **'قيّم التطبيق'**
  String get rateApp;

  /// No description provided for @rateAppHelp.
  ///
  /// In ar, this message translates to:
  /// **'على Google Play'**
  String get rateAppHelp;

  /// No description provided for @joinedOn.
  ///
  /// In ar, this message translates to:
  /// **'انضممت في {date}'**
  String joinedOn(String date);

  /// No description provided for @shareAskTitle.
  ///
  /// In ar, this message translates to:
  /// **'ساعدنا في تحسين تلقين'**
  String get shareAskTitle;

  /// No description provided for @shareAskBody.
  ///
  /// In ar, this message translates to:
  /// **'يتعلّم تلقين متابعة التلاوة وكشف الأخطاء من تلاوات حقيقية بأصوات مختلفة. بموافقتك، تُرسَل تسجيلات تلاوتك داخل التطبيق، مع الكلمات التي تابعها، إلى خوادم تلقين، ويستعملها فريقنا لتدريب نماذج الذكاء الاصطناعي وتحسينها، فتعمّ الفائدة كل من يحفظ القرآن بإذن الله.'**
  String get shareAskBody;

  /// No description provided for @shareAskWhat.
  ///
  /// In ar, this message translates to:
  /// **'يُرسَل صوت تلاوتك وحده، لا شيء آخر من جهازك، مع حسابك، أو بلا اسم إن لم تسجّل الدخول.'**
  String get shareAskWhat;

  /// No description provided for @shareAskNot.
  ///
  /// In ar, this message translates to:
  /// **'لا نبيعها ولا نعطيها لأحد، ولا تُنشر إلا إن سمحت بذلك بنفسك من الإعدادات.'**
  String get shareAskNot;

  /// No description provided for @shareAskStop.
  ///
  /// In ar, this message translates to:
  /// **'يمكنك إيقافها متى شئت، وحذف ما أرسلته، من قسم الخصوصية في الإعدادات.'**
  String get shareAskStop;

  /// No description provided for @shareAskAgainTitle.
  ///
  /// In ar, this message translates to:
  /// **'هل تساعدنا في تحسين تلقين؟'**
  String get shareAskAgainTitle;

  /// No description provided for @shareAskOk.
  ///
  /// In ar, this message translates to:
  /// **'حسنًا، أوافق'**
  String get shareAskOk;

  /// No description provided for @shareAskNo.
  ///
  /// In ar, this message translates to:
  /// **'لا، شكرًا'**
  String get shareAskNo;

  /// No description provided for @shareAskThanks.
  ///
  /// In ar, this message translates to:
  /// **'جزاك الله خيرًا!'**
  String get shareAskThanks;

  /// No description provided for @shareAskAbout.
  ///
  /// In ar, this message translates to:
  /// **'إن شئت، أخبرنا عنك قليلًا ليتعلّم النموذج من كل الأصوات (اختياري):'**
  String get shareAskAbout;

  /// No description provided for @shareIsOn.
  ///
  /// In ar, this message translates to:
  /// **'مفعّلة، جزاك الله خيرًا'**
  String get shareIsOn;

  /// No description provided for @shareIsOff.
  ///
  /// In ar, this message translates to:
  /// **'متوقفة'**
  String get shareIsOff;

  /// No description provided for @shareWhy.
  ///
  /// In ar, this message translates to:
  /// **'مشاركة تلاوتك تساعدنا في تحسين دقة نموذج الذكاء الاصطناعي، لتعمّ الفائدة بإذن الله.'**
  String get shareWhy;

  /// No description provided for @shareOffTitle.
  ///
  /// In ar, this message translates to:
  /// **'إيقاف مشاركة تلاوتك؟'**
  String get shareOffTitle;

  /// No description provided for @shareOffBody.
  ///
  /// In ar, this message translates to:
  /// **'مشاركة تلاواتك تساعدنا في تحسين دقة نموذج الذكاء الاصطناعي، لتعمّ الفائدة بإذن الله. '**
  String get shareOffBody;

  /// No description provided for @shareKeep.
  ///
  /// In ar, this message translates to:
  /// **'أبقِ المشاركة'**
  String get shareKeep;

  /// No description provided for @shareStop.
  ///
  /// In ar, this message translates to:
  /// **'إيقاف'**
  String get shareStop;

  /// No description provided for @shareThanks.
  ///
  /// In ar, this message translates to:
  /// **'جزاك الله خيرًا! تلاواتك تساعد تلقين على التحسّن.'**
  String get shareThanks;

  /// No description provided for @demoHideTitle.
  ///
  /// In ar, this message translates to:
  /// **'ميزة إخفاء الكلمات'**
  String get demoHideTitle;

  /// No description provided for @demoHideBody.
  ///
  /// In ar, this message translates to:
  /// **'أخفِ النص بالضغط على زر «إخفاء»، وابدأ التلاوة. ستظهر لك كل كلمة عند قراءتها.'**
  String get demoHideBody;

  /// No description provided for @mushafMaarifah.
  ///
  /// In ar, this message translates to:
  /// **'مصحف دار المعرفة المجوّد'**
  String get mushafMaarifah;

  /// No description provided for @mushafMaarifahShop.
  ///
  /// In ar, this message translates to:
  /// **'اقتنِ نسخته الورقية'**
  String get mushafMaarifahShop;

  /// No description provided for @mushafShathili.
  ///
  /// In ar, this message translates to:
  /// **'مصحف الشاذلي'**
  String get mushafShathili;

  /// No description provided for @mushafShathiliHelp.
  ///
  /// In ar, this message translates to:
  /// **'مصحف ورش الجزائري (طبعة مجمع الملك فهد) مصوّرًا بالحبر الأسود، وأرقام آياته على العدّ الكوفي. تُنزَّل كل صفحة حين تقرؤها.'**
  String get mushafShathiliHelp;

  /// No description provided for @mushafShathiliSource.
  ///
  /// In ar, this message translates to:
  /// **'مصدر الصفحات المصوّرة'**
  String get mushafShathiliSource;

  /// No description provided for @mushafShathiliShort.
  ///
  /// In ar, this message translates to:
  /// **'صفحات مصوّرة بالحبر الأسود'**
  String get mushafShathiliShort;

  /// No description provided for @countMadani.
  ///
  /// In ar, this message translates to:
  /// **'عدّ مدني'**
  String get countMadani;

  /// No description provided for @countKufi.
  ///
  /// In ar, this message translates to:
  /// **'عدّ كوفي'**
  String get countKufi;

  /// No description provided for @mushafMaarifahHelp.
  ///
  /// In ar, this message translates to:
  /// **'صفحاته المصوّرة بألوان التجويد، برواية ورش. تُنزَّل كل صفحة حين تقرؤها.'**
  String get mushafMaarifahHelp;

  /// No description provided for @mushafDownload.
  ///
  /// In ar, this message translates to:
  /// **'المصحف على هاتفك'**
  String get mushafDownload;

  /// No description provided for @mushafDownloadAll.
  ///
  /// In ar, this message translates to:
  /// **'تنزيل الكل'**
  String get mushafDownloadAll;

  /// No description provided for @mushafDownloadStop.
  ///
  /// In ar, this message translates to:
  /// **'إيقاف'**
  String get mushafDownloadStop;

  /// No description provided for @mushafDownloadHelp.
  ///
  /// In ar, this message translates to:
  /// **'نزّل صفحاته كلها (نحو 150 ميغابايت) لتقرأه بلا إنترنت.'**
  String get mushafDownloadHelp;

  /// No description provided for @mushafDownloading.
  ///
  /// In ar, this message translates to:
  /// **'يُنزَّل: {done} من {total} صفحة'**
  String mushafDownloading(int done, int total);

  /// No description provided for @mushafOnPhone.
  ///
  /// In ar, this message translates to:
  /// **'{done} من {total} صفحة'**
  String mushafOnPhone(int done, int total);

  /// No description provided for @mushafDownloadFailed.
  ///
  /// In ar, this message translates to:
  /// **'توقّف التنزيل. تحقّق من اتصالك بالإنترنت ثم أعد المحاولة.'**
  String get mushafDownloadFailed;

  /// No description provided for @readingMode.
  ///
  /// In ar, this message translates to:
  /// **'وضع القراءة'**
  String get readingMode;

  /// No description provided for @readingModeHelp.
  ///
  /// In ar, this message translates to:
  /// **'اختر كيف تريد قراءة القرآن'**
  String get readingModeHelp;

  /// No description provided for @readingMushaf.
  ///
  /// In ar, this message translates to:
  /// **'المصحف'**
  String get readingMushaf;

  /// No description provided for @readingSideways.
  ///
  /// In ar, this message translates to:
  /// **'عند تدوير الهاتف'**
  String get readingSideways;

  /// No description provided for @pagesTurn.
  ///
  /// In ar, this message translates to:
  /// **'تقليب الصفحات'**
  String get pagesTurn;

  /// No description provided for @pagesSwipe.
  ///
  /// In ar, this message translates to:
  /// **'بالسحب جانبًا'**
  String get pagesSwipe;

  /// No description provided for @pagesSwipeHelp.
  ///
  /// In ar, this message translates to:
  /// **'صفحة بعد صفحة كالكتاب'**
  String get pagesSwipeHelp;

  /// No description provided for @pagesScroll.
  ///
  /// In ar, this message translates to:
  /// **'بالتمرير للأسفل'**
  String get pagesScroll;

  /// No description provided for @pagesScrollHelp.
  ///
  /// In ar, this message translates to:
  /// **'الصفحات متتابعة'**
  String get pagesScrollHelp;

  /// No description provided for @sidewaysOne.
  ///
  /// In ar, this message translates to:
  /// **'صفحة بعرض الشاشة'**
  String get sidewaysOne;

  /// No description provided for @sidewaysOneHelp.
  ///
  /// In ar, this message translates to:
  /// **'تمرّر الصفحة إلى الأسفل'**
  String get sidewaysOneHelp;

  /// No description provided for @sidewaysTwo.
  ///
  /// In ar, this message translates to:
  /// **'صفحتان متقابلتان'**
  String get sidewaysTwo;

  /// No description provided for @sidewaysTwoHelp.
  ///
  /// In ar, this message translates to:
  /// **'كالمصحف المفتوح'**
  String get sidewaysTwoHelp;

  /// No description provided for @turnSideways.
  ///
  /// In ar, this message translates to:
  /// **'اقلب الشاشة أفقيًا'**
  String get turnSideways;

  /// No description provided for @turnUpright.
  ///
  /// In ar, this message translates to:
  /// **'أعد الشاشة عموديًا'**
  String get turnUpright;

  /// No description provided for @readingImages.
  ///
  /// In ar, this message translates to:
  /// **'مصحف دار المعرفة'**
  String get readingImages;

  /// No description provided for @readingImagesHelp.
  ///
  /// In ar, this message translates to:
  /// **'صفحات المصحف بألوان التجويد'**
  String get readingImagesHelp;

  /// No description provided for @readingText.
  ///
  /// In ar, this message translates to:
  /// **'نص مجمع الملك فهد'**
  String get readingText;

  /// No description provided for @readingTextHelp.
  ///
  /// In ar, this message translates to:
  /// **'نص قرآني'**
  String get readingTextHelp;

  /// No description provided for @optionAyahBox.
  ///
  /// In ar, this message translates to:
  /// **'إطار الآية'**
  String get optionAyahBox;

  /// No description provided for @ayahBoxTip.
  ///
  /// In ar, this message translates to:
  /// **'إطار حول الآية التي تتلوها'**
  String get ayahBoxTip;

  /// No description provided for @pageLoading.
  ///
  /// In ar, this message translates to:
  /// **'جاري تحميل الصفحة…'**
  String get pageLoading;

  /// No description provided for @pageOffline.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر تحميل هذه الصفحة. تحقّق من اتصالك بالإنترنت.'**
  String get pageOffline;

  /// No description provided for @pageOfflineHelp.
  ///
  /// In ar, this message translates to:
  /// **'لتقرأ المصحف دون إنترنت، نزّل صفحاته كلها.'**
  String get pageOfflineHelp;

  /// No description provided for @pageDownloadAll.
  ///
  /// In ar, this message translates to:
  /// **'نزّل كل الصفحات'**
  String get pageDownloadAll;

  /// No description provided for @mushafDownloadAskTitle.
  ///
  /// In ar, this message translates to:
  /// **'تنزيل المصحف كاملًا'**
  String get mushafDownloadAskTitle;

  /// No description provided for @mushafDownloadAskBody.
  ///
  /// In ar, this message translates to:
  /// **'نحو 150 ميغابايت. لا تُغلق التطبيق ولا تُطفئ الشاشة حتى يكتمل التنزيل، وستبقى الشاشة مضاءة وحدها. إن خرجت من التطبيق، يكمل التنزيل حين تعود إليه.'**
  String get mushafDownloadAskBody;

  /// No description provided for @mushafDownloadAskGo.
  ///
  /// In ar, this message translates to:
  /// **'نزّل الآن'**
  String get mushafDownloadAskGo;

  /// No description provided for @pageOrTextA.
  ///
  /// In ar, this message translates to:
  /// **'أو اقرأ نص مجمع الملك فهد دون إنترنت: اضغط على'**
  String get pageOrTextA;

  /// No description provided for @pageOrTextB.
  ///
  /// In ar, this message translates to:
  /// **'في الأعلى.'**
  String get pageOrTextB;

  /// No description provided for @signInOtherWay.
  ///
  /// In ar, this message translates to:
  /// **'هذا البريد مرتبط بحساب تلقين آخر. جرّب تسجيل الدخول باستخدام Google أو البريد الإلكتروني وكلمة المرور.'**
  String get signInOtherWay;

  /// No description provided for @howPlansTitle.
  ///
  /// In ar, this message translates to:
  /// **'كيف تعمل خطط الحفظ؟'**
  String get howPlansTitle;

  /// No description provided for @howListen.
  ///
  /// In ar, this message translates to:
  /// **'استمع إلى القارئ يتلو آيات الدرس، مرّات تختارها.'**
  String get howListen;

  /// No description provided for @howRepeat.
  ///
  /// In ar, this message translates to:
  /// **'ردّد الآيات والنص ظاهر، وتلقين يتابعك كلمة بكلمة ويعدّ مرّاتك.'**
  String get howRepeat;

  /// No description provided for @howRecite.
  ///
  /// In ar, this message translates to:
  /// **'سمّع من حفظك والنص مخفي: تظهر كل كلمة حين تتلوها، ولك ثلاث نظرات إن نسيت.'**
  String get howRecite;

  /// No description provided for @howReviewTitle.
  ///
  /// In ar, this message translates to:
  /// **'راجع'**
  String get howReviewTitle;

  /// No description provided for @howReview.
  ///
  /// In ar, this message translates to:
  /// **'تبدأ مراجعة كل درس بعد يوم من حفظه بشكل تلقائي، ثم تتباعد المراجعات تدريجيًا: بعد 3 أيام، ثم 7، ثم 14، ثم 30 يومًا، وبعدها كل شهرين أو ثلاثة لترسيخ الحفظ.'**
  String get howReview;

  /// No description provided for @howPointsTitle.
  ///
  /// In ar, this message translates to:
  /// **'اجمع النقاط'**
  String get howPointsTitle;

  /// No description provided for @howPoints.
  ///
  /// In ar, this message translates to:
  /// **'كل درس ومراجعة يكسبك نقاطًا وأوسمة، ويذكّرك تلقين بدروسك إن شئت.'**
  String get howPoints;

  /// No description provided for @howPlansOk.
  ///
  /// In ar, this message translates to:
  /// **'فهمت'**
  String get howPlansOk;

  /// No description provided for @planMushaf.
  ///
  /// In ar, this message translates to:
  /// **'تحفظ من'**
  String get planMushaf;

  /// No description provided for @planPracticeNow.
  ///
  /// In ar, this message translates to:
  /// **'استماع {listens} · كل آية ×{ayahRepeats} · ترديد {repeats}'**
  String planPracticeNow(int listens, int ayahRepeats, int repeats);

  /// No description provided for @lessonRemind.
  ///
  /// In ar, this message translates to:
  /// **'ذكّرني بدروسي'**
  String get lessonRemind;

  /// No description provided for @lessonRemindHelp.
  ///
  /// In ar, this message translates to:
  /// **'نذكّرك بدروسك كل يوم {time}'**
  String lessonRemindHelp(String time);

  /// No description provided for @remindByTime.
  ///
  /// In ar, this message translates to:
  /// **'في وقت محدد'**
  String get remindByTime;

  /// No description provided for @remindBySalah.
  ///
  /// In ar, this message translates to:
  /// **'مع الصلوات'**
  String get remindBySalah;

  /// No description provided for @remindAfterAdhan.
  ///
  /// In ar, this message translates to:
  /// **'{n, plural, =1{بعد الأذان بدقيقة} =2{بعد الأذان بدقيقتين} few{بعد الأذان بـ {n} دقائق} many{بعد الأذان بـ {n} دقيقة} other{بعد الأذان بـ {n} دقيقة}}'**
  String remindAfterAdhan(int n);

  /// No description provided for @remindBeforeAdhan.
  ///
  /// In ar, this message translates to:
  /// **'{n, plural, =1{قبل الأذان بدقيقة} =2{قبل الأذان بدقيقتين} few{قبل الأذان بـ {n} دقائق} many{قبل الأذان بـ {n} دقيقة} other{قبل الأذان بـ {n} دقيقة}}'**
  String remindBeforeAdhan(int n);

  /// No description provided for @remindHourAfter.
  ///
  /// In ar, this message translates to:
  /// **'بعد الأذان بساعة'**
  String get remindHourAfter;

  /// No description provided for @remindHourBefore.
  ///
  /// In ar, this message translates to:
  /// **'قبل الأذان بساعة'**
  String get remindHourBefore;

  /// No description provided for @remindAtAdhan.
  ///
  /// In ar, this message translates to:
  /// **'عند الأذان'**
  String get remindAtAdhan;

  /// No description provided for @salahFajr.
  ///
  /// In ar, this message translates to:
  /// **'الفجر'**
  String get salahFajr;

  /// No description provided for @salahDhuhr.
  ///
  /// In ar, this message translates to:
  /// **'الظهر'**
  String get salahDhuhr;

  /// No description provided for @salahAsr.
  ///
  /// In ar, this message translates to:
  /// **'العصر'**
  String get salahAsr;

  /// No description provided for @salahMaghrib.
  ///
  /// In ar, this message translates to:
  /// **'المغرب'**
  String get salahMaghrib;

  /// No description provided for @salahIsha.
  ///
  /// In ar, this message translates to:
  /// **'العشاء'**
  String get salahIsha;

  /// No description provided for @salahAll.
  ///
  /// In ar, this message translates to:
  /// **'كل صلاة'**
  String get salahAll;

  /// No description provided for @wirdRemindSalah.
  ///
  /// In ar, this message translates to:
  /// **'يصلك تذكير بوردك {when}: {prayers}'**
  String wirdRemindSalah(String when, String prayers);

  /// No description provided for @lessonRemindSalah.
  ///
  /// In ar, this message translates to:
  /// **'نذكّرك بدروسك {when}: {prayers}'**
  String lessonRemindSalah(String when, String prayers);

  /// No description provided for @salahWhich.
  ///
  /// In ar, this message translates to:
  /// **'عند أي صلاة؟'**
  String get salahWhich;

  /// No description provided for @salahNone.
  ///
  /// In ar, this message translates to:
  /// **'اختر صلاة واحدة على الأقل'**
  String get salahNone;

  /// No description provided for @salahPlace.
  ///
  /// In ar, this message translates to:
  /// **'مدينتك'**
  String get salahPlace;

  /// No description provided for @salahPlaceNone.
  ///
  /// In ar, this message translates to:
  /// **'حدّد مدينتك لنحسب مواقيت الصلاة فيها'**
  String get salahPlaceNone;

  /// No description provided for @salahPlaceChange.
  ///
  /// In ar, this message translates to:
  /// **'تغيير'**
  String get salahPlaceChange;

  /// No description provided for @salahPlaceChoose.
  ///
  /// In ar, this message translates to:
  /// **'تحديد'**
  String get salahPlaceChoose;

  /// No description provided for @salahUseGps.
  ///
  /// In ar, this message translates to:
  /// **'استعمل موقعي الحالي'**
  String get salahUseGps;

  /// No description provided for @salahGpsHelp.
  ///
  /// In ar, this message translates to:
  /// **'يُستعمل لحساب المواقيت فقط ولا يخرج من هاتفك، ويتحدّث وحده إن سافرت.'**
  String get salahGpsHelp;

  /// No description provided for @salahGpsNear.
  ///
  /// In ar, this message translates to:
  /// **'موقعي: قرب {city}'**
  String salahGpsNear(String city);

  /// No description provided for @salahSearch.
  ///
  /// In ar, this message translates to:
  /// **'ابحث عن مدينتك'**
  String get salahSearch;

  /// No description provided for @salahNoCity.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد مدينة بهذا الاسم. جرّب اسمًا آخر أو استعمل موقعك.'**
  String get salahNoCity;

  /// No description provided for @salahLocating.
  ///
  /// In ar, this message translates to:
  /// **'جارٍ تحديد موقعك…'**
  String get salahLocating;

  /// No description provided for @salahGpsOff.
  ///
  /// In ar, this message translates to:
  /// **'الموقع متوقف في هاتفك. شغّله ثم أعد المحاولة.'**
  String get salahGpsOff;

  /// No description provided for @salahGpsDenied.
  ///
  /// In ar, this message translates to:
  /// **'لم تسمح بالوصول إلى الموقع. اختر مدينتك من القائمة.'**
  String get salahGpsDenied;

  /// No description provided for @salahGpsDeniedForever.
  ///
  /// In ar, this message translates to:
  /// **'الوصول إلى الموقع ممنوع. اسمح به من إعدادات التطبيق، أو اختر مدينتك من القائمة.'**
  String get salahGpsDeniedForever;

  /// No description provided for @salahGpsFailed.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر تحديد موقعك. أعد المحاولة أو اختر مدينتك من القائمة.'**
  String get salahGpsFailed;

  /// No description provided for @openLocationSettings.
  ///
  /// In ar, this message translates to:
  /// **'إعدادات الموقع'**
  String get openLocationSettings;

  /// No description provided for @openAppSettings.
  ///
  /// In ar, this message translates to:
  /// **'إعدادات التطبيق'**
  String get openAppSettings;

  /// No description provided for @salahMethod.
  ///
  /// In ar, this message translates to:
  /// **'طريقة الحساب'**
  String get salahMethod;

  /// No description provided for @salahMethodAuto.
  ///
  /// In ar, this message translates to:
  /// **'كما في بلدك: {name}'**
  String salahMethodAuto(String name);

  /// No description provided for @methodName.
  ///
  /// In ar, this message translates to:
  /// **'{m, select, algerian{وزارة الشؤون الدينية والأوقاف الجزائرية} morocco{وزارة الأوقاف المغربية} tunisia{وزارة الشؤون الدينية التونسية} egyptian{الهيئة المصرية العامة للمساحة} ummAlQura{تقويم أم القرى (مكة المكرمة)} gulfRegion{منطقة الخليج} kuwait{الكويت} qatar{قطر} dubai{دبي} jordan{الأردن} turkiye{رئاسة الشؤون الدينية التركية} karachi{جامعة العلوم الإسلامية بكراتشي} singapore{سنغافورة وماليزيا} indonesian{وزارة الشؤون الدينية الإندونيسية} tehran{معهد الجيوفيزياء بطهران} russia{الإدارة الدينية لمسلمي روسيا} france{اتحاد المنظمات الإسلامية في فرنسا} portugal{الجالية الإسلامية في لشبونة} northAmerica{الجمعية الإسلامية لأمريكا الشمالية} other{رابطة العالم الإسلامي}}'**
  String methodName(String m);

  /// No description provided for @salahHanafi.
  ///
  /// In ar, this message translates to:
  /// **'العصر على المذهب الحنفي'**
  String get salahHanafi;

  /// No description provided for @salahHanafiHelp.
  ///
  /// In ar, this message translates to:
  /// **'يتأخر العصر إلى أن يصير ظل الشيء مثليه'**
  String get salahHanafiHelp;

  /// No description provided for @salahTimesNote.
  ///
  /// In ar, this message translates to:
  /// **'مواقيت اليوم محسوبة على هاتفك دون إنترنت، وتتغيّر كل يوم. قد تختلف بدقائق عن مسجدك.'**
  String get salahTimesNote;

  /// No description provided for @lessonReminderTitle.
  ///
  /// In ar, this message translates to:
  /// **'دروس الحفظ'**
  String get lessonReminderTitle;

  /// No description provided for @lessonReminderBody.
  ///
  /// In ar, this message translates to:
  /// **'حان وقت درسك ومراجعاتك اليوم.'**
  String get lessonReminderBody;

  /// No description provided for @lessonChannel.
  ///
  /// In ar, this message translates to:
  /// **'تذكير الدروس'**
  String get lessonChannel;

  /// No description provided for @openNotificationSettings.
  ///
  /// In ar, this message translates to:
  /// **'افتح إعدادات الإشعارات'**
  String get openNotificationSettings;

  /// No description provided for @lockScreenTitle.
  ///
  /// In ar, this message translates to:
  /// **'على شاشة القفل'**
  String get lockScreenTitle;

  /// No description provided for @lockScreenHelp.
  ///
  /// In ar, this message translates to:
  /// **'لتظهر التذكيرات على شاشة القفل، اسمح بذلك في إعدادات الهاتف'**
  String get lockScreenHelp;

  /// No description provided for @openBatterySettings.
  ///
  /// In ar, this message translates to:
  /// **'إعدادات البطارية'**
  String get openBatterySettings;

  /// No description provided for @settingLessonRemindHelp.
  ///
  /// In ar, this message translates to:
  /// **'تذكير يومي بدروس الحفظ'**
  String get settingLessonRemindHelp;

  /// No description provided for @planAyahRepeats.
  ///
  /// In ar, this message translates to:
  /// **'تكرار كل آية عند الاستماع'**
  String get planAyahRepeats;

  /// No description provided for @wirdPickShort.
  ///
  /// In ar, this message translates to:
  /// **'حدّد وردك اليومي'**
  String get wirdPickShort;

  /// No description provided for @streakGuestShort.
  ///
  /// In ar, this message translates to:
  /// **'داوم على التلاوة'**
  String get streakGuestShort;

  /// No description provided for @streakShort.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =0{ابدأ اليوم} =1{يوم واحد} =2{يومان} few{{count} أيام} many{{count} يومًا} other{{count} يوم}}'**
  String streakShort(int count);

  /// No description provided for @wirdShort.
  ///
  /// In ar, this message translates to:
  /// **'وردك اليومي'**
  String get wirdShort;

  /// No description provided for @statsLockedShort.
  ///
  /// In ar, this message translates to:
  /// **'سلسلة أيامك'**
  String get statsLockedShort;

  /// No description provided for @statsShort.
  ///
  /// In ar, this message translates to:
  /// **'إحصائياتك'**
  String get statsShort;

  /// No description provided for @tafsirAction.
  ///
  /// In ar, this message translates to:
  /// **'تفسير الآية'**
  String get tafsirAction;

  /// No description provided for @tafsirInApp.
  ///
  /// In ar, this message translates to:
  /// **'في التطبيق'**
  String get tafsirInApp;

  /// No description provided for @tafsirOffline.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر تحميل التفسير من الإنترنت.'**
  String get tafsirOffline;

  /// No description provided for @tafsirUseMuyassar.
  ///
  /// In ar, this message translates to:
  /// **'اقرأ التفسير الميسر (دون إنترنت)'**
  String get tafsirUseMuyassar;

  /// No description provided for @tafsirNotes.
  ///
  /// In ar, this message translates to:
  /// **'الحواشي'**
  String get tafsirNotes;

  /// No description provided for @tafsirSource.
  ///
  /// In ar, this message translates to:
  /// **'المصدر: مركز تفسير للدراسات القرآنية (tafsir.net)'**
  String get tafsirSource;

  /// No description provided for @tafsirLoading.
  ///
  /// In ar, this message translates to:
  /// **'جاري التحميل…'**
  String get tafsirLoading;

  /// No description provided for @signInEmail.
  ///
  /// In ar, this message translates to:
  /// **'المتابعة بالبريد الإلكتروني'**
  String get signInEmail;

  /// No description provided for @emailSignInTitle.
  ///
  /// In ar, this message translates to:
  /// **'الدخول بالبريد الإلكتروني'**
  String get emailSignInTitle;

  /// No description provided for @emailSignUpTitle.
  ///
  /// In ar, this message translates to:
  /// **'إنشاء حساب'**
  String get emailSignUpTitle;

  /// No description provided for @emailForgotTitle.
  ///
  /// In ar, this message translates to:
  /// **'نسيت كلمة المرور؟'**
  String get emailForgotTitle;

  /// No description provided for @emailSignInHelp.
  ///
  /// In ar, this message translates to:
  /// **'سجّل الدخول ببريدك الإلكتروني وكلمة المرور.'**
  String get emailSignInHelp;

  /// No description provided for @emailSignUpHelp.
  ///
  /// In ar, this message translates to:
  /// **'سنرسل إليك رابطًا عبر بريدك الإلكتروني لتأكيد حسابك.'**
  String get emailSignUpHelp;

  /// No description provided for @emailResetHelp.
  ///
  /// In ar, this message translates to:
  /// **'أدخل بريدك الإلكتروني لإرسال رابط إعادة تعيين كلمة المرور.'**
  String get emailResetHelp;

  /// No description provided for @emailName.
  ///
  /// In ar, this message translates to:
  /// **'اسمك'**
  String get emailName;

  /// No description provided for @emailNameRequired.
  ///
  /// In ar, this message translates to:
  /// **'اكتب اسمك.'**
  String get emailNameRequired;

  /// No description provided for @emailAddress.
  ///
  /// In ar, this message translates to:
  /// **'البريد الإلكتروني'**
  String get emailAddress;

  /// No description provided for @emailProviders.
  ///
  /// In ar, this message translates to:
  /// **'إستخدم بريد من مزوّد معروف مثل Gmail أو Outlook أو Hotmail أو Yahoo أو iCloud وغيرها.'**
  String get emailProviders;

  /// No description provided for @emailBadFormat.
  ///
  /// In ar, this message translates to:
  /// **'عنوان البريد هذا غير صحيح.'**
  String get emailBadFormat;

  /// No description provided for @emailBadProvider.
  ///
  /// In ar, this message translates to:
  /// **'لا يُقبل البريد من هذا المزوّد. يُرجى استخدام مزوّد معروف مثل Gmail أو Outlook أو Hotmail أو Yahoo أو iCloud وغيرها.'**
  String get emailBadProvider;

  /// No description provided for @emailPassword.
  ///
  /// In ar, this message translates to:
  /// **'كلمة المرور'**
  String get emailPassword;

  /// No description provided for @emailCurrentPassword.
  ///
  /// In ar, this message translates to:
  /// **'كلمة المرور الحالية'**
  String get emailCurrentPassword;

  /// No description provided for @emailNewPassword.
  ///
  /// In ar, this message translates to:
  /// **'كلمة المرور الجديدة'**
  String get emailNewPassword;

  /// No description provided for @emailShowPassword.
  ///
  /// In ar, this message translates to:
  /// **'إظهار كلمة المرور'**
  String get emailShowPassword;

  /// No description provided for @emailHidePassword.
  ///
  /// In ar, this message translates to:
  /// **'إخفاء كلمة المرور'**
  String get emailHidePassword;

  /// No description provided for @passwordRequired.
  ///
  /// In ar, this message translates to:
  /// **'اكتب كلمة المرور.'**
  String get passwordRequired;

  /// No description provided for @passwordHint.
  ///
  /// In ar, this message translates to:
  /// **'{n} أحرف على الأقل، فيها حروف وأرقام.'**
  String passwordHint(int n);

  /// No description provided for @passwordShort.
  ///
  /// In ar, this message translates to:
  /// **'{n} أحرف على الأقل.'**
  String passwordShort(int n);

  /// No description provided for @passwordSimple.
  ///
  /// In ar, this message translates to:
  /// **'اجمع فيها بين الحروف والأرقام.'**
  String get passwordSimple;

  /// No description provided for @passwordWeak.
  ///
  /// In ar, this message translates to:
  /// **'كلمة المرور هذه سهلة التخمين، فاختر كلمة أقوى.'**
  String get passwordWeak;

  /// No description provided for @emailSignUpAction.
  ///
  /// In ar, this message translates to:
  /// **'إنشاء حسابي'**
  String get emailSignUpAction;

  /// No description provided for @emailToSignUp.
  ///
  /// In ar, this message translates to:
  /// **'ليس لديك حساب؟ أنشئ حسابًا'**
  String get emailToSignUp;

  /// No description provided for @emailToSignIn.
  ///
  /// In ar, this message translates to:
  /// **'لديك حساب؟ سجّل الدخول'**
  String get emailToSignIn;

  /// No description provided for @emailInUse.
  ///
  /// In ar, this message translates to:
  /// **'لهذا البريد حساب من قبل. سجّل الدخول، أو اختر كلمة مرور جديدة من «نسيت كلمة المرور؟».'**
  String get emailInUse;

  /// No description provided for @emailWrongPassword.
  ///
  /// In ar, this message translates to:
  /// **'البريد أو كلمة المرور غير صحيح. إن كنت أنشأت حسابك بـ Google فادخل بزرّه.'**
  String get emailWrongPassword;

  /// No description provided for @emailDisabled.
  ///
  /// In ar, this message translates to:
  /// **'هذا الحساب موقوف. تواصل معنا.'**
  String get emailDisabled;

  /// No description provided for @emailTooMany.
  ///
  /// In ar, this message translates to:
  /// **'محاولات كثيرة. انتظر بضع دقائق ثم أعد المحاولة.'**
  String get emailTooMany;

  /// No description provided for @emailOffline.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد اتصال بالإنترنت. تحقّق منه ثم أعد المحاولة.'**
  String get emailOffline;

  /// No description provided for @emailNotOpen.
  ///
  /// In ar, this message translates to:
  /// **'الحساب بالبريد الإلكتروني غير متاح بعد. استعمل Google الآن.'**
  String get emailNotOpen;

  /// No description provided for @emailSignInAgain.
  ///
  /// In ar, this message translates to:
  /// **'لسلامة حسابك، سجّل الخروج ثم ادخل مرة أخرى، ثم أعد المحاولة.'**
  String get emailSignInAgain;

  /// No description provided for @emailResetSend.
  ///
  /// In ar, this message translates to:
  /// **'أرسل لي الرابط'**
  String get emailResetSend;

  /// No description provided for @emailResetSent.
  ///
  /// In ar, this message translates to:
  /// **'إن كان {email} بريد حساب في تلقين، فقد أرسلنا إليه رابطًا لاختيار كلمة مرور جديدة. انظر في الرسائل غير المرغوب فيها أيضًا.'**
  String emailResetSent(String email);

  /// No description provided for @emailBackToSignIn.
  ///
  /// In ar, this message translates to:
  /// **'العودة إلى تسجيل الدخول'**
  String get emailBackToSignIn;

  /// No description provided for @emailConfirmTitle.
  ///
  /// In ar, this message translates to:
  /// **'أكّد بريدك الإلكتروني'**
  String get emailConfirmTitle;

  /// No description provided for @emailConfirmBody.
  ///
  /// In ar, this message translates to:
  /// **'أرسلنا رابط التأكيد إلى {email}. افتح الرابط لتفعيل حسابك.'**
  String emailConfirmBody(String email);

  /// No description provided for @emailConfirmSpam.
  ///
  /// In ar, this message translates to:
  /// **'لم يصلك؟ تحقّق من رسائل الـ spam أو في العروض.'**
  String get emailConfirmSpam;

  /// No description provided for @emailConfirmed.
  ///
  /// In ar, this message translates to:
  /// **'أكّدته'**
  String get emailConfirmed;

  /// No description provided for @emailNotYet.
  ///
  /// In ar, this message translates to:
  /// **'لم يُؤكَّد بعد. افتح الرابط الذي في الرسالة، ثم أعد المحاولة.'**
  String get emailNotYet;

  /// No description provided for @emailSendAgain.
  ///
  /// In ar, this message translates to:
  /// **'أرسل الرابط مرة أخرى'**
  String get emailSendAgain;

  /// No description provided for @emailSendAgainIn.
  ///
  /// In ar, this message translates to:
  /// **'إعادة الإرسال بعد {seconds} ث'**
  String emailSendAgainIn(int seconds);

  /// No description provided for @emailSentAgain.
  ///
  /// In ar, this message translates to:
  /// **'أرسلناه. انظر في بريدك الوارد.'**
  String get emailSentAgain;

  /// No description provided for @emailOtherAccount.
  ///
  /// In ar, this message translates to:
  /// **'استعمل حسابًا آخر'**
  String get emailOtherAccount;

  /// No description provided for @emailConfirmAction.
  ///
  /// In ar, this message translates to:
  /// **'تأكيد'**
  String get emailConfirmAction;

  /// No description provided for @changePassword.
  ///
  /// In ar, this message translates to:
  /// **'تغيير كلمة المرور'**
  String get changePassword;

  /// No description provided for @changePasswordDone.
  ///
  /// In ar, this message translates to:
  /// **'غُيّرت كلمة المرور.'**
  String get changePasswordDone;

  /// No description provided for @changePasswordForgot.
  ///
  /// In ar, this message translates to:
  /// **'نسيتها؟ أرسل لي رابطًا'**
  String get changePasswordForgot;

  /// No description provided for @deletePasswordTitle.
  ///
  /// In ar, this message translates to:
  /// **'كلمة المرور'**
  String get deletePasswordTitle;

  /// No description provided for @deletePasswordBody.
  ///
  /// In ar, this message translates to:
  /// **'اكتب كلمة المرور لتأكيد حذف حسابك.'**
  String get deletePasswordBody;

  /// No description provided for @emailTaken.
  ///
  /// In ar, this message translates to:
  /// **'هذا البريد مستعمل في حساب آخر في تلقين (لعلّه أُنشئ بـ Google)، فادخل بتلك الطريقة.'**
  String get emailTaken;

  /// No description provided for @reciterSurahsOnPhone.
  ///
  /// In ar, this message translates to:
  /// **'{count} من 114 سورة'**
  String reciterSurahsOnPhone(int count);

  /// No description provided for @reciterNotDownloaded.
  ///
  /// In ar, this message translates to:
  /// **'لم تُنزَّل بعد'**
  String get reciterNotDownloaded;

  /// No description provided for @reciterDownloadingNow.
  ///
  /// In ar, this message translates to:
  /// **'جارٍ التنزيل: {surah} · {done} من {total}'**
  String reciterDownloadingNow(String surah, int done, int total);

  /// No description provided for @reciterDownloadTitle.
  ///
  /// In ar, this message translates to:
  /// **'تنزيل {name}'**
  String reciterDownloadTitle(String name);

  /// No description provided for @reciterDownloadHelp.
  ///
  /// In ar, this message translates to:
  /// **'اختر السور التي تريد سماعها دون إنترنت. تبقى على هاتفك حتى تحذفها.'**
  String get reciterDownloadHelp;

  /// No description provided for @reciterSelectAll.
  ///
  /// In ar, this message translates to:
  /// **'تحديد الكل'**
  String get reciterSelectAll;

  /// No description provided for @reciterDownloaded.
  ///
  /// In ar, this message translates to:
  /// **'منزّلة'**
  String get reciterDownloaded;

  /// No description provided for @reciterDownloadSelected.
  ///
  /// In ar, this message translates to:
  /// **'تنزيل المحدّد · {size}'**
  String reciterDownloadSelected(String size);

  /// No description provided for @reciterDownloadAskTitle.
  ///
  /// In ar, this message translates to:
  /// **'تنزيل السور المحددة؟'**
  String get reciterDownloadAskTitle;

  /// No description provided for @reciterDownloadAskBody.
  ///
  /// In ar, this message translates to:
  /// **'حجمها نحو {size}. أبقِ التطبيق مفتوحًا حتى ينتهي التنزيل، والشاشة تبقى مضاءة وحدها أثناءه. إن خرجت من التطبيق أكمل التنزيل عند عودتك، ويمكنك إيقافه متى شئت ويبقى ما نُزِّل.'**
  String reciterDownloadAskBody(String size);

  /// No description provided for @reciterDownloadGo.
  ///
  /// In ar, this message translates to:
  /// **'تنزيل'**
  String get reciterDownloadGo;

  /// No description provided for @reciterDownloadDone.
  ///
  /// In ar, this message translates to:
  /// **'اكتمل التنزيل.'**
  String get reciterDownloadDone;

  /// No description provided for @reciterDownloadFailed.
  ///
  /// In ar, this message translates to:
  /// **'توقف التنزيل: تحقّق من الإنترنت ثم أعد المحاولة. ما نُزِّل يبقى على هاتفك.'**
  String get reciterDownloadFailed;

  /// No description provided for @reciterDownloadBusy.
  ///
  /// In ar, this message translates to:
  /// **'يجري تنزيل قارئ آخر الآن، انتظر حتى ينتهي.'**
  String get reciterDownloadBusy;

  /// No description provided for @reciterNotForDownload.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر الوصول إلى تلاوات هذا القارئ. تأكّد من اتصالك بالإنترنت.'**
  String get reciterNotForDownload;

  /// No description provided for @reciterDelete.
  ///
  /// In ar, this message translates to:
  /// **'حذف تلاوات هذا القارئ من هاتفك'**
  String get reciterDelete;

  /// No description provided for @reciterDeleteBody.
  ///
  /// In ar, this message translates to:
  /// **'تُحذف كل آيات هذا القارئ من هاتفك، المنزّلة والمسموعة، وتُنزَّل من جديد عند سماعها.'**
  String get reciterDeleteBody;

  /// No description provided for @planScopePages.
  ///
  /// In ar, this message translates to:
  /// **'صفحات'**
  String get planScopePages;

  /// No description provided for @planFromPage.
  ///
  /// In ar, this message translates to:
  /// **'من الصفحة'**
  String get planFromPage;

  /// No description provided for @planToPage.
  ///
  /// In ar, this message translates to:
  /// **'إلى الصفحة'**
  String get planToPage;

  /// No description provided for @planPageRange.
  ///
  /// In ar, this message translates to:
  /// **'من الصفحة {from} إلى الصفحة {to}'**
  String planPageRange(int from, int to);

  /// No description provided for @planByPages.
  ///
  /// In ar, this message translates to:
  /// **'صفحات كل يوم'**
  String get planByPages;

  /// No description provided for @planPagesLabel.
  ///
  /// In ar, this message translates to:
  /// **'صفحات كل يوم'**
  String get planPagesLabel;

  /// No description provided for @planPagesHelp.
  ///
  /// In ar, this message translates to:
  /// **'الدرس لا يتجاوز سورته: إن انتهت السورة في وسط الصفحة بدأت السورة التالية درسًا جديدًا.'**
  String get planPagesHelp;

  /// No description provided for @reviewNext.
  ///
  /// In ar, this message translates to:
  /// **'{days, plural, =1{يعود للمراجعة غدًا} =2{يعود للمراجعة بعد يومين} few{يعود للمراجعة بعد {days} أيام} other{يعود للمراجعة بعد {days} يومًا}}'**
  String reviewNext(int days);

  /// No description provided for @chTitle.
  ///
  /// In ar, this message translates to:
  /// **'تحدّيات الحفظ'**
  String get chTitle;

  /// No description provided for @chCardHelp.
  ///
  /// In ar, this message translates to:
  /// **'ثبّت حفظك بتحدّيات تشبه اختبار المعلّم'**
  String get chCardHelp;

  /// No description provided for @chLocked.
  ///
  /// In ar, this message translates to:
  /// **'ثبّت حفظك بتحدّيات تشبه اختبار المعلّم: آيات مخفية، أوائل الصفحات، أكمل الآية، المتشابهات وغيرها. متاحة من الباقة العادية.'**
  String get chLocked;

  /// No description provided for @chHidden.
  ///
  /// In ar, this message translates to:
  /// **'اختبر حفظك'**
  String get chHidden;

  /// No description provided for @chHiddenHelp.
  ///
  /// In ar, this message translates to:
  /// **'اتلُ مقطعًا تختاره والكلمات مخفية'**
  String get chHiddenHelp;

  /// No description provided for @chFlash.
  ///
  /// In ar, this message translates to:
  /// **'اعرض ثم أخفِ'**
  String get chFlash;

  /// No description provided for @chFlashHelp.
  ///
  /// In ar, this message translates to:
  /// **'آيات تظهر لثوانٍ ثم تختفي، فاتلُها'**
  String get chFlashHelp;

  /// No description provided for @chPageStarts.
  ///
  /// In ar, this message translates to:
  /// **'أوائل الصفحات'**
  String get chPageStarts;

  /// No description provided for @chPageStartsHelp.
  ///
  /// In ar, this message translates to:
  /// **'نذكر رقم صفحة، فاتلُ أولها'**
  String get chPageStartsHelp;

  /// No description provided for @chNextAyah.
  ///
  /// In ar, this message translates to:
  /// **'اقرأ الآية التالية'**
  String get chNextAyah;

  /// No description provided for @chNextAyahHelp.
  ///
  /// In ar, this message translates to:
  /// **'نعرض آية، فاتلُ التي بعدها'**
  String get chNextAyahHelp;

  /// No description provided for @chFinishAyah.
  ///
  /// In ar, this message translates to:
  /// **'أكمل الآية'**
  String get chFinishAyah;

  /// No description provided for @chFinishAyahHelp.
  ///
  /// In ar, this message translates to:
  /// **'نعرض آية بلا آخرها، فاختر خاتمتها'**
  String get chFinishAyahHelp;

  /// No description provided for @chSimilar.
  ///
  /// In ar, this message translates to:
  /// **'المتشابهات'**
  String get chSimilar;

  /// No description provided for @chSimilarHelp.
  ///
  /// In ar, this message translates to:
  /// **'اتلُ الآية الصحيحة دون الخلط بمتشابهاتها'**
  String get chSimilarHelp;

  /// No description provided for @chWhereIs.
  ///
  /// In ar, this message translates to:
  /// **'أين هذه الآية؟'**
  String get chWhereIs;

  /// No description provided for @chWhereIsHelp.
  ///
  /// In ar, this message translates to:
  /// **'اختر سورتها أو جزءها أو حزبها أو صفحتها، بلا صوت'**
  String get chWhereIsHelp;

  /// No description provided for @chGames.
  ///
  /// In ar, this message translates to:
  /// **'التحدّيات'**
  String get chGames;

  /// No description provided for @chRangeTitle.
  ///
  /// In ar, this message translates to:
  /// **'ما أحفظه'**
  String get chRangeTitle;

  /// No description provided for @chStepRange.
  ///
  /// In ar, this message translates to:
  /// **'حدّد ما تحفظه'**
  String get chStepRange;

  /// No description provided for @chStepGames.
  ///
  /// In ar, this message translates to:
  /// **'اختر تحدّيًا'**
  String get chStepGames;

  /// No description provided for @chRangeHelp.
  ///
  /// In ar, this message translates to:
  /// **'اختر السور أو الأجزاء أو الأحزاب التي تحفظها (يمكنك اختيار أكثر من واحدة)، أو اكتب صفحات أو آيات، ثم احفظ.'**
  String get chRangeHelp;

  /// No description provided for @chSurahCount.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{سورة واحدة} =2{سورتان} few{{count} سور} other{{count} سورة}}'**
  String chSurahCount(int count);

  /// No description provided for @chAyahStretches.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{مقطع من الآيات} =2{مقطعان من الآيات} few{{count} مقاطع من الآيات} many{{count} مقطعًا من الآيات} other{{count} مقطع من الآيات}}'**
  String chAyahStretches(int count);

  /// No description provided for @chInsideChosen.
  ///
  /// In ar, this message translates to:
  /// **'ما ظهر باهتًا داخلٌ فيما اخترته'**
  String get chInsideChosen;

  /// No description provided for @chRangeNone.
  ///
  /// In ar, this message translates to:
  /// **'لم تحدّد ما تحفظه بعد'**
  String get chRangeNone;

  /// No description provided for @chSearchSurah.
  ///
  /// In ar, this message translates to:
  /// **'ابحث عن سورة بالاسم أو الرقم'**
  String get chSearchSurah;

  /// No description provided for @chNoSurahFound.
  ///
  /// In ar, this message translates to:
  /// **'لا سورة بهذا الاسم'**
  String get chNoSurahFound;

  /// No description provided for @chClearAll.
  ///
  /// In ar, this message translates to:
  /// **'مسح الكل'**
  String get chClearAll;

  /// No description provided for @chNotHere.
  ///
  /// In ar, this message translates to:
  /// **'هذا المقطع غير موجود في المصحف، راجع الأرقام'**
  String get chNotHere;

  /// No description provided for @chWillAdd.
  ///
  /// In ar, this message translates to:
  /// **'سيُضاف عند الحفظ: {what}'**
  String chWillAdd(String what);

  /// No description provided for @chRangeFirst.
  ///
  /// In ar, this message translates to:
  /// **'ابدأ بتحديد ما تحفظه، لتأتي الأسئلة منه.'**
  String get chRangeFirst;

  /// No description provided for @chFromPlans.
  ///
  /// In ar, this message translates to:
  /// **'أضف ما حفظته في خطط الحفظ'**
  String get chFromPlans;

  /// No description provided for @chRemove.
  ///
  /// In ar, this message translates to:
  /// **'احذف'**
  String get chRemove;

  /// No description provided for @chSurah.
  ///
  /// In ar, this message translates to:
  /// **'سورة'**
  String get chSurah;

  /// No description provided for @chJuz.
  ///
  /// In ar, this message translates to:
  /// **'جزء'**
  String get chJuz;

  /// No description provided for @chHizb.
  ///
  /// In ar, this message translates to:
  /// **'حزب'**
  String get chHizb;

  /// No description provided for @chPagesKind.
  ///
  /// In ar, this message translates to:
  /// **'صفحات'**
  String get chPagesKind;

  /// No description provided for @chAyahsKind.
  ///
  /// In ar, this message translates to:
  /// **'آيات'**
  String get chAyahsKind;

  /// No description provided for @chFromPage.
  ///
  /// In ar, this message translates to:
  /// **'من الصفحة'**
  String get chFromPage;

  /// No description provided for @chToPage.
  ///
  /// In ar, this message translates to:
  /// **'إلى الصفحة'**
  String get chToPage;

  /// No description provided for @chFrom.
  ///
  /// In ar, this message translates to:
  /// **'من سورة'**
  String get chFrom;

  /// No description provided for @chTo.
  ///
  /// In ar, this message translates to:
  /// **'إلى سورة'**
  String get chTo;

  /// No description provided for @chAyah.
  ///
  /// In ar, this message translates to:
  /// **'الآية'**
  String get chAyah;

  /// No description provided for @chPages.
  ///
  /// In ar, this message translates to:
  /// **'الصفحات {from}–{to}'**
  String chPages(int from, int to);

  /// No description provided for @chAyahsIn.
  ///
  /// In ar, this message translates to:
  /// **'{name} {from}–{to}'**
  String chAyahsIn(String name, int from, int to);

  /// No description provided for @chAyahsSpan.
  ///
  /// In ar, this message translates to:
  /// **'{name1} {from} – {name2} {to}'**
  String chAyahsSpan(String name1, int from, String name2, int to);

  /// No description provided for @chWhichPassage.
  ///
  /// In ar, this message translates to:
  /// **'أي مقطع تريد أن تختبر؟'**
  String get chWhichPassage;

  /// No description provided for @chPlayIn.
  ///
  /// In ar, this message translates to:
  /// **'الأسئلة من'**
  String get chPlayIn;

  /// No description provided for @chAllMemorized.
  ///
  /// In ar, this message translates to:
  /// **'كل ما أحفظه'**
  String get chAllMemorized;

  /// No description provided for @chOneStretch.
  ///
  /// In ar, this message translates to:
  /// **'مقطع أحدّده'**
  String get chOneStretch;

  /// No description provided for @chLevel.
  ///
  /// In ar, this message translates to:
  /// **'المستوى'**
  String get chLevel;

  /// No description provided for @chEasy.
  ///
  /// In ar, this message translates to:
  /// **'سهل'**
  String get chEasy;

  /// No description provided for @chMedium.
  ///
  /// In ar, this message translates to:
  /// **'متوسط'**
  String get chMedium;

  /// No description provided for @chHard.
  ///
  /// In ar, this message translates to:
  /// **'صعب'**
  String get chHard;

  /// No description provided for @chEasyHelp.
  ///
  /// In ar, this message translates to:
  /// **'تظهر أول كلمة وآخر كلمة من كل آية'**
  String get chEasyHelp;

  /// No description provided for @chMediumHelp.
  ///
  /// In ar, this message translates to:
  /// **'تظهر أول كلمة من كل آية فقط'**
  String get chMediumHelp;

  /// No description provided for @chHardHelp.
  ///
  /// In ar, this message translates to:
  /// **'كل الكلمات مخفية'**
  String get chHardHelp;

  /// No description provided for @chFlashLong.
  ///
  /// In ar, this message translates to:
  /// **'وقت طويل'**
  String get chFlashLong;

  /// No description provided for @chFlashMid.
  ///
  /// In ar, this message translates to:
  /// **'متوسط'**
  String get chFlashMid;

  /// No description provided for @chFlashShort.
  ///
  /// In ar, this message translates to:
  /// **'لمحة'**
  String get chFlashShort;

  /// No description provided for @chLevelSurah.
  ///
  /// In ar, this message translates to:
  /// **'السورة'**
  String get chLevelSurah;

  /// No description provided for @chLevelJuz.
  ///
  /// In ar, this message translates to:
  /// **'الجزء'**
  String get chLevelJuz;

  /// No description provided for @chLevelHizb.
  ///
  /// In ar, this message translates to:
  /// **'الحزب'**
  String get chLevelHizb;

  /// No description provided for @chLevelPage.
  ///
  /// In ar, this message translates to:
  /// **'الصفحة'**
  String get chLevelPage;

  /// No description provided for @chQuestions.
  ///
  /// In ar, this message translates to:
  /// **'عدد الأسئلة'**
  String get chQuestions;

  /// No description provided for @chStart.
  ///
  /// In ar, this message translates to:
  /// **'ابدأ'**
  String get chStart;

  /// No description provided for @chWeakTitle.
  ///
  /// In ar, this message translates to:
  /// **'مواضع تحتاج مراجعة'**
  String get chWeakTitle;

  /// No description provided for @chWeakHelp.
  ///
  /// In ar, this message translates to:
  /// **'آيات احتجت فيها إلى مساعدة. راجعها لتثبيتها، وتختفي من هنا حين تتلوها دون مساعدة.'**
  String get chWeakHelp;

  /// No description provided for @chWeakTimes.
  ///
  /// In ar, this message translates to:
  /// **'{n, plural, =1{احتجت مساعدة مرة} =2{احتجت مساعدة مرتين} few{احتجت مساعدة {n} مرات} many{احتجت مساعدة {n} مرة} other{احتجت مساعدة {n} مرة}}'**
  String chWeakTimes(int n);

  /// No description provided for @chWeakAside.
  ///
  /// In ar, this message translates to:
  /// **'ثبّتها'**
  String get chWeakAside;

  /// No description provided for @chPractise.
  ///
  /// In ar, this message translates to:
  /// **'راجِع'**
  String get chPractise;

  /// No description provided for @chShowAll.
  ///
  /// In ar, this message translates to:
  /// **'عرض الكل ({n})'**
  String chShowAll(int n);

  /// No description provided for @chShowLess.
  ///
  /// In ar, this message translates to:
  /// **'عرض أقل'**
  String get chShowLess;

  /// No description provided for @chRecords.
  ///
  /// In ar, this message translates to:
  /// **'أرقامك'**
  String get chRecords;

  /// No description provided for @chRightAnswers.
  ///
  /// In ar, this message translates to:
  /// **'إجابة صحيحة'**
  String get chRightAnswers;

  /// No description provided for @chPlayed.
  ///
  /// In ar, this message translates to:
  /// **'تحدٍّ أتممته'**
  String get chPlayed;

  /// No description provided for @chBadgeFirst.
  ///
  /// In ar, this message translates to:
  /// **'البداية'**
  String get chBadgeFirst;

  /// No description provided for @chBadgeFirstHelp.
  ///
  /// In ar, this message translates to:
  /// **'أنهيت أول تحدٍّ'**
  String get chBadgeFirstHelp;

  /// No description provided for @chBadgeAll.
  ///
  /// In ar, this message translates to:
  /// **'المستكشف'**
  String get chBadgeAll;

  /// No description provided for @chBadgeAllHelp.
  ///
  /// In ar, this message translates to:
  /// **'جرّبت كل التحدّيات'**
  String get chBadgeAllHelp;

  /// No description provided for @chBadgeDaily7.
  ///
  /// In ar, this message translates to:
  /// **'أسبوع ثابت'**
  String get chBadgeDaily7;

  /// No description provided for @chBadgeDaily7Help.
  ///
  /// In ar, this message translates to:
  /// **'تحدّي اليوم سبعة أيام متتالية'**
  String get chBadgeDaily7Help;

  /// No description provided for @chBadgeDaily30.
  ///
  /// In ar, this message translates to:
  /// **'شهر ثابت'**
  String get chBadgeDaily30;

  /// No description provided for @chBadgeDaily30Help.
  ///
  /// In ar, this message translates to:
  /// **'تحدّي اليوم ثلاثين يومًا متتاليًا'**
  String get chBadgeDaily30Help;

  /// No description provided for @chBadgeRight100.
  ///
  /// In ar, this message translates to:
  /// **'مئة إجابة'**
  String get chBadgeRight100;

  /// No description provided for @chBadgeRight100Help.
  ///
  /// In ar, this message translates to:
  /// **'مئة إجابة صحيحة'**
  String get chBadgeRight100Help;

  /// No description provided for @chBadgeSimilar.
  ///
  /// In ar, this message translates to:
  /// **'مميّز المتشابهات'**
  String get chBadgeSimilar;

  /// No description provided for @chBadgeSimilarHelp.
  ///
  /// In ar, this message translates to:
  /// **'خمس وعشرون آية متشابهة تلوتها صحيحة'**
  String get chBadgeSimilarHelp;

  /// No description provided for @chBadgeHardPage.
  ///
  /// In ar, this message translates to:
  /// **'صفحة دون نظرة'**
  String get chBadgeHardPage;

  /// No description provided for @chBadgeHardPageHelp.
  ///
  /// In ar, this message translates to:
  /// **'صفحة كاملة على «صعب» دون أي مساعدة'**
  String get chBadgeHardPageHelp;

  /// No description provided for @chBadgeHardHizb.
  ///
  /// In ar, this message translates to:
  /// **'حافظ الحزب'**
  String get chBadgeHardHizb;

  /// No description provided for @chBadgeHardHizbHelp.
  ///
  /// In ar, this message translates to:
  /// **'حزب كامل على «صعب» بنتيجة ٩٠ فأكثر'**
  String get chBadgeHardHizbHelp;

  /// No description provided for @chBadgeHardJuz.
  ///
  /// In ar, this message translates to:
  /// **'حافظ الجزء'**
  String get chBadgeHardJuz;

  /// No description provided for @chBadgeHardJuzHelp.
  ///
  /// In ar, this message translates to:
  /// **'جزء كامل على «صعب» بنتيجة ٩٠ فأكثر'**
  String get chBadgeHardJuzHelp;

  /// No description provided for @chBadgeEarned.
  ///
  /// In ar, this message translates to:
  /// **'وسام جديد: {name}'**
  String chBadgeEarned(String name);

  /// No description provided for @chPeeks.
  ///
  /// In ar, this message translates to:
  /// **'{n, plural, =1{نظرت إلى كلمة} =2{نظرت إلى كلمتين} few{نظرت إلى {n} كلمات} many{نظرت إلى {n} كلمة} other{نظرت إلى {n} كلمة}}'**
  String chPeeks(int n);

  /// No description provided for @chCompare.
  ///
  /// In ar, this message translates to:
  /// **'قارن بينهما'**
  String get chCompare;

  /// No description provided for @chResult3.
  ///
  /// In ar, this message translates to:
  /// **'ممتاز، بارك الله فيك!'**
  String get chResult3;

  /// No description provided for @chResult2.
  ///
  /// In ar, this message translates to:
  /// **'أحسنت!'**
  String get chResult2;

  /// No description provided for @chResult1.
  ///
  /// In ar, this message translates to:
  /// **'جيد، واصل المراجعة'**
  String get chResult1;

  /// No description provided for @chResult0.
  ///
  /// In ar, this message translates to:
  /// **'تحتاج مراجعة أكثر'**
  String get chResult0;

  /// No description provided for @chScore.
  ///
  /// In ar, this message translates to:
  /// **'{score} من 100'**
  String chScore(int score);

  /// No description provided for @chPassageDetails.
  ///
  /// In ar, this message translates to:
  /// **'تلوت {done} من {total} كلمة دون مساعدة'**
  String chPassageDetails(int done, int total);

  /// No description provided for @chRoundDetails.
  ///
  /// In ar, this message translates to:
  /// **'{right} صحيحة من {total}'**
  String chRoundDetails(int right, int total);

  /// No description provided for @chResultWeak.
  ///
  /// In ar, this message translates to:
  /// **'آيات تحتاج مراجعة'**
  String get chResultWeak;

  /// No description provided for @chResultWeakHelp.
  ///
  /// In ar, this message translates to:
  /// **'أضفناها إلى «مواضع تحتاج مراجعة» في صفحة التحدّيات.'**
  String get chResultWeakHelp;

  /// No description provided for @chAgain.
  ///
  /// In ar, this message translates to:
  /// **'أعِد التحدّي'**
  String get chAgain;

  /// No description provided for @chBackToChallenges.
  ///
  /// In ar, this message translates to:
  /// **'العودة إلى التحدّيات'**
  String get chBackToChallenges;

  /// No description provided for @chNoPassage.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر عرض هذا المقطع. اختر مقطعًا آخر.'**
  String get chNoPassage;

  /// No description provided for @chNoQuestions.
  ///
  /// In ar, this message translates to:
  /// **'لا أسئلة كافية فيما تحفظه. أضف المزيد إلى «ما أحفظه».'**
  String get chNoQuestions;

  /// No description provided for @chNoSimilar.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد آيات متشابهة فيما تحفظه. أضف سورًا أخرى إلى «ما أحفظه».'**
  String get chNoSimilar;

  /// No description provided for @chMemorizeNow.
  ///
  /// In ar, this message translates to:
  /// **'احفظها جيدًا، تختفي بعد {seconds} ث'**
  String chMemorizeNow(int seconds);

  /// No description provided for @chWordsDone.
  ///
  /// In ar, this message translates to:
  /// **'{done} من {total} كلمة'**
  String chWordsDone(int done, int total);

  /// No description provided for @chSheetOf.
  ///
  /// In ar, this message translates to:
  /// **'{n} / {total}'**
  String chSheetOf(int n, int total);

  /// No description provided for @chPreviewHint.
  ///
  /// In ar, this message translates to:
  /// **'ستختفي الكلمات ويبدأ الاستماع تلقائيًا'**
  String get chPreviewHint;

  /// No description provided for @chReady.
  ///
  /// In ar, this message translates to:
  /// **'جاهز'**
  String get chReady;

  /// No description provided for @chQuietPaused.
  ///
  /// In ar, this message translates to:
  /// **'توقّف الاستماع لطول الصمت، ولم يضع شيء. اضغط الميكروفون لتكمل من حيث توقفت.'**
  String get chQuietPaused;

  /// No description provided for @chQuietPausedRound.
  ///
  /// In ar, this message translates to:
  /// **'توقّف الاستماع لطول الصمت. اضغط الميكروفون لتجيب، أو استعن بالتلميح.'**
  String get chQuietPausedRound;

  /// No description provided for @chSkippedHint.
  ///
  /// In ar, this message translates to:
  /// **'تركتَ كلمات (باللون الأحمر). اتلُها لتكمل.'**
  String get chSkippedHint;

  /// No description provided for @chGapHint.
  ///
  /// In ar, this message translates to:
  /// **'تركتَ آية أو أكثر. اتلُها لتكمل.'**
  String get chGapHint;

  /// No description provided for @chReciteHint.
  ///
  /// In ar, this message translates to:
  /// **'اتلُ من حفظك، وتظهر الكلمات كلما تلوتها. اضغط مطولًا على كلمة لتراها.'**
  String get chReciteHint;

  /// No description provided for @chPausedHint.
  ///
  /// In ar, this message translates to:
  /// **'متوقف مؤقتًا. اضغط الميكروفون لتكمل.'**
  String get chPausedHint;

  /// No description provided for @chStartHint.
  ///
  /// In ar, this message translates to:
  /// **'اضغط الميكروفون وابدأ التلاوة من حفظك'**
  String get chStartHint;

  /// No description provided for @chFinish.
  ///
  /// In ar, this message translates to:
  /// **'إنهاء'**
  String get chFinish;

  /// No description provided for @chPause.
  ///
  /// In ar, this message translates to:
  /// **'إيقاف مؤقت'**
  String get chPause;

  /// No description provided for @chAskPage.
  ///
  /// In ar, this message translates to:
  /// **'اتلُ أول الصفحة {page}'**
  String chAskPage(int page);

  /// No description provided for @chAskNext.
  ///
  /// In ar, this message translates to:
  /// **'اتلُ الآية التي بعد هذه'**
  String get chAskNext;

  /// No description provided for @chAskSimilar.
  ///
  /// In ar, this message translates to:
  /// **'اتلُ الآية التي بعد هذه، وانتبه لمتشابهاتها'**
  String get chAskSimilar;

  /// No description provided for @chRight.
  ///
  /// In ar, this message translates to:
  /// **'إجابة صحيحة، أحسنت!'**
  String get chRight;

  /// No description provided for @chWrong.
  ///
  /// In ar, this message translates to:
  /// **'ليست هذه الآية المطلوبة'**
  String get chWrong;

  /// No description provided for @chWrongAt.
  ///
  /// In ar, this message translates to:
  /// **'تلوتَ من موضع آخر: {where}'**
  String chWrongAt(String where);

  /// No description provided for @chWrongAlike.
  ///
  /// In ar, this message translates to:
  /// **'خلطتَ بآية مشابهة: {where}'**
  String chWrongAlike(String where);

  /// No description provided for @chWentPast.
  ///
  /// In ar, this message translates to:
  /// **'تجاوزتَ الآية المطلوبة دون أن نسمعها بوضوح (سمعناك عند {where}). اضغط الميكروفون واتلُها هي.'**
  String chWentPast(String where);

  /// No description provided for @chHint.
  ///
  /// In ar, this message translates to:
  /// **'تلميح'**
  String get chHint;

  /// No description provided for @chShowMe.
  ///
  /// In ar, this message translates to:
  /// **'أظهر الإجابة'**
  String get chShowMe;

  /// No description provided for @chSeeResult.
  ///
  /// In ar, this message translates to:
  /// **'النتيجة'**
  String get chSeeResult;

  /// No description provided for @chListeningRound.
  ///
  /// In ar, this message translates to:
  /// **'نستمع… اتلُ الإجابة'**
  String get chListeningRound;

  /// No description provided for @chTapToAnswer.
  ///
  /// In ar, this message translates to:
  /// **'اضغط الميكروفون وأجب بالتلاوة'**
  String get chTapToAnswer;

  /// No description provided for @chWhichSurah.
  ///
  /// In ar, this message translates to:
  /// **'في أي سورة هذه الآية؟'**
  String get chWhichSurah;

  /// No description provided for @chWhichHizb.
  ///
  /// In ar, this message translates to:
  /// **'في أي حزب هذه الآية؟'**
  String get chWhichHizb;

  /// No description provided for @chWhichJuz.
  ///
  /// In ar, this message translates to:
  /// **'في أي جزء هذه الآية؟'**
  String get chWhichJuz;

  /// No description provided for @chWhichPage.
  ///
  /// In ar, this message translates to:
  /// **'في أي صفحة هذه الآية؟'**
  String get chWhichPage;

  /// No description provided for @chHowItEnds.
  ///
  /// In ar, this message translates to:
  /// **'بمَ تُختم هذه الآية؟'**
  String get chHowItEnds;

  /// No description provided for @chFinishEasyHelp.
  ///
  /// In ar, this message translates to:
  /// **'تُخفى الكلمة الأخيرة، والخيارات مختلفة عنها'**
  String get chFinishEasyHelp;

  /// No description provided for @chFinishMediumHelp.
  ///
  /// In ar, this message translates to:
  /// **'تُخفى الكلمة الأخيرة، والخيارات على فاصلتها'**
  String get chFinishMediumHelp;

  /// No description provided for @chFinishHardHelp.
  ///
  /// In ar, this message translates to:
  /// **'تُخفى الكلمتان الأخيرتان، والخيارات أقرب ما تكون إليهما'**
  String get chFinishHardHelp;

  /// No description provided for @badgesLessons.
  ///
  /// In ar, this message translates to:
  /// **'الدروس والتلاوة'**
  String get badgesLessons;

  /// No description provided for @levelLocked.
  ///
  /// In ar, this message translates to:
  /// **'مستواك ونقاطك وأوسمتك'**
  String get levelLocked;

  /// No description provided for @chBadgesThere.
  ///
  /// In ar, this message translates to:
  /// **'أوسمتك ومستواك'**
  String get chBadgesThere;

  /// No description provided for @notificationsTitle.
  ///
  /// In ar, this message translates to:
  /// **'الإشعارات'**
  String get notificationsTitle;

  /// No description provided for @notificationsNew.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{إشعار جديد} =2{إشعاران جديدان} few{{count} إشعارات جديدة} many{{count} إشعارًا جديدًا} other{{count} إشعار جديد}}'**
  String notificationsNew(int count);

  /// No description provided for @noticesHideAll.
  ///
  /// In ar, this message translates to:
  /// **'إخفاء الكل'**
  String get noticesHideAll;

  /// No description provided for @noticeHide.
  ///
  /// In ar, this message translates to:
  /// **'إخفاء'**
  String get noticeHide;

  /// No description provided for @noticeHidden.
  ///
  /// In ar, this message translates to:
  /// **'أُخفي الإشعار'**
  String get noticeHidden;

  /// No description provided for @noticesHidden.
  ///
  /// In ar, this message translates to:
  /// **'أُخفيت الإشعارات'**
  String get noticesHidden;

  /// No description provided for @noticesEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لا إشعارات الآن'**
  String get noticesEmpty;

  /// No description provided for @noticesEmptyHelp.
  ///
  /// In ar, this message translates to:
  /// **'هنا تجد أوسمتك الجديدة، والمستويات التي تبلغها، وكل جديد في تلقين.'**
  String get noticesEmptyHelp;

  /// No description provided for @noticeLevel.
  ///
  /// In ar, this message translates to:
  /// **'بلغت المستوى {n}'**
  String noticeLevel(int n);

  /// No description provided for @noticeLevelHelp.
  ///
  /// In ar, this message translates to:
  /// **'أحسنت! اضغط لترى نقاطك وأوسمتك.'**
  String get noticeLevelHelp;

  /// No description provided for @noticeUpdate.
  ///
  /// In ar, this message translates to:
  /// **'إصدار جديد من تلقين: {version}'**
  String noticeUpdate(String version);

  /// No description provided for @noticeUpdateHelp.
  ///
  /// In ar, this message translates to:
  /// **'حدّث التطبيق لتحصل على الجديد.'**
  String get noticeUpdateHelp;

  /// No description provided for @noticePlanEnds.
  ///
  /// In ar, this message translates to:
  /// **'تنتهي باقتك قريبًا'**
  String get noticePlanEnds;

  /// No description provided for @noticePlanEndsHelp.
  ///
  /// In ar, this message translates to:
  /// **'{plan}: حتى {date}'**
  String noticePlanEndsHelp(String plan, String date);

  /// No description provided for @noticeNow.
  ///
  /// In ar, this message translates to:
  /// **'الآن'**
  String get noticeNow;

  /// No description provided for @noticeMinutes.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{منذ دقيقة} =2{منذ دقيقتين} few{منذ {count} دقائق} other{منذ {count} دقيقة}}'**
  String noticeMinutes(int count);

  /// No description provided for @noticeHours.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{منذ ساعة} =2{منذ ساعتين} few{منذ {count} ساعات} other{منذ {count} ساعة}}'**
  String noticeHours(int count);

  /// No description provided for @noticeYesterday.
  ///
  /// In ar, this message translates to:
  /// **'أمس'**
  String get noticeYesterday;

  /// No description provided for @chCountOther.
  ///
  /// In ar, this message translates to:
  /// **'عدد آخر'**
  String get chCountOther;

  /// No description provided for @chCountUpTo.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =0{لا أسئلة فيما اخترت} =1{سؤال واحد فقط فيما اخترت} =2{سؤالان فقط فيما اخترت} few{حتى {count} أسئلة فيما اخترت} many{حتى {count} سؤالًا فيما اخترت} other{حتى {count} سؤال فيما اخترت}}'**
  String chCountUpTo(int count);

  /// No description provided for @chCountRange.
  ///
  /// In ar, this message translates to:
  /// **'من 1 إلى {most}'**
  String chCountRange(int most);

  /// No description provided for @stepListenWhole.
  ///
  /// In ar, this message translates to:
  /// **'استمع إلى المقطع كاملًا'**
  String get stepListenWhole;

  /// No description provided for @stepListenPart.
  ///
  /// In ar, this message translates to:
  /// **'استمع إلى الجزء {n}'**
  String stepListenPart(int n);

  /// No description provided for @stepRepeatWhole.
  ///
  /// In ar, this message translates to:
  /// **'ردّد المقطع كاملًا'**
  String get stepRepeatWhole;

  /// No description provided for @stepRepeatPart.
  ///
  /// In ar, this message translates to:
  /// **'ردّد الجزء {n}'**
  String stepRepeatPart(int n);

  /// No description provided for @stepRepeatParts.
  ///
  /// In ar, this message translates to:
  /// **'ردّد الأجزاء {a}–{b} معًا'**
  String stepRepeatParts(int a, int b);

  /// No description provided for @stepTestPart.
  ///
  /// In ar, this message translates to:
  /// **'سمّع الجزء {n} من حفظك'**
  String stepTestPart(int n);

  /// No description provided for @stepTestWhole.
  ///
  /// In ar, this message translates to:
  /// **'سمّع المقطع من حفظك للتمرين'**
  String get stepTestWhole;

  /// No description provided for @stepReciteAll.
  ///
  /// In ar, this message translates to:
  /// **'سمّع المقطع كاملًا من حفظك'**
  String get stepReciteAll;

  /// No description provided for @stepAyahs.
  ///
  /// In ar, this message translates to:
  /// **'الآيات {a}–{b}'**
  String stepAyahs(int a, int b);

  /// No description provided for @stepAyah.
  ///
  /// In ar, this message translates to:
  /// **'الآية {a}'**
  String stepAyah(int a);

  /// No description provided for @stepAyahPart.
  ///
  /// In ar, this message translates to:
  /// **'من الآية {a}'**
  String stepAyahPart(int a);

  /// No description provided for @stepAyahsFromTo.
  ///
  /// In ar, this message translates to:
  /// **'من الآية {a} إلى الآية {b}'**
  String stepAyahsFromTo(int a, int b);

  /// No description provided for @stepOf.
  ///
  /// In ar, this message translates to:
  /// **'الخطوة {n} من {total}'**
  String stepOf(int n, int total);

  /// No description provided for @stepsAll.
  ///
  /// In ar, this message translates to:
  /// **'كل الخطوات'**
  String get stepsAll;

  /// No description provided for @stepsAllHelp.
  ///
  /// In ar, this message translates to:
  /// **'اضغط على خطوة لتنتقل إليها.'**
  String get stepsAllHelp;

  /// No description provided for @testHint.
  ///
  /// In ar, this message translates to:
  /// **'النص مخفي: سمّع الجزء من حفظك، ويظهر ما تقوله. اضغط مطولًا على كلمة لتراها.'**
  String get testHint;

  /// No description provided for @holdAyahTip.
  ///
  /// In ar, this message translates to:
  /// **'اضغط مطولًا على آية لتسمعها وحدها أو تقرأ تفسيرها.'**
  String get holdAyahTip;

  /// No description provided for @planWay.
  ///
  /// In ar, this message translates to:
  /// **'طريقة الحفظ'**
  String get planWay;

  /// No description provided for @wayWhole.
  ///
  /// In ar, this message translates to:
  /// **'المقطع كاملًا'**
  String get wayWhole;

  /// No description provided for @wayParts.
  ///
  /// In ar, this message translates to:
  /// **'أجزاء ثم الكل'**
  String get wayParts;

  /// No description provided for @wayLinked.
  ///
  /// In ar, this message translates to:
  /// **'أجزاء مترابطة'**
  String get wayLinked;

  /// No description provided for @wayAyahs.
  ///
  /// In ar, this message translates to:
  /// **'آية آية مع الربط'**
  String get wayAyahs;

  /// No description provided for @wayWholeHelp.
  ///
  /// In ar, this message translates to:
  /// **'تستمع إلى المقطع كله وتردّده، ثم تسمّعه من حفظك.'**
  String get wayWholeHelp;

  /// No description provided for @wayPartsHelp.
  ///
  /// In ar, this message translates to:
  /// **'ثلاثة أجزاء: تستمع إلى كل جزء وتردّده، ثم تردّد المقطع كاملًا.'**
  String get wayPartsHelp;

  /// No description provided for @wayLinkedHelp.
  ///
  /// In ar, this message translates to:
  /// **'ثلاثة أجزاء: كل جزء تستمع إليه وتردّده ثم تربطه بما قبله، ثم تردّد المقطع كاملًا.'**
  String get wayLinkedHelp;

  /// No description provided for @wayAyahsHelp.
  ///
  /// In ar, this message translates to:
  /// **'كل آية تستمع إليها وتردّدها، ثم تربطها بالآيات قبلها.'**
  String get wayAyahsHelp;

  /// No description provided for @wayMine.
  ///
  /// In ar, this message translates to:
  /// **'طرقي'**
  String get wayMine;

  /// No description provided for @wayNew.
  ///
  /// In ar, this message translates to:
  /// **'اصنع طريقتك'**
  String get wayNew;

  /// No description provided for @wayCustomize.
  ///
  /// In ar, this message translates to:
  /// **'خصّصها'**
  String get wayCustomize;

  /// No description provided for @wayEditOwn.
  ///
  /// In ar, this message translates to:
  /// **'عدّلها'**
  String get wayEditOwn;

  /// No description provided for @wayDeleteAsk.
  ///
  /// In ar, this message translates to:
  /// **'حذف «{name}»؟ الخطط التي صُنعت بها تبقى كما هي.'**
  String wayDeleteAsk(String name);

  /// No description provided for @wayThisPlan.
  ///
  /// In ar, this message translates to:
  /// **'طريقة هذه الخطة'**
  String get wayThisPlan;

  /// No description provided for @wayTitleNew.
  ///
  /// In ar, this message translates to:
  /// **'طريقة جديدة'**
  String get wayTitleNew;

  /// No description provided for @wayTitleEdit.
  ///
  /// In ar, this message translates to:
  /// **'تعديل الطريقة'**
  String get wayTitleEdit;

  /// No description provided for @wayName.
  ///
  /// In ar, this message translates to:
  /// **'اسم الطريقة'**
  String get wayName;

  /// No description provided for @wayNameDefault.
  ///
  /// In ar, this message translates to:
  /// **'طريقتي {n}'**
  String wayNameDefault(int n);

  /// No description provided for @wayCut.
  ///
  /// In ar, this message translates to:
  /// **'قسّم المقطع'**
  String get wayCut;

  /// No description provided for @wayCutWhole.
  ///
  /// In ar, this message translates to:
  /// **'كاملًا'**
  String get wayCutWhole;

  /// No description provided for @wayCutParts.
  ///
  /// In ar, this message translates to:
  /// **'أجزاء'**
  String get wayCutParts;

  /// No description provided for @wayCutAyahs.
  ///
  /// In ar, this message translates to:
  /// **'آيات'**
  String get wayCutAyahs;

  /// No description provided for @wayPartsCount.
  ///
  /// In ar, this message translates to:
  /// **'عدد الأجزاء'**
  String get wayPartsCount;

  /// No description provided for @wayAyahsAPart.
  ///
  /// In ar, this message translates to:
  /// **'آيات في كل جزء'**
  String get wayAyahsAPart;

  /// No description provided for @wayCutHelpWhole.
  ///
  /// In ar, this message translates to:
  /// **'المقطع كله دفعة واحدة، كما في الطريقة المعتادة.'**
  String get wayCutHelpWhole;

  /// No description provided for @wayCutHelpParts.
  ///
  /// In ar, this message translates to:
  /// **'أجزاء متقاربة الطول تنتهي عند نهايات الآيات، أو عند الوقف داخل الآية الطويلة.'**
  String get wayCutHelpParts;

  /// No description provided for @wayCutHelpAyahs.
  ///
  /// In ar, this message translates to:
  /// **'كل جزء آية أو بضع آيات، وآخر جزء قصير جدًا يُضمّ إلى ما قبله.'**
  String get wayCutHelpAyahs;

  /// No description provided for @wayFirst.
  ///
  /// In ar, this message translates to:
  /// **'قبل البدء: استمع إلى المقطع كاملًا'**
  String get wayFirst;

  /// No description provided for @wayEachPart.
  ///
  /// In ar, this message translates to:
  /// **'لكل جزء'**
  String get wayEachPart;

  /// No description provided for @wayTheLesson.
  ///
  /// In ar, this message translates to:
  /// **'المقطع'**
  String get wayTheLesson;

  /// No description provided for @wayListen.
  ///
  /// In ar, this message translates to:
  /// **'استمع إلى القارئ'**
  String get wayListen;

  /// No description provided for @wayRepeat.
  ///
  /// In ar, this message translates to:
  /// **'ردّد والنص أمامك'**
  String get wayRepeat;

  /// No description provided for @wayTest.
  ///
  /// In ar, this message translates to:
  /// **'سمّع من حفظك للتمرين'**
  String get wayTest;

  /// No description provided for @wayLink.
  ///
  /// In ar, this message translates to:
  /// **'اربط كل جزء جديد'**
  String get wayLink;

  /// No description provided for @wayLinkNone.
  ///
  /// In ar, this message translates to:
  /// **'لا'**
  String get wayLinkNone;

  /// No description provided for @wayLinkAll.
  ///
  /// In ar, this message translates to:
  /// **'بكل ما قبله'**
  String get wayLinkAll;

  /// No description provided for @wayLinkPrevious.
  ///
  /// In ar, this message translates to:
  /// **'بالذي قبله'**
  String get wayLinkPrevious;

  /// No description provided for @wayLinkRepeat.
  ///
  /// In ar, this message translates to:
  /// **'ردّدها معًا'**
  String get wayLinkRepeat;

  /// No description provided for @wayEnd.
  ///
  /// In ar, this message translates to:
  /// **'في الختام: ردّد المقطع كاملًا'**
  String get wayEnd;

  /// No description provided for @wayLast.
  ///
  /// In ar, this message translates to:
  /// **'ثم تسمّع المقطع كاملًا من حفظك: آخر خطوة دائمًا، ومنها النجوم.'**
  String get wayLast;

  /// No description provided for @waySteps.
  ///
  /// In ar, this message translates to:
  /// **'خطوات المقطع'**
  String get waySteps;

  /// No description provided for @wayExample.
  ///
  /// In ar, this message translates to:
  /// **'مثال: {lesson}'**
  String wayExample(String lesson);

  /// No description provided for @wayStepsCount.
  ///
  /// In ar, this message translates to:
  /// **'عدد الخطوات: {n}'**
  String wayStepsCount(int n);

  /// No description provided for @wayMore.
  ///
  /// In ar, this message translates to:
  /// **'و{n} خطوات أخرى'**
  String wayMore(int n);

  /// No description provided for @waySave.
  ///
  /// In ar, this message translates to:
  /// **'احفظها واستعملها'**
  String get waySave;

  /// No description provided for @wayGuideTitle.
  ///
  /// In ar, this message translates to:
  /// **'كيف تصنع طريقتك؟'**
  String get wayGuideTitle;

  /// No description provided for @wayGuide.
  ///
  /// In ar, this message translates to:
  /// **'قسّم مقطعك كما تحفظ: كاملًا، أو أجزاءً متقاربة الطول، أو آيةً آية. ثم اختر لكل جزء كم مرة تستمع إلى القارئ، وكم مرة تردّده والنص أمامك، وإن شئت تسمّعه من حفظك. واربط كل جزء جديد بما قبله ليتماسك حفظك، ثم ردّد المقطع كاملًا في الختام.\n\nمثال: صفحة في اليوم في ثلاثة أجزاء. كل جزء تستمع إليه 3 مرات وتردّده 10، وبعد كل جزء جديد تردّده مع ما قبله 5 مرات، وفي الختام تردّد الصفحة كلها 10 مرات، ثم تسمّعها من حفظك.\n\nتظهر خطوات المقطع مرقّمة كما ستكون في دروسك، وتُحفظ طريقتك لتستعملها في خططك القادمة.'**
  String get wayGuide;

  /// No description provided for @waySumParts.
  ///
  /// In ar, this message translates to:
  /// **'{n} أجزاء'**
  String waySumParts(int n);

  /// No description provided for @waySumAyahs.
  ///
  /// In ar, this message translates to:
  /// **'{n} آيات لكل جزء'**
  String waySumAyahs(int n);

  /// No description provided for @waySumAyah.
  ///
  /// In ar, this message translates to:
  /// **'آية آية'**
  String get waySumAyah;

  /// No description provided for @waySumListen.
  ///
  /// In ar, this message translates to:
  /// **'استماع {n}'**
  String waySumListen(int n);

  /// No description provided for @waySumRepeat.
  ///
  /// In ar, this message translates to:
  /// **'ترديد {n}'**
  String waySumRepeat(int n);

  /// No description provided for @waySumTest.
  ///
  /// In ar, this message translates to:
  /// **'تسميع {n}'**
  String waySumTest(int n);

  /// No description provided for @waySumLink.
  ///
  /// In ar, this message translates to:
  /// **'ربط ×{n}'**
  String waySumLink(int n);

  /// No description provided for @waySumEnd.
  ///
  /// In ar, this message translates to:
  /// **'الكل ×{n}'**
  String waySumEnd(int n);

  /// No description provided for @waySumFirst.
  ///
  /// In ar, this message translates to:
  /// **'الكل أولًا ×{n}'**
  String waySumFirst(int n);

  /// No description provided for @howWay.
  ///
  /// In ar, this message translates to:
  /// **'المقطع كله دفعة واحدة، أو مقسّمًا أجزاءً تحفظ كلًّا منها ثم تربطها: اختر طريقة جاهزة أو اصنع طريقتك في «طريقة الحفظ».'**
  String get howWay;

  /// No description provided for @wayRestore.
  ///
  /// In ar, this message translates to:
  /// **'كما كانت في الأصل'**
  String get wayRestore;

  /// No description provided for @wayEditReady.
  ///
  /// In ar, this message translates to:
  /// **'عدّل «{name}»'**
  String wayEditReady(String name);

  /// No description provided for @planOrReady.
  ///
  /// In ar, this message translates to:
  /// **'أو ابدأ بخطة جاهزة'**
  String get planOrReady;

  /// No description provided for @planPageDays.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{صفحة كل يوم · يوم واحد} =2{صفحة كل يوم · يومان} few{صفحة كل يوم · {count} أيام} many{صفحة كل يوم · {count} يومًا} other{صفحة كل يوم · {count} يوم}}'**
  String planPageDays(int count);

  /// No description provided for @planReviewDays.
  ///
  /// In ar, this message translates to:
  /// **'أيام المراجعة'**
  String get planReviewDays;

  /// No description provided for @planReviewDaysHelp.
  ///
  /// In ar, this message translates to:
  /// **'في هذه الأيام لا تحفظ جديدًا: تراجع ما حفظته بالتناوب، يومًا بعد يوم، لا أكثر مما تحدّده لليوم.'**
  String get planReviewDaysHelp;

  /// No description provided for @planReviewNone.
  ///
  /// In ar, this message translates to:
  /// **'بلا أيام للمراجعة فقط'**
  String get planReviewNone;

  /// No description provided for @planReviewMost.
  ///
  /// In ar, this message translates to:
  /// **'أقصى مراجعة في اليوم'**
  String get planReviewMost;

  /// No description provided for @reviewUnitPage.
  ///
  /// In ar, this message translates to:
  /// **'صفحات'**
  String get reviewUnitPage;

  /// No description provided for @reviewUnitHizb.
  ///
  /// In ar, this message translates to:
  /// **'أحزاب'**
  String get reviewUnitHizb;

  /// No description provided for @reviewUnitJuz.
  ///
  /// In ar, this message translates to:
  /// **'أجزاء'**
  String get reviewUnitJuz;

  /// No description provided for @reviewPages.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{صفحة} =2{صفحتان} few{{count} صفحات} many{{count} صفحة} other{{count} صفحة}}'**
  String reviewPages(int count);

  /// No description provided for @reviewHizbs.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{حزب} =2{حزبان} few{{count} أحزاب} many{{count} حزبًا} other{{count} حزب}}'**
  String reviewHizbs(int count);

  /// No description provided for @reviewJuzs.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{جزء} =2{جزآن} few{{count} أجزاء} many{{count} جزءًا} other{{count} جزء}}'**
  String reviewJuzs(int count);

  /// No description provided for @planReviewSummary.
  ///
  /// In ar, this message translates to:
  /// **'{days} · حتى {most}'**
  String planReviewSummary(String days, String most);

  /// No description provided for @reviewDayTitle.
  ///
  /// In ar, this message translates to:
  /// **'يوم مراجعة'**
  String get reviewDayTitle;

  /// No description provided for @reviewDayAll.
  ///
  /// In ar, this message translates to:
  /// **'اليوم يوم مراجعة: لا حفظ جديد، راجع كل ما حفظته ({what}).'**
  String reviewDayAll(String what);

  /// No description provided for @reviewDayShare.
  ///
  /// In ar, this message translates to:
  /// **'اليوم يوم مراجعة: لا حفظ جديد. راجع {what} مما حفظته، والباقي في أيام المراجعة القادمة.'**
  String reviewDayShare(String what);

  /// No description provided for @reviewDayDone.
  ///
  /// In ar, this message translates to:
  /// **'أتممت مراجعة اليوم.'**
  String get reviewDayDone;

  /// No description provided for @reviewedToday.
  ///
  /// In ar, this message translates to:
  /// **'راجعته اليوم'**
  String get reviewedToday;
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
