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

  /// No description provided for @homeToday.
  ///
  /// In ar, this message translates to:
  /// **'اليوم'**
  String get homeToday;

  /// No description provided for @homeMemorize.
  ///
  /// In ar, this message translates to:
  /// **'الحفظ والمراجعة'**
  String get homeMemorize;

  /// No description provided for @homeLearn.
  ///
  /// In ar, this message translates to:
  /// **'تعلّم وافهم'**
  String get homeLearn;

  /// No description provided for @adhkarTitle.
  ///
  /// In ar, this message translates to:
  /// **'أذكار المسلم'**
  String get adhkarTitle;

  /// No description provided for @adhkarHelp.
  ///
  /// In ar, this message translates to:
  /// **'مجموعة من الأذكار والأدعية التي يحتاجها المسلم في حياته اليومية.'**
  String get adhkarHelp;

  /// No description provided for @tafsirTitle.
  ///
  /// In ar, this message translates to:
  /// **'التفسير'**
  String get tafsirTitle;

  /// No description provided for @tafsirHelp.
  ///
  /// In ar, this message translates to:
  /// **'الميسر والسعدي وابن كثير وغيرها'**
  String get tafsirHelp;

  /// No description provided for @asbabTitle.
  ///
  /// In ar, this message translates to:
  /// **'أسباب النزول'**
  String get asbabTitle;

  /// No description provided for @asbabHelp.
  ///
  /// In ar, this message translates to:
  /// **'لماذا نزلت الآية وفي أي سياق'**
  String get asbabHelp;

  /// No description provided for @surahInfoTitle.
  ///
  /// In ar, this message translates to:
  /// **'التعريف بالسور'**
  String get surahInfoTitle;

  /// No description provided for @surahInfoHelp.
  ///
  /// In ar, this message translates to:
  /// **'أسماء كل سورة ومقاصدها وفضائلها'**
  String get surahInfoHelp;

  /// No description provided for @surahInfoNote.
  ///
  /// In ar, this message translates to:
  /// **'اختر سورة لتعرف أسماءها ومقصدها وفضائلها'**
  String get surahInfoNote;

  /// No description provided for @surahInfoOpen.
  ///
  /// In ar, this message translates to:
  /// **'التعريف بالسورة'**
  String get surahInfoOpen;

  /// No description provided for @surahInfoMakki.
  ///
  /// In ar, this message translates to:
  /// **'مكية'**
  String get surahInfoMakki;

  /// No description provided for @surahInfoMadani.
  ///
  /// In ar, this message translates to:
  /// **'مدنية'**
  String get surahInfoMadani;

  /// No description provided for @surahInfoOrder.
  ///
  /// In ar, this message translates to:
  /// **'ترتيبها في النزول: {n}'**
  String surahInfoOrder(int n);

  /// No description provided for @surahInfoGoal.
  ///
  /// In ar, this message translates to:
  /// **'مقصدها'**
  String get surahInfoGoal;

  /// No description provided for @surahInfoNames.
  ///
  /// In ar, this message translates to:
  /// **'أسماؤها'**
  String get surahInfoNames;

  /// No description provided for @surahInfoVirtues.
  ///
  /// In ar, this message translates to:
  /// **'فضائلها'**
  String get surahInfoVirtues;

  /// No description provided for @surahInfoBukhari.
  ///
  /// In ar, this message translates to:
  /// **'أخرجه البخاري'**
  String get surahInfoBukhari;

  /// No description provided for @surahInfoMuslim.
  ///
  /// In ar, this message translates to:
  /// **'أخرجه مسلم'**
  String get surahInfoMuslim;

  /// No description provided for @surahInfoBoth.
  ///
  /// In ar, this message translates to:
  /// **'أخرجه البخاري ومسلم'**
  String get surahInfoBoth;

  /// No description provided for @surahInfoGrade.
  ///
  /// In ar, this message translates to:
  /// **'الحكم على الحديث: {grade}'**
  String surahInfoGrade(String grade);

  /// No description provided for @surahInfoMore.
  ///
  /// In ar, this message translates to:
  /// **'أحاديث أخرى ({count})'**
  String surahInfoMore(int count);

  /// No description provided for @surahInfoHadiths.
  ///
  /// In ar, this message translates to:
  /// **'الأحاديث المعروضة: ما في الصحيحين، وما حُكم عليه بالصحة أو الحسن'**
  String get surahInfoHadiths;

  /// No description provided for @quranBack.
  ///
  /// In ar, this message translates to:
  /// **'العودة إلى صفحة {n}'**
  String quranBack(int n);

  /// No description provided for @wordsTitle.
  ///
  /// In ar, this message translates to:
  /// **'معاني الكلمات'**
  String get wordsTitle;

  /// No description provided for @wordsHelp.
  ///
  /// In ar, this message translates to:
  /// **'شرح لمعاني كلمات القرآن الكريم.'**
  String get wordsHelp;

  /// No description provided for @tajweedTitle.
  ///
  /// In ar, this message translates to:
  /// **'أحكام التجويد'**
  String get tajweedTitle;

  /// No description provided for @tajweedHelp.
  ///
  /// In ar, this message translates to:
  /// **'كتب في أحكام رواية ورش'**
  String get tajweedHelp;

  /// No description provided for @mutunTitle.
  ///
  /// In ar, this message translates to:
  /// **'المتون القرآنية'**
  String get mutunTitle;

  /// No description provided for @mutunHelp.
  ///
  /// In ar, this message translates to:
  /// **'مجموعة من المتون في التجويد للقراءة والحفظ.'**
  String get mutunHelp;

  /// No description provided for @hadithTitle.
  ///
  /// In ar, this message translates to:
  /// **'الأحاديث'**
  String get hadithTitle;

  /// No description provided for @hadithHelp.
  ///
  /// In ar, this message translates to:
  /// **'مجموعة من الأحاديث النبوية مع شرح مبسّط لمعانيها.'**
  String get hadithHelp;

  /// No description provided for @navAccount.
  ///
  /// In ar, this message translates to:
  /// **'حسابي'**
  String get navAccount;

  /// No description provided for @navSupport.
  ///
  /// In ar, this message translates to:
  /// **'ادعمنا'**
  String get navSupport;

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

  /// No description provided for @homeIndexSearch.
  ///
  /// In ar, this message translates to:
  /// **'الفهرس والبحث'**
  String get homeIndexSearch;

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

  /// No description provided for @soonBadge.
  ///
  /// In ar, this message translates to:
  /// **'قريبًا إن شاء الله'**
  String get soonBadge;

  /// No description provided for @followOnlyTitle.
  ///
  /// In ar, this message translates to:
  /// **'لم نفعّل ميزة كشف الأخطاء بعد.'**
  String get followOnlyTitle;

  /// No description provided for @followOnlyBody.
  ///
  /// In ar, this message translates to:
  /// **'التطبيق يتابع تلاوتك فقط، ولا ينبّهك إن أخطأت.'**
  String get followOnlyBody;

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
  /// **'ابحث عن الآية بصوتك أو بالكتابة، وانتقل مباشرةً إلى موضعها في المصحف.'**
  String get modeFindHelp;

  /// No description provided for @disclaimer.
  ///
  /// In ar, this message translates to:
  /// **'يعمل كشف الأخطاء بنموذج ذكاء اصطناعي وقد يخطئ؛ فهو للإعانة فقط وليس بديلًا عن شيخ متقن مُجاز.'**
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
  /// **'غير متاح حاليًا'**
  String get deviceServer;

  /// No description provided for @deviceSlow.
  ///
  /// In ar, this message translates to:
  /// **'جهازك بطيء في متابعة التلاوة.'**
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

  /// No description provided for @searchTitle.
  ///
  /// In ar, this message translates to:
  /// **'ابحث'**
  String get searchTitle;

  /// No description provided for @searchAllHint.
  ///
  /// In ar, this message translates to:
  /// **'سورة أو صفحة أو كلمات من آية'**
  String get searchAllHint;

  /// No description provided for @goToPage.
  ///
  /// In ar, this message translates to:
  /// **'انتقل إلى الصفحة {page}'**
  String goToPage(int page);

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

  /// No description provided for @unsavedTitle.
  ///
  /// In ar, this message translates to:
  /// **'لم تحفظ التغييرات.'**
  String get unsavedTitle;

  /// No description provided for @unsavedLeave.
  ///
  /// In ar, this message translates to:
  /// **'اخرج دون حفظ'**
  String get unsavedLeave;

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
  /// **'ابحث عن آية بتلاوة بضع كلمات عبر الميكروفون، أو بكتابتها في خانة البحث.'**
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

  /// No description provided for @findTypeHint.
  ///
  /// In ar, this message translates to:
  /// **'أو اكتب كلمات من الآية'**
  String get findTypeHint;

  /// No description provided for @findTypedNone.
  ///
  /// In ar, this message translates to:
  /// **'لم نجد آية بهذه الكلمات. تحقّق مما كتبت، أو جرّب كلمات أخرى من الآية.'**
  String get findTypedNone;

  /// No description provided for @findSurahs.
  ///
  /// In ar, this message translates to:
  /// **'السور'**
  String get findSurahs;

  /// No description provided for @findHizbs.
  ///
  /// In ar, this message translates to:
  /// **'حزب'**
  String get findHizbs;

  /// No description provided for @findJuzs.
  ///
  /// In ar, this message translates to:
  /// **'جزء'**
  String get findJuzs;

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

  /// No description provided for @errorNoMic.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد ميكروفون.'**
  String get errorNoMic;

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

  /// No description provided for @quranTextSizeHelp.
  ///
  /// In ar, this message translates to:
  /// **'كلما كبر الخط طالت الصفحة، مرّر للأسفل لتكملها'**
  String get quranTextSizeHelp;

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
  /// **'إظهار الهامش حول النص، أو إخفاؤه لتكبير الكلمات'**
  String get pageMarginsHelp;

  /// No description provided for @pageAlike.
  ///
  /// In ar, this message translates to:
  /// **'إبراز المتشابهات'**
  String get pageAlike;

  /// No description provided for @pageAlikeHelp.
  ///
  /// In ar, this message translates to:
  /// **'تظليل خفيف للآيات المتشابهة، اضغط مطولًا على الآية لتراها'**
  String get pageAlikeHelp;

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
  /// **'تشغيل صوت تنبيهي عند بدء التلاوة وإيقافها'**
  String get soundsHelp;

  /// No description provided for @micAskTitle.
  ///
  /// In ar, this message translates to:
  /// **'أيّ ميكروفون تستعمل؟'**
  String get micAskTitle;

  /// No description provided for @micAskText.
  ///
  /// In ar, this message translates to:
  /// **'إذا كان الهاتف قريبًا منك، استخدم ميكروفون الهاتف للحصول على أفضل جودة صوت.'**
  String get micAskText;

  /// No description provided for @micDevice.
  ///
  /// In ar, this message translates to:
  /// **'ميكروفون الهاتف'**
  String get micDevice;

  /// No description provided for @micHeadset.
  ///
  /// In ar, this message translates to:
  /// **'ميكروفون السماعة'**
  String get micHeadset;

  /// No description provided for @micDontAsk.
  ///
  /// In ar, this message translates to:
  /// **'لا تسألني مرة أخرى'**
  String get micDontAsk;

  /// No description provided for @micDontAskHelp.
  ///
  /// In ar, this message translates to:
  /// **'يمكنك تغيير ذلك من الإعدادات'**
  String get micDontAskHelp;

  /// No description provided for @micSetting.
  ///
  /// In ar, this message translates to:
  /// **'الميكروفون مع سماعة بلوتوث'**
  String get micSetting;

  /// No description provided for @micAsk.
  ///
  /// In ar, this message translates to:
  /// **'اسألني'**
  String get micAsk;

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
  /// **'سرعة الجهاز غير كافية لتتبّع التلاوة. يمكنك القراءة والاستماع كالمعتاد، أو استخدام جهاز أسرع لتتبّع تلاوتك.'**
  String get errorEarSlow;

  /// No description provided for @errorEarBehind.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر مواصلة التتبّع بالسرعة المطلوبة. أغلق بعض التطبيقات الأخرى وحاول مجددًا.'**
  String get errorEarBehind;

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
  /// **'اضغط مطوّلًا على كلمة مخفية لتراها'**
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
  /// **'آيات متشابهة قد يخلط بينها الحافظ، مع تمييز الكلمات المختلفة بالألوان. اضغط على أي آية لفتحها في المصحف.'**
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
  /// **'أخفِ المتشابهات واختبر قدرتك على تذكّرها بنفسك.'**
  String get mutReviewHelp;

  /// No description provided for @mutWholeSurah.
  ///
  /// In ar, this message translates to:
  /// **'كل متشابهات سورة {name}'**
  String mutWholeSurah(String name);

  /// No description provided for @mutNone.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد متشابهات مسجّلة هنا.'**
  String get mutNone;

  /// No description provided for @mutShow.
  ///
  /// In ar, this message translates to:
  /// **'اعرض المتشابهات ({count})'**
  String mutShow(int count);

  /// No description provided for @mutLikeIt.
  ///
  /// In ar, this message translates to:
  /// **'الآيات التي تشبهها ({count})'**
  String mutLikeIt(int count);

  /// No description provided for @mutDiffer.
  ///
  /// In ar, this message translates to:
  /// **'الكلمات الملوّنة تختلف عنها'**
  String get mutDiffer;

  /// No description provided for @mutSearch.
  ///
  /// In ar, this message translates to:
  /// **'ابحث عن آية بكتابتها أو بتلاوتها'**
  String get mutSearch;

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
  /// **'لا توجد متشابهات مسجّلة لهذه الآية'**
  String get mutNoneAyah;

  /// No description provided for @mutCredit.
  ///
  /// In ar, this message translates to:
  /// **'المصدر: بيانات Quran_Mutashabihat_Data من Waqar144 (برخصة CC0)، المستندة إلى عمل القارئ إدريس العاصم رحمه الله. حُوّلت من ترقيم حفص إلى ترقيم ورش، وقد لا تتطابق بعض المتشابهات مع رواية ورش لاختلاف الروايتين.'**
  String get mutCredit;

  /// No description provided for @signOut.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل الخروج'**
  String get signOut;

  /// No description provided for @signOutTitle.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل الخروج؟'**
  String get signOutTitle;

  /// No description provided for @signOutBody.
  ///
  /// In ar, this message translates to:
  /// **'بياناتك محفوظة في حسابك، وستجدها عند تسجيل الدخول مجددًا.'**
  String get signOutBody;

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

  /// No description provided for @streakCaption.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{يوم على التوالي} =2{يومان على التوالي} few{أيام على التوالي} many{يومًا على التوالي} other{يوم على التوالي}}'**
  String streakCaption(int count);

  /// No description provided for @streakDays.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =0{إحصائياتك} =1{يوم واحد على التوالي} =2{يومان على التوالي} few{{count} أيام على التوالي} many{{count} يومًا على التوالي} other{{count} يوم على التوالي}}'**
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
  /// **'جزء'**
  String get statsByJuz;

  /// No description provided for @statsByHizb.
  ///
  /// In ar, this message translates to:
  /// **'حزب'**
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
  /// **'كم حزب كل يوم؟'**
  String get wirdCustomHizbs;

  /// No description provided for @wirdCustomJuzs.
  ///
  /// In ar, this message translates to:
  /// **'كم جزء كل يوم؟'**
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

  /// No description provided for @wirdMarkAsk.
  ///
  /// In ar, this message translates to:
  /// **'هل أتممت وردك اليوم؟'**
  String get wirdMarkAsk;

  /// No description provided for @wirdMarkYes.
  ///
  /// In ar, this message translates to:
  /// **'نعم، أتممته'**
  String get wirdMarkYes;

  /// No description provided for @wirdMarkedToday.
  ///
  /// In ar, this message translates to:
  /// **'أتممت ورد اليوم'**
  String get wirdMarkedToday;

  /// No description provided for @wirdUnmark.
  ///
  /// In ar, this message translates to:
  /// **'استرجاع'**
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
  /// **'الإشعارات غير مفعّلة. فعّلها من إعدادات جهازك لاستقبال التذكيرات.'**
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
  /// **'اضغط على الميكروفون وردّد الآيات كما تظهر أمامك. تُحتسب لك كل تلاوة مكتملة.'**
  String get repeatHint;

  /// No description provided for @reciteHint.
  ///
  /// In ar, this message translates to:
  /// **'النص مخفي: اضغط على الميكروفون وسمّع الآيات من حفظك.'**
  String get reciteHint;

  /// No description provided for @listenShort.
  ///
  /// In ar, this message translates to:
  /// **'استمع إلى تلاوة القارئ'**
  String get listenShort;

  /// No description provided for @repeatShort.
  ///
  /// In ar, this message translates to:
  /// **'ردّد الآيات والنص أمامك'**
  String get repeatShort;

  /// No description provided for @testShort.
  ///
  /// In ar, this message translates to:
  /// **'سمّع المقطع من حفظك'**
  String get testShort;

  /// No description provided for @reciteShort.
  ///
  /// In ar, this message translates to:
  /// **'سمّع الآيات من حفظك'**
  String get reciteShort;

  /// No description provided for @micListen.
  ///
  /// In ar, this message translates to:
  /// **'اضغط للاستماع'**
  String get micListen;

  /// No description provided for @micRepeat.
  ///
  /// In ar, this message translates to:
  /// **'اضغط للتكرار'**
  String get micRepeat;

  /// No description provided for @micRecite.
  ///
  /// In ar, this message translates to:
  /// **'اضغط للتسميع'**
  String get micRecite;

  /// No description provided for @micRead.
  ///
  /// In ar, this message translates to:
  /// **'اضغط للقراءة'**
  String get micRead;

  /// No description provided for @stepHow.
  ///
  /// In ar, this message translates to:
  /// **'كيف؟'**
  String get stepHow;

  /// No description provided for @whatIsThis.
  ///
  /// In ar, this message translates to:
  /// **'ما هذا؟'**
  String get whatIsThis;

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
  /// **'لا يمكنك إظهار أكثر من {count} كلمات. أعد حفظ هذه الآيات ثم سمّعها من جديد.'**
  String peekLimit(int count);

  /// No description provided for @peekWord.
  ///
  /// In ar, this message translates to:
  /// **'أظهر الكلمة'**
  String get peekWord;

  /// No description provided for @peekAyah.
  ///
  /// In ar, this message translates to:
  /// **'أظهر الآية'**
  String get peekAyah;

  /// No description provided for @reviewPeekCost.
  ///
  /// In ar, this message translates to:
  /// **'اضغط مطوّلًا على كلمة لتُظهرها أو تُظهر آيتها، وتنقص نجومك.'**
  String get reviewPeekCost;

  /// No description provided for @partsEdit.
  ///
  /// In ar, this message translates to:
  /// **'عدّل المقاطع'**
  String get partsEdit;

  /// No description provided for @partsTitle.
  ///
  /// In ar, this message translates to:
  /// **'مقاطع الدرس'**
  String get partsTitle;

  /// No description provided for @partsHelp.
  ///
  /// In ar, this message translates to:
  /// **'اضغط على نقطة لتقسم عندها أو لتلغي التقسيم.'**
  String get partsHelp;

  /// No description provided for @partsCut.
  ///
  /// In ar, this message translates to:
  /// **'اقسم هنا'**
  String get partsCut;

  /// No description provided for @partsJoin.
  ///
  /// In ar, this message translates to:
  /// **'ألغِ التقسيم هنا'**
  String get partsJoin;

  /// No description provided for @partsLess.
  ///
  /// In ar, this message translates to:
  /// **'مقاطع أقل'**
  String get partsLess;

  /// No description provided for @partsMore.
  ///
  /// In ar, this message translates to:
  /// **'مقاطع أكثر'**
  String get partsMore;

  /// No description provided for @partsRestart.
  ///
  /// In ar, this message translates to:
  /// **'إن غيّرت المقاطع، يبدأ الدرس من خطوته الأولى.'**
  String get partsRestart;

  /// No description provided for @partsAsWay.
  ///
  /// In ar, this message translates to:
  /// **'كما في طريقتك'**
  String get partsAsWay;

  /// No description provided for @partsSave.
  ///
  /// In ar, this message translates to:
  /// **'حفظ'**
  String get partsSave;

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

  /// No description provided for @badgeEarned.
  ///
  /// In ar, this message translates to:
  /// **'تحصّلت عليه يوم {date}'**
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
  /// **'أكمل الدرس'**
  String get planContinue;

  /// No description provided for @planBegin.
  ///
  /// In ar, this message translates to:
  /// **'ابدأ الدرس'**
  String get planBegin;

  /// No description provided for @lessonNotStarted.
  ///
  /// In ar, this message translates to:
  /// **'لم تبدأه بعد'**
  String get lessonNotStarted;

  /// No description provided for @lessonStarted.
  ///
  /// In ar, this message translates to:
  /// **'بدأته'**
  String get lessonStarted;

  /// No description provided for @todayLesson.
  ///
  /// In ar, this message translates to:
  /// **'درس اليوم'**
  String get todayLesson;

  /// No description provided for @todayLessonDone.
  ///
  /// In ar, this message translates to:
  /// **'أحسنت، أتممت درس اليوم!'**
  String get todayLessonDone;

  /// No description provided for @todayNextLesson.
  ///
  /// In ar, this message translates to:
  /// **'الدرس القادم: {day}'**
  String todayNextLesson(String day);

  /// No description provided for @todayOpenReview.
  ///
  /// In ar, this message translates to:
  /// **'ابدأ المراجعة'**
  String get todayOpenReview;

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
  /// **'تُشارك التسجيلات دون اسمك أو أي معلومات عن حسابك، لدعم الأبحاث وتطوير المشاريع القرآنية.'**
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

  /// No description provided for @updateBody.
  ///
  /// In ar, this message translates to:
  /// **'حدّث التطبيق لتصلك أحدث الميزات والإصلاحات.'**
  String get updateBody;

  /// No description provided for @updateLater.
  ///
  /// In ar, this message translates to:
  /// **'لاحقًا'**
  String get updateLater;

  /// No description provided for @updateRequired.
  ///
  /// In ar, this message translates to:
  /// **'هذا التحديث ضروري لمواصلة استعمال التطبيق'**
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
  /// **'استرجاع'**
  String get undo;

  /// No description provided for @more.
  ///
  /// In ar, this message translates to:
  /// **'المزيد'**
  String get more;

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
  /// **'عدد الآيات أو الصفحات التي تريد حفظها يوميًا، أو المدة التي تخطّط لإتمام الحفظ خلالها.'**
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
  /// **'من سورة الناس إلى سورة النبأ، بدءًا من الآخر.'**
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
  /// **'سورة البقرة كاملة، صفحة كل يوم.'**
  String get presetBaqaraAbout;

  /// No description provided for @scrollDownHint.
  ///
  /// In ar, this message translates to:
  /// **'مرّر للأسفل لتنتقل بين الصفحات'**
  String get scrollDownHint;

  /// No description provided for @scrollDownRest.
  ///
  /// In ar, this message translates to:
  /// **'مرّر للأسفل لترى بقية الصفحة'**
  String get scrollDownRest;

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

  /// No description provided for @contactGithubHelp.
  ///
  /// In ar, this message translates to:
  /// **'إذا تعذّر إرسال رسالتك من هنا، يمكنك مراسلتنا عبر GitHub Issues. تذكّر أن ما تنشره هناك يكون متاحًا للجميع، وأنك تحتاج إلى حساب على GitHub. تجنّب مشاركة أي معلومات شخصية.'**
  String get contactGithubHelp;

  /// No description provided for @contactOnGithub.
  ///
  /// In ar, this message translates to:
  /// **'التواصل عبر GitHub'**
  String get contactOnGithub;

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

  /// No description provided for @offLimit.
  ///
  /// In ar, this message translates to:
  /// **'انتهى وقت استخدام ميزة كشف الأخطاء المتاح لك اليوم ({time}). يمكنك استخدامها مجددًا {when}، أو مواصلة التلاوة دون كشف الأخطاء.'**
  String offLimit(String time, String when);

  /// No description provided for @limitTitle.
  ///
  /// In ar, this message translates to:
  /// **'بلغت الحدّ اليومي لاستخدام ميزة كشف الأخطاء.'**
  String get limitTitle;

  /// No description provided for @atMidnight.
  ///
  /// In ar, this message translates to:
  /// **'عند منتصف الليل'**
  String get atMidnight;

  /// No description provided for @atHour.
  ///
  /// In ar, this message translates to:
  /// **'الساعة {time}'**
  String atHour(String time);

  /// No description provided for @leftMinutesShort.
  ///
  /// In ar, this message translates to:
  /// **'بقي {count} د'**
  String leftMinutesShort(int count);

  /// No description provided for @timeLow.
  ///
  /// In ar, this message translates to:
  /// **'كشف الأخطاء: بقي {time} اليوم'**
  String timeLow(String time);

  /// No description provided for @checkingToday.
  ///
  /// In ar, this message translates to:
  /// **'كشف الأخطاء اليوم'**
  String get checkingToday;

  /// No description provided for @checkingLeft.
  ///
  /// In ar, this message translates to:
  /// **'بقي {left} من {total}، ويتجدد {when}'**
  String checkingLeft(String left, String total, String when);

  /// No description provided for @offSignIn.
  ///
  /// In ar, this message translates to:
  /// **'سجّل الدخول لاستخدام ميزة كشف الأخطاء، أو تابع التلاوة دونها.'**
  String get offSignIn;

  /// No description provided for @needSignIn.
  ///
  /// In ar, this message translates to:
  /// **'سجّل الدخول لاستخدام ميزة كشف الأخطاء.'**
  String get needSignIn;

  /// No description provided for @needSignInFree.
  ///
  /// In ar, this message translates to:
  /// **'كشف الأخطاء مجاني، {time} كل يوم، ويحتاج إلى حساب.'**
  String needSignInFree(String time);

  /// No description provided for @mistakesTitle.
  ///
  /// In ar, this message translates to:
  /// **'أخطائي'**
  String get mistakesTitle;

  /// No description provided for @mistakesEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد أخطاء حتى الآن. ستظهر هنا آخر {count} خطأ في تلاوتك، ويمكنك حذفها متى شئت.'**
  String mistakesEmpty(int count);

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
  /// **'حذف جميع أخطائي المحفوظة'**
  String get mistakesDelete;

  /// No description provided for @mistakesDeleteSure.
  ///
  /// In ar, this message translates to:
  /// **'ستُحذف جميع الأخطاء المحفوظة نهائيًا.'**
  String get mistakesDeleteSure;

  /// No description provided for @mistakesMore.
  ///
  /// In ar, this message translates to:
  /// **'المزيد'**
  String get mistakesMore;

  /// No description provided for @mistakesNeedInternet.
  ///
  /// In ar, this message translates to:
  /// **'كشف الأخطاء يتطلب اتصالًا بالإنترنت.'**
  String get mistakesNeedInternet;

  /// No description provided for @newTitle.
  ///
  /// In ar, this message translates to:
  /// **'تلاوة جديدة؟'**
  String get newTitle;

  /// No description provided for @newBody.
  ///
  /// In ar, this message translates to:
  /// **'ستختفي نتيجة التلاوة السابقة. هل اطّلعت عليها؟'**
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
  /// **'أخطاؤك السابقة وإحصائياتها'**
  String get mistakesCardHelp;

  /// No description provided for @mistakesSignIn.
  ///
  /// In ar, this message translates to:
  /// **'سجّل الدخول لحفظ أخطائك، ومراجعتها ومتابعة تقدّمك.'**
  String get mistakesSignIn;

  /// No description provided for @lessonCheckSoon.
  ///
  /// In ar, this message translates to:
  /// **'كشف الأخطاء قريبًا إن شاء الله: نعمل على تحسين نماذجنا.'**
  String get lessonCheckSoon;

  /// No description provided for @lessonNotChecked.
  ///
  /// In ar, this message translates to:
  /// **'لم تكن ميزة كشف الأخطاء مفعّلة أثناء هذه التلاوة. فعّلها أثناء التسميع إذا أردت.'**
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
  /// **'قرأتها خطأ لكنه إعتبرها صحيحة'**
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
  /// **'شكرًا لك، تم إرسال بلاغك بنجاح.'**
  String get reportThanks;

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
  /// **'أخطاء التجويد غير مدعومة حاليًا، ونعمل على إضافتها.'**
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

  /// No description provided for @signUpWithoutHelp.
  ///
  /// In ar, this message translates to:
  /// **'كل الميزات متاحة دون حساب، ويُحفظ تقدّمك على هذا الجهاز. يتيح لك الحساب مزامنة تقدّمك بين أجهزتك، كما أنه مطلوب لاستخدام ميزة كشف الأخطاء. ويمكنك إنشاء حساب في أي وقت.'**
  String get signUpWithoutHelp;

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
  /// **'اختر المصحف الذي تقرأ منه. يمكنك تغييره لاحقًا من الإعدادات.'**
  String get mushafBody;

  /// No description provided for @mushafStart.
  ///
  /// In ar, this message translates to:
  /// **'ابدأ الآن'**
  String get mushafStart;

  /// No description provided for @mushafMaghribi.
  ///
  /// In ar, this message translates to:
  /// **'نص ورش لمجمع الملك فهد'**
  String get mushafMaghribi;

  /// No description provided for @mushafMaghribiHelp.
  ///
  /// In ar, this message translates to:
  /// **'نص المجمع بالضبط المغربي، قابل لتغيير الحجم.'**
  String get mushafMaghribiHelp;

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

  /// No description provided for @sectionDownloads.
  ///
  /// In ar, this message translates to:
  /// **'التنزيلات'**
  String get sectionDownloads;

  /// No description provided for @settingAudio.
  ///
  /// In ar, this message translates to:
  /// **'تلاوات القرّاء على جهازك'**
  String get settingAudio;

  /// No description provided for @settingAudioSize.
  ///
  /// In ar, this message translates to:
  /// **'{size} ميغابايت'**
  String settingAudioSize(String size);

  /// No description provided for @settingAudioHelp.
  ///
  /// In ar, this message translates to:
  /// **'تُنزَّل الآيات التي تستمع إليها لتتمكّن من تشغيلها دون إنترنت.'**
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
  /// **'تُحذف الآيات المخزّنة على جهازك، وتُنزّل مجددًا عند الاستماع إليها.'**
  String get settingAudioClearBody;

  /// No description provided for @sectionPrivacy.
  ///
  /// In ar, this message translates to:
  /// **'الخصوصية'**
  String get sectionPrivacy;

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
  /// **'تلقين مجاني بالكامل، وبدون إعلانات.'**
  String get aboutSupport1;

  /// No description provided for @aboutSupport2.
  ///
  /// In ar, this message translates to:
  /// **'ويمكنك المساهمة في تطويره بمشاركة تلاواتك، والإبلاغ عن الأخطاء التي تلاحظها، ومشاركته مع الآخرين ليستفيدوا منه.'**
  String get aboutSupport2;

  /// No description provided for @aboutSupportAction.
  ///
  /// In ar, this message translates to:
  /// **'ساهم معنا'**
  String get aboutSupportAction;

  /// No description provided for @supportIntro.
  ///
  /// In ar, this message translates to:
  /// **'تلقين مجاني بالكامل، ونريد أن يبقى كذلك. إليك بعض الطرق التي يمكنك المساهمة بها.'**
  String get supportIntro;

  /// No description provided for @supportGiveTitle.
  ///
  /// In ar, this message translates to:
  /// **'التبرعات'**
  String get supportGiveTitle;

  /// No description provided for @supportGiveBody.
  ///
  /// In ar, this message translates to:
  /// **'لم نفتح باب التبرعات بعد. ستجد التفاصيل على موقعنا:'**
  String get supportGiveBody;

  /// No description provided for @supportVoiceTitle.
  ///
  /// In ar, this message translates to:
  /// **'شارك تلاواتك'**
  String get supportVoiceTitle;

  /// No description provided for @supportVoiceBody.
  ///
  /// In ar, this message translates to:
  /// **'تساعد تلاواتك في تدريب الذكاء الاصطناعي وتحسين دقته في التعرّف على التلاوة وكشف الأخطاء.'**
  String get supportVoiceBody;

  /// No description provided for @supportVoiceOn.
  ///
  /// In ar, this message translates to:
  /// **'أنت تساهم في تطوير تلقين بمشاركة تلاواتك، جزاك الله خيرًا.'**
  String get supportVoiceOn;

  /// No description provided for @supportReportTitle.
  ///
  /// In ar, this message translates to:
  /// **'أخبرنا بما أخطأ فيه'**
  String get supportReportTitle;

  /// No description provided for @supportReportBody.
  ///
  /// In ar, this message translates to:
  /// **'كلمة لم يتعرّف عليها بشكل صحيح، أو خطأ في صفحة، أو ميزة لا تعمل كما ينبغي. بلاغك يساعدنا على إصلاحه ليستفيد الجميع.'**
  String get supportReportBody;

  /// No description provided for @supportCodeTitle.
  ///
  /// In ar, this message translates to:
  /// **'طوّر معنا'**
  String get supportCodeTitle;

  /// No description provided for @supportCodeBody.
  ///
  /// In ar, this message translates to:
  /// **'مبرمج، أو مصمّم، أو معلّم قرآن، أو مترجم؟ أخبرنا كيف تحب أن تساهم.'**
  String get supportCodeBody;

  /// No description provided for @supportTellTitle.
  ///
  /// In ar, this message translates to:
  /// **'شاركه مع الآخرين'**
  String get supportTellTitle;

  /// No description provided for @supportTellBody.
  ///
  /// In ar, this message translates to:
  /// **'شارك تلقين مع أصدقائك وساعدنا في نشره.'**
  String get supportTellBody;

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
  /// **'يتعلّم تلقين متابعة التلاوة وكشف الأخطاء من تلاوات حقيقية بأصوات مختلفة. بموافقتك، تُرسَل تسجيلات تلاوتك داخل التطبيق، مع الكلمات التي تابعها، إلى خوادم تلقين، ويستعملها فريقنا لتدريب نماذج الذكاء الاصطناعي وتحسينها، فتعمّ الفائدة مع كل من يتلو القرآن بإذن الله.'**
  String get shareAskBody;

  /// No description provided for @shareAskWhat.
  ///
  /// In ar, this message translates to:
  /// **'يُرسَل صوت تلاوتك فقط، دون أي بيانات أخرى من جهازك. نحتفظ بالتسجيلات داخل خوادمنا، وبنسخة مجهولة الهوية في مساحة خاصة بنا على Hugging Face، لا يمكن الوصول إليها إلا من قِبل فريقنا.'**
  String get shareAskWhat;

  /// No description provided for @shareAskNot.
  ///
  /// In ar, this message translates to:
  /// **'لا نبيع تسجيلاتك، ولا ننشرها إلا إذا سمحت بذلك بنفسك من الإعدادات.'**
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
  /// **'إن شئت، أخبرنا قليلًا عنك لتساعدنا على تدريب النموذج (اختياري):'**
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

  /// No description provided for @mushafWarsh6236.
  ///
  /// In ar, this message translates to:
  /// **'مصحف ورش مصوّر'**
  String get mushafWarsh6236;

  /// No description provided for @mushafWarsh6236Help.
  ///
  /// In ar, this message translates to:
  /// **'أرقام آياته على العدّ الكوفي.'**
  String get mushafWarsh6236Help;

  /// No description provided for @mushafKfqc.
  ///
  /// In ar, this message translates to:
  /// **'مصحف ورش لمجمع الملك فهد'**
  String get mushafKfqc;

  /// No description provided for @mushafKfqcShort.
  ///
  /// In ar, this message translates to:
  /// **'مصحف المجمع'**
  String get mushafKfqcShort;

  /// No description provided for @mushafKfqcHelp.
  ///
  /// In ar, this message translates to:
  /// **'مصحف مجمع الملك فهد لطباعة المصحف الشريف.'**
  String get mushafKfqcHelp;

  /// No description provided for @mushafShathili.
  ///
  /// In ar, this message translates to:
  /// **'مصحف الشاذلي'**
  String get mushafShathili;

  /// No description provided for @mushafShathiliHelp.
  ///
  /// In ar, this message translates to:
  /// **'مصحف ورش الجزائري (طبعة مجمع الملك فهد) مصوّر، وأرقام آياته على العدّ الكوفي. صفحاته في التطبيق، تعمل بلا إنترنت.'**
  String get mushafShathiliHelp;

  /// No description provided for @mushafPagesSource.
  ///
  /// In ar, this message translates to:
  /// **'مصدر الصفحات المصوّرة'**
  String get mushafPagesSource;

  /// No description provided for @mushafPagesShort.
  ///
  /// In ar, this message translates to:
  /// **'صفحات مصوّرة'**
  String get mushafPagesShort;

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
  /// **'المصحف على جهازك'**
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
  /// **'نزّل صفحاته كلها (نحو 60 ميغابايت) لتقرأه بلا إنترنت.'**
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
  /// **'عند تدوير الجهاز'**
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

  /// No description provided for @readingWide.
  ///
  /// In ar, this message translates to:
  /// **'في النافذة العريضة'**
  String get readingWide;

  /// No description provided for @wideOne.
  ///
  /// In ar, this message translates to:
  /// **'صفحة واحدة'**
  String get wideOne;

  /// No description provided for @wideOneHelp.
  ///
  /// In ar, this message translates to:
  /// **'في وسط النافذة'**
  String get wideOneHelp;

  /// No description provided for @leaveFullScreen.
  ///
  /// In ar, this message translates to:
  /// **'الخروج من ملء الشاشة'**
  String get leaveFullScreen;

  /// No description provided for @keyTurn.
  ///
  /// In ar, this message translates to:
  /// **'قلب الصفحات'**
  String get keyTurn;

  /// No description provided for @keyRecite.
  ///
  /// In ar, this message translates to:
  /// **'بدء التلاوة وإيقافها، أو إيقاف القارئ مؤقتًا ومتابعته'**
  String get keyRecite;

  /// No description provided for @keyHide.
  ///
  /// In ar, this message translates to:
  /// **'إخفاء النص وإظهاره'**
  String get keyHide;

  /// No description provided for @keyWord.
  ///
  /// In ar, this message translates to:
  /// **'خيارات الآية'**
  String get keyWord;

  /// No description provided for @keyBack.
  ///
  /// In ar, this message translates to:
  /// **'رجوع'**
  String get keyBack;

  /// No description provided for @pageBefore.
  ///
  /// In ar, this message translates to:
  /// **'الصفحة السابقة'**
  String get pageBefore;

  /// No description provided for @pageAfter.
  ///
  /// In ar, this message translates to:
  /// **'الصفحة التالية'**
  String get pageAfter;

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

  /// No description provided for @readingMaghribi.
  ///
  /// In ar, this message translates to:
  /// **'نص المجمع'**
  String get readingMaghribi;

  /// No description provided for @readingOriginal.
  ///
  /// In ar, this message translates to:
  /// **'نص ورش لمجمع الملك فهد قابل لتغيير الحجم'**
  String get readingOriginal;

  /// No description provided for @dabtMaghribi.
  ///
  /// In ar, this message translates to:
  /// **'بالضبط المغربي'**
  String get dabtMaghribi;

  /// No description provided for @optionAyahBox.
  ///
  /// In ar, this message translates to:
  /// **'إطار الآية'**
  String get optionAyahBox;

  /// No description provided for @ayahBoxTip.
  ///
  /// In ar, this message translates to:
  /// **'إطار يبيّن الآية التي تتلوها'**
  String get ayahBoxTip;

  /// No description provided for @pageLoading.
  ///
  /// In ar, this message translates to:
  /// **'جارٍ تحميل الصفحة…'**
  String get pageLoading;

  /// No description provided for @stripScroll.
  ///
  /// In ar, this message translates to:
  /// **'مرِّر لترى البقية'**
  String get stripScroll;

  /// No description provided for @pageOffline.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر تحميل الصفحة. تحقّق من اتصالك بالإنترنت.'**
  String get pageOffline;

  /// No description provided for @pageOfflineHelp.
  ///
  /// In ar, this message translates to:
  /// **'نزّل صفحات المصحف كلها لتقرأ دون إنترنت.'**
  String get pageOfflineHelp;

  /// No description provided for @pageDownloadAll.
  ///
  /// In ar, this message translates to:
  /// **'تنزيل كل الصفحات'**
  String get pageDownloadAll;

  /// No description provided for @mushafDownloadAskTitle.
  ///
  /// In ar, this message translates to:
  /// **'تنزيل المصحف كاملًا'**
  String get mushafDownloadAskTitle;

  /// No description provided for @mushafDownloadAskBody.
  ///
  /// In ar, this message translates to:
  /// **'حجم التنزيل نحو 60 ميغابايت. أبقِ التطبيق مفتوحًا حتى يكتمل التنزيل، وستبقى الشاشة مضاءة تلقائيًا. إن خرجت من التطبيق، سيُستأنف التنزيل عند عودتك.'**
  String get mushafDownloadAskBody;

  /// No description provided for @mushafDownloadAskGo.
  ///
  /// In ar, this message translates to:
  /// **'نزّل الآن'**
  String get mushafDownloadAskGo;

  /// No description provided for @pageOrTextA.
  ///
  /// In ar, this message translates to:
  /// **'أو اضغط على'**
  String get pageOrTextA;

  /// No description provided for @pageOrTextB.
  ///
  /// In ar, this message translates to:
  /// **'في الأعلى لقراءة نص مجمع الملك فهد دون إنترنت.'**
  String get pageOrTextB;

  /// No description provided for @browserSignInTitle.
  ///
  /// In ar, this message translates to:
  /// **'أكمل في المتصفح'**
  String get browserSignInTitle;

  /// No description provided for @browserSignInBody.
  ///
  /// In ar, this message translates to:
  /// **'فتحنا صفحة Google في متصفحك. اختر حسابك، ثم عُد إلى تلقين.'**
  String get browserSignInBody;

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
  /// **'استمع إلى تلاوة آيات الدرس بالعدد الذي تختاره.'**
  String get howListen;

  /// No description provided for @howRepeat.
  ///
  /// In ar, this message translates to:
  /// **'ردّد الآيات والنص أمامك، وتلقين يتابعك كلمة بكلمة ويعدّ تكراراتك.'**
  String get howRepeat;

  /// No description provided for @howRecite.
  ///
  /// In ar, this message translates to:
  /// **'سمّع من حفظك والنص مخفي. تظهر كل كلمة حين تتلوها، ولك ثلاث نظرات إن نسيت.'**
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
  /// **'اكسب النقاط'**
  String get howPointsTitle;

  /// No description provided for @howPoints.
  ///
  /// In ar, this message translates to:
  /// **'تكسب نقاطًا وأوسمة مع كل درس ومراجعة، ويمكن لتلقين تذكيرك بدروسك إن شئت.'**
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
  /// **'في وقت محدّد'**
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
  /// **'نذكّرك بوردك {when}: {prayers}'**
  String wirdRemindSalah(String when, String prayers);

  /// No description provided for @lessonRemindSalah.
  ///
  /// In ar, this message translates to:
  /// **'نذكّرك بدروسك {when}: {prayers}'**
  String lessonRemindSalah(String when, String prayers);

  /// No description provided for @salahWhich.
  ///
  /// In ar, this message translates to:
  /// **'أيّ الصلوات؟'**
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
  /// **'اختر مدينتك لحساب مواقيت الصلاة فيها.'**
  String get salahPlaceNone;

  /// No description provided for @salahPlaceChange.
  ///
  /// In ar, this message translates to:
  /// **'تغيير'**
  String get salahPlaceChange;

  /// No description provided for @salahPlaceChoose.
  ///
  /// In ar, this message translates to:
  /// **'اختر'**
  String get salahPlaceChoose;

  /// No description provided for @salahUseGps.
  ///
  /// In ar, this message translates to:
  /// **'استخدم موقعي الحالي'**
  String get salahUseGps;

  /// No description provided for @salahGpsHelp.
  ///
  /// In ar, this message translates to:
  /// **'نستخدم موقعك لحساب المواقيت فقط. يبقى على جهازك ويتحدّث تلقائيًا عند السفر.'**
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
  /// **'لم نجد مدينة بهذا الاسم. جرّب اسمًا آخر أو استخدم موقعك.'**
  String get salahNoCity;

  /// No description provided for @salahLocating.
  ///
  /// In ar, this message translates to:
  /// **'جارٍ تحديد موقعك…'**
  String get salahLocating;

  /// No description provided for @salahGpsOff.
  ///
  /// In ar, this message translates to:
  /// **'خدمة الموقع متوقفة على جهازك. فعّلها ثم أعد المحاولة.'**
  String get salahGpsOff;

  /// No description provided for @salahGpsDenied.
  ///
  /// In ar, this message translates to:
  /// **'لم تسمح بالوصول إلى موقعك. اختر مدينتك من القائمة.'**
  String get salahGpsDenied;

  /// No description provided for @salahGpsDeniedForever.
  ///
  /// In ar, this message translates to:
  /// **'الوصول إلى موقعك محظور. اسمح به من إعدادات التطبيق، أو اختر مدينتك من القائمة.'**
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
  /// **'المعتمدة في بلدك: {name}'**
  String salahMethodAuto(String name);

  /// No description provided for @methodName.
  ///
  /// In ar, this message translates to:
  /// **'{m, select, algerian{وزارة الشؤون الدينية والأوقاف الجزائرية} morocco{وزارة الأوقاف المغربية} tunisia{وزارة الشؤون الدينية التونسية} egyptian{الهيئة المصرية العامة للمساحة} ummAlQura{تقويم أم القرى (مكة المكرمة)} gulfRegion{منطقة الخليج} kuwait{الكويت} qatar{قطر} dubai{دبي} jordan{الأردن} turkiye{رئاسة الشؤون الدينية التركية} karachi{جامعة العلوم الإسلامية بكراتشي} singapore{سنغافورة وماليزيا} indonesian{وزارة الشؤون الدينية الإندونيسية} tehran{معهد الجيوفيزياء بطهران} russia{الإدارة الدينية لمسلمي روسيا} france{اتحاد المنظمات الإسلامية في فرنسا} portugal{الجالية الإسلامية في لشبونة} northAmerica{الجمعية الإسلامية لأمريكا الشمالية} other{رابطة العالم الإسلامي}}'**
  String methodName(String m);

  /// No description provided for @salahHanafi.
  ///
  /// In ar, this message translates to:
  /// **'العصر بالمذهب الحنفي'**
  String get salahHanafi;

  /// No description provided for @salahHanafiHelp.
  ///
  /// In ar, this message translates to:
  /// **'يكون وقت العصر حين يبلغ ظلّ الشيء ضعف طوله.'**
  String get salahHanafiHelp;

  /// No description provided for @salahTimesNote.
  ///
  /// In ar, this message translates to:
  /// **'تُحسب مواقيت الصلاة يوميًا على جهازك دون إنترنت. وقد تختلف بضع دقائق عن مواقيت مسجدك.'**
  String get salahTimesNote;

  /// No description provided for @lessonReminderTitle.
  ///
  /// In ar, this message translates to:
  /// **'دروس الحفظ'**
  String get lessonReminderTitle;

  /// No description provided for @lessonReminderBody.
  ///
  /// In ar, this message translates to:
  /// **'حان وقت درس اليوم ومراجعاته.'**
  String get lessonReminderBody;

  /// No description provided for @lessonChannel.
  ///
  /// In ar, this message translates to:
  /// **'تذكير الدروس'**
  String get lessonChannel;

  /// No description provided for @openNotificationSettings.
  ///
  /// In ar, this message translates to:
  /// **'إعدادات الإشعارات'**
  String get openNotificationSettings;

  /// No description provided for @lockScreenTitle.
  ///
  /// In ar, this message translates to:
  /// **'على شاشة القفل'**
  String get lockScreenTitle;

  /// No description provided for @lockScreenHelp.
  ///
  /// In ar, this message translates to:
  /// **'لإظهار التذكيرات على شاشة القفل، اسمح بذلك من إعدادات جهازك.'**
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

  /// No description provided for @streakShort.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =0{إحصائياتك} =1{يوم واحد} =2{يومان} few{{count} أيام} many{{count} يومًا} other{{count} يوم}}'**
  String streakShort(int count);

  /// No description provided for @wirdShort.
  ///
  /// In ar, this message translates to:
  /// **'وردك اليومي'**
  String get wirdShort;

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

  /// No description provided for @dayAyahTitle.
  ///
  /// In ar, this message translates to:
  /// **'آية اليوم'**
  String get dayAyahTitle;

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

  /// No description provided for @tafsirHafs.
  ///
  /// In ar, this message translates to:
  /// **'هذا التفسير مكتوب برواية حفص، وقد تختلف بعض الكلمات في رواية ورش.'**
  String get tafsirHafs;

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
  /// **'عنوان البريد الإلكتروني غير صحيح.'**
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
  /// **'استخدم حروفًا وأرقامًا معًا.'**
  String get passwordSimple;

  /// No description provided for @passwordWeak.
  ///
  /// In ar, this message translates to:
  /// **'كلمة المرور سهلة التخمين. اختر كلمة أقوى.'**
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
  /// **'لديك حساب بهذا البريد من قبل. سجّل الدخول، أو اختر كلمة مرور جديدة من «نسيت كلمة المرور؟».'**
  String get emailInUse;

  /// No description provided for @emailWrongPassword.
  ///
  /// In ar, this message translates to:
  /// **'البريد الإلكتروني أو كلمة المرور غير صحيحة. إن سجّلت حسابك عبر Google، فادخل بزرّ Google.'**
  String get emailWrongPassword;

  /// No description provided for @emailDisabled.
  ///
  /// In ar, this message translates to:
  /// **'حسابك موقوف. تواصل معنا.'**
  String get emailDisabled;

  /// No description provided for @emailTooMany.
  ///
  /// In ar, this message translates to:
  /// **'محاولات كثيرة. انتظر بضع دقائق ثم حاول مجددًا.'**
  String get emailTooMany;

  /// No description provided for @emailOffline.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد اتصال بالإنترنت. تحقّق من اتصالك ثم حاول مجددًا.'**
  String get emailOffline;

  /// No description provided for @emailNotOpen.
  ///
  /// In ar, this message translates to:
  /// **'التسجيل بالبريد الإلكتروني غير متاح بعد. استخدم Google حاليًا.'**
  String get emailNotOpen;

  /// No description provided for @emailSignInAgain.
  ///
  /// In ar, this message translates to:
  /// **'لحماية حسابك، سجّل الخروج ثم سجّل الدخول مجددًا وأعد المحاولة.'**
  String get emailSignInAgain;

  /// No description provided for @emailResetSend.
  ///
  /// In ar, this message translates to:
  /// **'أرسل لي الرابط'**
  String get emailResetSend;

  /// No description provided for @emailResetSent.
  ///
  /// In ar, this message translates to:
  /// **'إن كان {email} مرتبطًا بحساب في تلقين، فستصلك رسالة فيها رابط لاختيار كلمة مرور جديدة. تحقّق من البريد غير المرغوب فيه أيضًا.'**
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
  /// **'لم يتأكّد بريدك بعد. افتح الرابط في الرسالة ثم حاول مجددًا.'**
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
  /// **'أرسلنا الرسالة. تحقّق من بريدك الوارد.'**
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
  /// **'تم تغيير كلمة المرور.'**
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
  /// **'أدخل كلمة المرور لتأكيد حذف حسابك.'**
  String get deletePasswordBody;

  /// No description provided for @emailTaken.
  ///
  /// In ar, this message translates to:
  /// **'هذا البريد مرتبط بحساب آخر في تلقين، ربما عبر Google. سجّل الدخول بالطريقة التي أنشأت بها الحساب.'**
  String get emailTaken;

  /// No description provided for @reciterSurahsOnPhone.
  ///
  /// In ar, this message translates to:
  /// **'{count} من 114 سورة'**
  String reciterSurahsOnPhone(int count);

  /// No description provided for @reciterNotDownloaded.
  ///
  /// In ar, this message translates to:
  /// **'لم تُنزّل بعد'**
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
  /// **'اختر السور التي تريد سماعها دون إنترنت. تبقى على جهازك حتى تحذفها.'**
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
  /// **'تنزيل السور المحدّدة؟'**
  String get reciterDownloadAskTitle;

  /// No description provided for @reciterDownloadAskBody.
  ///
  /// In ar, this message translates to:
  /// **'الحجم نحو {size}. أبقِ التطبيق مفتوحًا حتى يكتمل التنزيل، وستبقى الشاشة مضاءة تلقائيًا. إذا خرجت من التطبيق، يستأنف التنزيل عند عودتك. يمكنك إيقافه متى شئت، وسيبقى ما نُزّل.'**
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
  /// **'توقف التنزيل. تحقّق من اتصالك بالإنترنت وحاول مجددًا. ما نُزّل سيبقى على جهازك.'**
  String get reciterDownloadFailed;

  /// No description provided for @reciterDownloadBusy.
  ///
  /// In ar, this message translates to:
  /// **'تلاوات قارئ آخر قيد التنزيل. انتظر حتى يكتمل التنزيل.'**
  String get reciterDownloadBusy;

  /// No description provided for @reciterNotForDownload.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر جلب تلاوات هذا القارئ. تحقّق من اتصالك بالإنترنت.'**
  String get reciterNotForDownload;

  /// No description provided for @reciterDelete.
  ///
  /// In ar, this message translates to:
  /// **'حذف تلاوات هذا القارئ من جهازك'**
  String get reciterDelete;

  /// No description provided for @reciterDeleteBody.
  ///
  /// In ar, this message translates to:
  /// **'ستُحذف كل تلاوات هذا القارئ من جهازك، سواء نزّلتها أو استمعت إليها. وستُنزل من جديد عند الاستماع إليها.'**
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
  /// **'كل درس يقتصر على سورة واحدة. إذا انتهت السورة وسط الصفحة، تبدأ السورة التالية في درس جديد.'**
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
  /// **'راجع حفظك بتحدّيات تشبه اختبار المعلّم'**
  String get chCardHelp;

  /// No description provided for @howChTitle.
  ///
  /// In ar, this message translates to:
  /// **'كيف تعمل تحدّيات الحفظ؟'**
  String get howChTitle;

  /// No description provided for @howChRange.
  ///
  /// In ar, this message translates to:
  /// **'اختر السور أو الأجزاء أو الأحزاب التي تحفظها، أو اكتب أرقام الصفحات أو الآيات. تأتي الأسئلة منها، ويمكنك تغيير اختيارك متى شئت.'**
  String get howChRange;

  /// No description provided for @howChPick.
  ///
  /// In ar, this message translates to:
  /// **'اختر التحدّي وحدّد المقطع، ثم اختر المستوى أو عدد الأسئلة إن وُجد هذا الخيار، واضغط «ابدأ».'**
  String get howChPick;

  /// No description provided for @howChAnswerTitle.
  ///
  /// In ar, this message translates to:
  /// **'أجب'**
  String get howChAnswerTitle;

  /// No description provided for @howChAnswer.
  ///
  /// In ar, this message translates to:
  /// **'اتلُ الإجابة من حفظك وتلقين يستمع إليك. وفي «أكمل الآية» و«أين هذه الآية؟» اختر الإجابة باللمس، دون تلاوة.'**
  String get howChAnswer;

  /// No description provided for @howChHelpTitle.
  ///
  /// In ar, this message translates to:
  /// **'إن نسيت'**
  String get howChHelpTitle;

  /// No description provided for @howChHelp.
  ///
  /// In ar, this message translates to:
  /// **'اضغط مطوّلًا على الكلمة المخفية لتظهر، أو اضغط «تلميح» أو «أظهر الإجابة» في أسئلة التلاوة.'**
  String get howChHelp;

  /// No description provided for @howChWeak.
  ///
  /// In ar, this message translates to:
  /// **'ستجد في أعلى صفحة التحدّيات الآيات التي أخطأت فيها أو احتجت إلى مساعدة فيها. راجعها، وستختفي من القائمة حين تتلوها دون مساعدة.'**
  String get howChWeak;

  /// No description provided for @howChPoints.
  ///
  /// In ar, this message translates to:
  /// **'تكسب نقاطًا مع كل تحدٍّ تكمله، وتحصل على أوسمة كلما تقدّمت.'**
  String get howChPoints;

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
  /// **'تظهر الآيات لثوانٍ ثم تختفي، فَتْلُها من ذاكرتك'**
  String get chFlashHelp;

  /// No description provided for @chPageStarts.
  ///
  /// In ar, this message translates to:
  /// **'أوائل الصفحات'**
  String get chPageStarts;

  /// No description provided for @chPageStartsHelp.
  ///
  /// In ar, this message translates to:
  /// **'نذكر رقم الصفحة، واتلُ أولها'**
  String get chPageStartsHelp;

  /// No description provided for @chNextAyah.
  ///
  /// In ar, this message translates to:
  /// **'اقرأ الآية التالية'**
  String get chNextAyah;

  /// No description provided for @chNextAyahHelp.
  ///
  /// In ar, this message translates to:
  /// **'نعرض آية، واتلُ التي بعدها'**
  String get chNextAyahHelp;

  /// No description provided for @chFinishAyah.
  ///
  /// In ar, this message translates to:
  /// **'أكمل الآية'**
  String get chFinishAyah;

  /// No description provided for @chFinishAyahHelp.
  ///
  /// In ar, this message translates to:
  /// **'نعرض آية ناقصة، فاختر كيف تنتهي'**
  String get chFinishAyahHelp;

  /// No description provided for @chSimilar.
  ///
  /// In ar, this message translates to:
  /// **'المتشابهات'**
  String get chSimilar;

  /// No description provided for @chSimilarHelp.
  ///
  /// In ar, this message translates to:
  /// **'اتلُ الآية دون أن تخلط بينها وبين الآيات المشابهة لها'**
  String get chSimilarHelp;

  /// No description provided for @chWhereIs.
  ///
  /// In ar, this message translates to:
  /// **'أين هذه الآية؟'**
  String get chWhereIs;

  /// No description provided for @chWhereIsHelp.
  ///
  /// In ar, this message translates to:
  /// **'اختر السورة أو الجزء أو الحزب أو الصفحة، دون تلاوة'**
  String get chWhereIsHelp;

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
  /// **'اختر ما تحفظه من السور أو الأجزاء أو الأحزاب، ويمكنك اختيار أكثر من واحد. أو اكتب أرقام الصفحات أو الآيات، ثم احفظ اختيارك.'**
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
  /// **'العناصر الباهتة مشمولة في اختيارك'**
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
  /// **'لا توجد سورة بهذا الاسم'**
  String get chNoSurahFound;

  /// No description provided for @chClearAll.
  ///
  /// In ar, this message translates to:
  /// **'مسح الكل'**
  String get chClearAll;

  /// No description provided for @chNotHere.
  ///
  /// In ar, this message translates to:
  /// **'هذا المقطع غير موجود في المصحف. تحقّق من الأرقام.'**
  String get chNotHere;

  /// No description provided for @chWillAdd.
  ///
  /// In ar, this message translates to:
  /// **'سيُضاف عند الحفظ: {what}'**
  String chWillAdd(String what);

  /// No description provided for @chRangeFirst.
  ///
  /// In ar, this message translates to:
  /// **'حدّد ما تحفظه أولًا لتأتي الأسئلة منه.'**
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
  /// **'أي مقطع تريد أن تختبر حفظك فيه؟'**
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
  /// **'مقطع أختاره'**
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
  /// **'تظهر أول وآخر كلمة من كل آية'**
  String get chEasyHelp;

  /// No description provided for @chMediumHelp.
  ///
  /// In ar, this message translates to:
  /// **'تظهر أول كلمة من كل آية فقط'**
  String get chMediumHelp;

  /// No description provided for @chHardHelp.
  ///
  /// In ar, this message translates to:
  /// **'جميع الكلمات مخفية'**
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

  /// No description provided for @chChooseOne.
  ///
  /// In ar, this message translates to:
  /// **'اختر واحدًا'**
  String get chChooseOne;

  /// No description provided for @chPickHelp.
  ///
  /// In ar, this message translates to:
  /// **'اختر ما تريد أن تختبر حفظك فيه. يمكنك اختيار أكثر من واحد.'**
  String get chPickHelp;

  /// No description provided for @chLevelOneAnswer.
  ///
  /// In ar, this message translates to:
  /// **'بعض المستويات معطّلة لأن أسئلتها كلها لها الجواب نفسه.'**
  String get chLevelOneAnswer;

  /// No description provided for @chSuggested.
  ///
  /// In ar, this message translates to:
  /// **'تحدٍّ مقترح'**
  String get chSuggested;

  /// No description provided for @chSuggestWeak.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{موضع واحد تعثّرت فيه} =2{موضعان تعثّرت فيهما} few{{count} مواضع تعثّرت فيها} many{{count} موضعًا تعثّرت فيها} other{{count} موضع تعثّرت فيها}}'**
  String chSuggestWeak(int count);

  /// No description provided for @chWeakTitle.
  ///
  /// In ar, this message translates to:
  /// **'تحتاج إلى مراجعة'**
  String get chWeakTitle;

  /// No description provided for @chWeakHelp.
  ///
  /// In ar, this message translates to:
  /// **'آيات احتجت إلى مساعدة في تلاوتها. راجعها، وستختفي من القائمة حين تتلوها دون مساعدة.'**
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
  /// **'سمّع'**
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
  /// **'إحصائياتك'**
  String get chRecords;

  /// No description provided for @chRightAnswers.
  ///
  /// In ar, this message translates to:
  /// **'إجابات صحيحة'**
  String get chRightAnswers;

  /// No description provided for @chPlayed.
  ///
  /// In ar, this message translates to:
  /// **'تحدّيات مكتملة'**
  String get chPlayed;

  /// No description provided for @chBadgeFirst.
  ///
  /// In ar, this message translates to:
  /// **'البداية'**
  String get chBadgeFirst;

  /// No description provided for @chBadgeFirstHelp.
  ///
  /// In ar, this message translates to:
  /// **'أكملت أول تحدٍّ'**
  String get chBadgeFirstHelp;

  /// No description provided for @chBadgeAll.
  ///
  /// In ar, this message translates to:
  /// **'المستكشف'**
  String get chBadgeAll;

  /// No description provided for @chBadgeAllHelp.
  ///
  /// In ar, this message translates to:
  /// **'جرّبت جميع التحدّيات'**
  String get chBadgeAllHelp;

  /// No description provided for @chBadgeDaily7.
  ///
  /// In ar, this message translates to:
  /// **'أسبوع من الاستمرار'**
  String get chBadgeDaily7;

  /// No description provided for @chBadgeDaily7Help.
  ///
  /// In ar, this message translates to:
  /// **'أكملت تحدّي اليوم 7 أيام متتالية'**
  String get chBadgeDaily7Help;

  /// No description provided for @chBadgeDaily30.
  ///
  /// In ar, this message translates to:
  /// **'شهر من الاستمرار'**
  String get chBadgeDaily30;

  /// No description provided for @chBadgeDaily30Help.
  ///
  /// In ar, this message translates to:
  /// **'أكملت تحدّي اليوم 30 يومًا متتاليًا'**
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
  /// **'تمييز المتشابهات'**
  String get chBadgeSimilar;

  /// No description provided for @chBadgeSimilarHelp.
  ///
  /// In ar, this message translates to:
  /// **'تلوت 25 آية من المتشابهات بشكل صحيح'**
  String get chBadgeSimilarHelp;

  /// No description provided for @chBadgeHardPage.
  ///
  /// In ar, this message translates to:
  /// **'صفحة دون نظر'**
  String get chBadgeHardPage;

  /// No description provided for @chBadgeHardPageHelp.
  ///
  /// In ar, this message translates to:
  /// **'تلوت صفحة كاملة على «صعب» دون أي مساعدة'**
  String get chBadgeHardPageHelp;

  /// No description provided for @chBadgeHardHizb.
  ///
  /// In ar, this message translates to:
  /// **'حافظ الحزب'**
  String get chBadgeHardHizb;

  /// No description provided for @chBadgeHardHizbHelp.
  ///
  /// In ar, this message translates to:
  /// **'تلوت حزبًا كاملًا على «صعب» بنتيجة 90 أو أكثر'**
  String get chBadgeHardHizbHelp;

  /// No description provided for @chBadgeHardJuz.
  ///
  /// In ar, this message translates to:
  /// **'حافظ الجزء'**
  String get chBadgeHardJuz;

  /// No description provided for @chBadgeHardJuzHelp.
  ///
  /// In ar, this message translates to:
  /// **'جزء كامل على مستوى «صعب» بنتيجة ٩٠ أو أكثر'**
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
  /// **'جيد، واصل المراجعة!'**
  String get chResult1;

  /// No description provided for @chResult0.
  ///
  /// In ar, this message translates to:
  /// **'تحتاج إلى مزيد من المراجعة'**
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
  /// **'أصبت {right} من {total}'**
  String chRoundDetails(int right, int total);

  /// No description provided for @chResultWeak.
  ///
  /// In ar, this message translates to:
  /// **'آيات تحتاج إلى مراجعة'**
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
  /// **'تعذّر عرض المقطع. اختر مقطعًا آخر.'**
  String get chNoPassage;

  /// No description provided for @chNoQuestions.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد أسئلة كافية فيما تحفظه. أضف المزيد إلى «ما أحفظه».'**
  String get chNoQuestions;

  /// No description provided for @chNoSimilar.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد آيات متشابهة فيما تحفظه. أضف سورًا أخرى إلى «ما أحفظه».'**
  String get chNoSimilar;

  /// No description provided for @chMemorizeNow.
  ///
  /// In ar, this message translates to:
  /// **'احفظها جيدًا، ستختفي بعد {seconds} ث'**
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
  /// **'توقّف الاستماع لطول الصمت، ولم يضع شيء. اضغط على الميكروفون لتكمل من حيث توقفت.'**
  String get chQuietPaused;

  /// No description provided for @chQuietPausedRound.
  ///
  /// In ar, this message translates to:
  /// **'توقّف الاستماع لطول الصمت. اضغط على الميكروفون لتجيب، أو استخدم التلميح.'**
  String get chQuietPausedRound;

  /// No description provided for @chSkippedHint.
  ///
  /// In ar, this message translates to:
  /// **'تجاوزت بعض الكلمات (بالأحمر). اتلُها لتكمل.'**
  String get chSkippedHint;

  /// No description provided for @chGapHint.
  ///
  /// In ar, this message translates to:
  /// **'تجاوزت آية أو أكثر. اتلُها لتكمل.'**
  String get chGapHint;

  /// No description provided for @chReciteHint.
  ///
  /// In ar, this message translates to:
  /// **'اتلُ من حفظك، وستظهر الكلمات مع تلاوتك. اضغط مطوّلًا على أي كلمة لتراها.'**
  String get chReciteHint;

  /// No description provided for @chPausedHint.
  ///
  /// In ar, this message translates to:
  /// **'توقّف مؤقتًا. اضغط على الميكروفون لتكمل.'**
  String get chPausedHint;

  /// No description provided for @chStartHint.
  ///
  /// In ar, this message translates to:
  /// **'اضغط على الميكروفون وابدأ التلاوة من حفظك'**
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
  /// **'اتلُ بداية الصفحة {page}'**
  String chAskPage(int page);

  /// No description provided for @chAskNext.
  ///
  /// In ar, this message translates to:
  /// **'اتلُ الآية التي تلي هذه'**
  String get chAskNext;

  /// No description provided for @chAskSimilar.
  ///
  /// In ar, this message translates to:
  /// **'اتلُ الآية التي تلي هذه، وانتبه لمتشابهاتها'**
  String get chAskSimilar;

  /// No description provided for @chRight.
  ///
  /// In ar, this message translates to:
  /// **'أحسنت!'**
  String get chRight;

  /// No description provided for @chWrong.
  ///
  /// In ar, this message translates to:
  /// **'ليست هذه الآية المطلوبة'**
  String get chWrong;

  /// No description provided for @chWrongAt.
  ///
  /// In ar, this message translates to:
  /// **'تلوت من موضع آخر: {where}'**
  String chWrongAt(String where);

  /// No description provided for @chWrongAlike.
  ///
  /// In ar, this message translates to:
  /// **'خلطت بينها وبين آية مشابهة: {where}'**
  String chWrongAlike(String where);

  /// No description provided for @chWentPast.
  ///
  /// In ar, this message translates to:
  /// **'تجاوزتَ الآية المطلوبة دون أن نسمعها بوضوح. وصلنا في تلاوتك إلى {where}. اضغط على الميكروفون واتلُ الآية المطلوبة.'**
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
  /// **'اضغط على الميكروفون وأجب بالتلاوة'**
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
  /// **'الكلمة الأخيرة مخفية، والخيارات مختلفة عنها'**
  String get chFinishEasyHelp;

  /// No description provided for @chFinishMediumHelp.
  ///
  /// In ar, this message translates to:
  /// **'الكلمة الأخيرة مخفية، والخيارات تشبهها في القافية'**
  String get chFinishMediumHelp;

  /// No description provided for @chFinishHardHelp.
  ///
  /// In ar, this message translates to:
  /// **'الكلمتان الأخيرتان مخفيتان، والخيارات شديدة الشبه بهما'**
  String get chFinishHardHelp;

  /// No description provided for @badgesLessons.
  ///
  /// In ar, this message translates to:
  /// **'الدروس والتلاوة'**
  String get badgesLessons;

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
  /// **'هنا تظهر أوسمتك الجديدة، والمستويات التي تصل إليها، وكل جديد في تلقين.'**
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
  /// **'حدّث التطبيق لتجربة ما هو جديد.'**
  String get noticeUpdateHelp;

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
  /// **'استمع إلى المقطع {n}'**
  String stepListenPart(int n);

  /// No description provided for @stepRepeatWhole.
  ///
  /// In ar, this message translates to:
  /// **'ردّد المقطع كاملًا'**
  String get stepRepeatWhole;

  /// No description provided for @stepRepeatPart.
  ///
  /// In ar, this message translates to:
  /// **'ردّد المقطع {n}'**
  String stepRepeatPart(int n);

  /// No description provided for @stepRepeatParts.
  ///
  /// In ar, this message translates to:
  /// **'ردّد المقاطع {a}–{b} معًا'**
  String stepRepeatParts(int a, int b);

  /// No description provided for @stepTestPart.
  ///
  /// In ar, this message translates to:
  /// **'سمّع المقطع {n} من حفظك'**
  String stepTestPart(int n);

  /// No description provided for @stepTestWhole.
  ///
  /// In ar, this message translates to:
  /// **'تدرّب على تسميع المقطع من حفظك'**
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
  /// **'جزء من الآية {a}'**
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
  /// **'اضغط على أي خطوة للانتقال إليها.'**
  String get stepsAllHelp;

  /// No description provided for @stepsPart.
  ///
  /// In ar, this message translates to:
  /// **'المقطع {n} من {total}'**
  String stepsPart(int n, int total);

  /// No description provided for @stepsBefore.
  ///
  /// In ar, this message translates to:
  /// **'قبل أن تبدأ'**
  String get stepsBefore;

  /// No description provided for @stepsEnd.
  ///
  /// In ar, this message translates to:
  /// **'في النهاية'**
  String get stepsEnd;

  /// No description provided for @stepsHere.
  ///
  /// In ar, this message translates to:
  /// **'أنت هنا'**
  String get stepsHere;

  /// No description provided for @introWhat.
  ///
  /// In ar, this message translates to:
  /// **'ما ستفعله'**
  String get introWhat;

  /// No description provided for @introTimes.
  ///
  /// In ar, this message translates to:
  /// **'{n, plural, =1{مرة واحدة} =2{مرتين} few{{n} مرات} many{{n} مرة} other{{n} مرة}}'**
  String introTimes(int n);

  /// No description provided for @introListen.
  ///
  /// In ar, this message translates to:
  /// **'استمع إلى القارئ {times}'**
  String introListen(String times);

  /// No description provided for @introRepeat.
  ///
  /// In ar, this message translates to:
  /// **'ردّدها والنص أمامك {times}'**
  String introRepeat(String times);

  /// No description provided for @introRepeatFade.
  ///
  /// In ar, this message translates to:
  /// **'ردّدها {times} مع إخفاء النص تدريجيًا'**
  String introRepeatFade(String times);

  /// No description provided for @introTest.
  ///
  /// In ar, this message translates to:
  /// **'سمّعها من حفظك {times}'**
  String introTest(String times);

  /// No description provided for @introTestHints.
  ///
  /// In ar, this message translates to:
  /// **'سمّعها من حفظك {times} مع تقليل التلميحات كل مرة'**
  String introTestHints(String times);

  /// No description provided for @introRecite.
  ///
  /// In ar, this message translates to:
  /// **'سمّع الآيات كلها من حفظك لتحصل على النجوم'**
  String get introRecite;

  /// No description provided for @introGoListen.
  ///
  /// In ar, this message translates to:
  /// **'ابدأ الاستماع'**
  String get introGoListen;

  /// No description provided for @introGoRepeat.
  ///
  /// In ar, this message translates to:
  /// **'ابدأ الترديد'**
  String get introGoRepeat;

  /// No description provided for @introGoRecite.
  ///
  /// In ar, this message translates to:
  /// **'ابدأ التسميع'**
  String get introGoRecite;

  /// No description provided for @introText.
  ///
  /// In ar, this message translates to:
  /// **'اعرض النص أولًا'**
  String get introText;

  /// No description provided for @introHide.
  ///
  /// In ar, this message translates to:
  /// **'لا تعرض هذه البطاقة في الخطوات التالية'**
  String get introHide;

  /// No description provided for @testHint.
  ///
  /// In ar, this message translates to:
  /// **'النص مخفي. سمّع المقطع من حفظك، وستظهر الكلمات مع تلاوتك. اضغط مطوّلًا على كلمة لتراها.'**
  String get testHint;

  /// No description provided for @holdAyahTip.
  ///
  /// In ar, this message translates to:
  /// **'اضغط مطوّلًا على آية لتستمع إليها وحدها أو تقرأ تفسيرها.'**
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
  /// **'مقاطع ثم الكل'**
  String get wayParts;

  /// No description provided for @wayLinked.
  ///
  /// In ar, this message translates to:
  /// **'مقاطع مع الربط'**
  String get wayLinked;

  /// No description provided for @wayAyahs.
  ///
  /// In ar, this message translates to:
  /// **'آية آية مع الربط'**
  String get wayAyahs;

  /// No description provided for @wayWholeHelp.
  ///
  /// In ar, this message translates to:
  /// **'تستمع إلى المقطع كاملًا وتردّده، ثم تسمّعه من حفظك.'**
  String get wayWholeHelp;

  /// No description provided for @wayPartsHelp.
  ///
  /// In ar, this message translates to:
  /// **'ثلاثة مقاطع: تستمع إلى كل واحد وتردّده، ثم تردّدها كلها معًا.'**
  String get wayPartsHelp;

  /// No description provided for @wayLinkedHelp.
  ///
  /// In ar, this message translates to:
  /// **'ثلاثة مقاطع: تستمع إلى كل واحد وتردّده وتربطه بما قبله، ثم تردّدها كلها معًا.'**
  String get wayLinkedHelp;

  /// No description provided for @wayAyahsHelp.
  ///
  /// In ar, this message translates to:
  /// **'تستمع إلى كل آية وتردّدها، ثم تربطها بما قبلها.'**
  String get wayAyahsHelp;

  /// No description provided for @wayFade.
  ///
  /// In ar, this message translates to:
  /// **'يختفي النص تدريجيًا'**
  String get wayFade;

  /// No description provided for @wayFadeParts.
  ///
  /// In ar, this message translates to:
  /// **'مقاطع مع إخفاء النص'**
  String get wayFadeParts;

  /// No description provided for @wayFadeHelp.
  ///
  /// In ar, this message translates to:
  /// **'ردّد الدرس مع إخفاء النص تدريجيًا، ثم سمّعه بتلميحات أقل كل مرة.'**
  String get wayFadeHelp;

  /// No description provided for @wayFadePartsHelp.
  ///
  /// In ar, this message translates to:
  /// **'ثلاثة مقاطع: ردّد كل مقطع مع إخفاء النص تدريجيًا، ثم سمّعه بالتلميحات واربطه بما قبله.'**
  String get wayFadePartsHelp;

  /// No description provided for @wayForWhole.
  ///
  /// In ar, this message translates to:
  /// **'للدروس القصيرة'**
  String get wayForWhole;

  /// No description provided for @wayForParts.
  ///
  /// In ar, this message translates to:
  /// **'للدروس الطويلة'**
  String get wayForParts;

  /// No description provided for @wayForLinked.
  ///
  /// In ar, this message translates to:
  /// **'إذا كنت تنسى بداية الدرس عند الوصول إلى نهايته'**
  String get wayForLinked;

  /// No description provided for @wayForAyahs.
  ///
  /// In ar, this message translates to:
  /// **'إذا كنت تفضّل الحفظ على مهل'**
  String get wayForAyahs;

  /// No description provided for @wayForFade.
  ///
  /// In ar, this message translates to:
  /// **'إذا كنت تحفظ بالنظر إلى النص'**
  String get wayForFade;

  /// No description provided for @wayForFadeParts.
  ///
  /// In ar, this message translates to:
  /// **'إذا كنت تحفظ بالنظر إلى النص، في الدروس الطويلة'**
  String get wayForFadeParts;

  /// No description provided for @wayTagLink.
  ///
  /// In ar, this message translates to:
  /// **'مع الربط'**
  String get wayTagLink;

  /// No description provided for @wayTagFade.
  ///
  /// In ar, this message translates to:
  /// **'إخفاء النص'**
  String get wayTagFade;

  /// No description provided for @wayTagHints.
  ///
  /// In ar, this message translates to:
  /// **'تلميحات أقل'**
  String get wayTagHints;

  /// No description provided for @wayFadeOption.
  ///
  /// In ar, this message translates to:
  /// **'أخفِ النص تدريجيًا'**
  String get wayFadeOption;

  /// No description provided for @wayHintsOption.
  ///
  /// In ar, this message translates to:
  /// **'تلميحات أقل في كل مرة'**
  String get wayHintsOption;

  /// No description provided for @planSumLessons.
  ///
  /// In ar, this message translates to:
  /// **'{n, plural, =1{درس واحد} =2{درسين} few{{n} دروس} many{{n} درسًا} other{{n} درس}}'**
  String planSumLessons(int n);

  /// No description provided for @planSumDays.
  ///
  /// In ar, this message translates to:
  /// **'{n, plural, =1{يوم واحد} =2{يومين} few{{n} أيام} many{{n} يومًا} other{{n} يوم}}'**
  String planSumDays(int n);

  /// No description provided for @planSummary.
  ///
  /// In ar, this message translates to:
  /// **'ستحفظ {what} خلال {lessons}، وتُتمّ الخطة في نحو {days}.'**
  String planSummary(String what, String lessons, String days);

  /// No description provided for @mapTitle.
  ///
  /// In ar, this message translates to:
  /// **'خريطة حفظك'**
  String get mapTitle;

  /// No description provided for @mapHelp.
  ///
  /// In ar, this message translates to:
  /// **'كل مربع يمثّل جزءًا، ويمتلئ بحسب ما حفظت منه. اضغط على جزء لترى سوره.'**
  String get mapHelp;

  /// No description provided for @mapFirm.
  ///
  /// In ar, this message translates to:
  /// **'ثابت'**
  String get mapFirm;

  /// No description provided for @mapFresh.
  ///
  /// In ar, this message translates to:
  /// **'حفظته حديثًا'**
  String get mapFresh;

  /// No description provided for @mapWeak.
  ///
  /// In ar, this message translates to:
  /// **'يحتاج إلى مراجعة'**
  String get mapWeak;

  /// No description provided for @mapReviewNow.
  ///
  /// In ar, this message translates to:
  /// **'راجعه الآن'**
  String get mapReviewNow;

  /// No description provided for @mapNone.
  ///
  /// In ar, this message translates to:
  /// **'لم تحفظ منه شيئًا بعد'**
  String get mapNone;

  /// No description provided for @wayMine.
  ///
  /// In ar, this message translates to:
  /// **'طرقي'**
  String get wayMine;

  /// No description provided for @wayNew.
  ///
  /// In ar, this message translates to:
  /// **'أنشئ طريقتك'**
  String get wayNew;

  /// No description provided for @wayEditOwn.
  ///
  /// In ar, this message translates to:
  /// **'تعديل'**
  String get wayEditOwn;

  /// No description provided for @wayDeleteAsk.
  ///
  /// In ar, this message translates to:
  /// **'هل تريد حذف «{name}»؟ ستبقى الخطط التي أنشأتها بهذه الطريقة كما هي.'**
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
  /// **'تقسيم المقطع'**
  String get wayCut;

  /// No description provided for @wayCutWhole.
  ///
  /// In ar, this message translates to:
  /// **'كاملًا'**
  String get wayCutWhole;

  /// No description provided for @wayCutParts.
  ///
  /// In ar, this message translates to:
  /// **'مقاطع'**
  String get wayCutParts;

  /// No description provided for @wayCutAyahs.
  ///
  /// In ar, this message translates to:
  /// **'آيات'**
  String get wayCutAyahs;

  /// No description provided for @wayPartsCount.
  ///
  /// In ar, this message translates to:
  /// **'عدد المقاطع'**
  String get wayPartsCount;

  /// No description provided for @wayAyahsAPart.
  ///
  /// In ar, this message translates to:
  /// **'آيات في كل مقطع'**
  String get wayAyahsAPart;

  /// No description provided for @wayCutHelpWhole.
  ///
  /// In ar, this message translates to:
  /// **'تأخذ المقطع كاملًا دفعة واحدة، كما في الطريقة المعتادة.'**
  String get wayCutHelpWhole;

  /// No description provided for @wayCutHelpParts.
  ///
  /// In ar, this message translates to:
  /// **'مقاطع متقاربة في الطول، تنتهي عند نهاية الآية أو عند موضع وقف في الآية الطويلة.'**
  String get wayCutHelpParts;

  /// No description provided for @wayCutHelpAyahs.
  ///
  /// In ar, this message translates to:
  /// **'كل مقطع آية أو بضع آيات. وإذا كان الأخير قصيرًا جدًا، يُضمّ إلى ما قبله.'**
  String get wayCutHelpAyahs;

  /// No description provided for @wayFirst.
  ///
  /// In ar, this message translates to:
  /// **'قبل البدء: استمع إلى المقطع كاملًا'**
  String get wayFirst;

  /// No description provided for @wayEachPart.
  ///
  /// In ar, this message translates to:
  /// **'لكل مقطع'**
  String get wayEachPart;

  /// No description provided for @wayTheLesson.
  ///
  /// In ar, this message translates to:
  /// **'للمقطع كاملًا'**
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
  /// **'تدرّب على التسميع'**
  String get wayTest;

  /// No description provided for @wayLink.
  ///
  /// In ar, this message translates to:
  /// **'اربط كل مقطع جديد'**
  String get wayLink;

  /// No description provided for @wayLinkNone.
  ///
  /// In ar, this message translates to:
  /// **'دون ربط'**
  String get wayLinkNone;

  /// No description provided for @wayLinkAll.
  ///
  /// In ar, this message translates to:
  /// **'بكل ما قبله'**
  String get wayLinkAll;

  /// No description provided for @wayLinkPrevious.
  ///
  /// In ar, this message translates to:
  /// **'بالمقطع السابق'**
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
  /// **'تسمّع المقطع كاملًا من حفظك في آخر خطوة دائمًا، وتحصل على النجوم منها.'**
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

  /// No description provided for @wayExamplePage.
  ///
  /// In ar, this message translates to:
  /// **'مثال: صفحة كاملة، {lesson}'**
  String wayExamplePage(String lesson);

  /// No description provided for @wayFirstLesson.
  ///
  /// In ar, this message translates to:
  /// **'كيف يسير الدرس الأول؟'**
  String get wayFirstLesson;

  /// No description provided for @wayShowSteps.
  ///
  /// In ar, this message translates to:
  /// **'شاهد مثالًا على الخطوات'**
  String get wayShowSteps;

  /// No description provided for @wayShort.
  ///
  /// In ar, this message translates to:
  /// **'{n, plural, =1{الدرس قصير، ستحفظه كاملًا دون تقسيم.} =2{الدرس قصير، سيُقسّم إلى مقطعين فقط.} few{الدرس قصير، سيُقسّم إلى {n} مقاطع فقط.} other{الدرس قصير، سيُقسّم إلى {n} مقطعًا فقط.}}'**
  String wayShort(int n);

  /// No description provided for @wayStepsCount.
  ///
  /// In ar, this message translates to:
  /// **'الخطوات: {n}'**
  String wayStepsCount(int n);

  /// No description provided for @wayMore.
  ///
  /// In ar, this message translates to:
  /// **'و{n} خطوات أخرى'**
  String wayMore(int n);

  /// No description provided for @wayShowRest.
  ///
  /// In ar, this message translates to:
  /// **'اعرض باقي الخطوات ({n})'**
  String wayShowRest(int n);

  /// No description provided for @wayPartIs.
  ///
  /// In ar, this message translates to:
  /// **'المقطع {n}: {ayahs}'**
  String wayPartIs(int n, String ayahs);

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
  /// **'اختر كيف تحفظ المقطع: كاملًا، أو في مقاطع متقاربة الطول، أو آية آية. ثم حدّد لكل مقطع كم مرة تستمع إلى القارئ، وكم مرة تردّد والنص أمامك، وإن شئت، كم مرة تسمّع من حفظك. اربط كل مقطع جديد بما قبله حتى يتماسك حفظك، ثم ردّد المقطع كاملًا في النهاية.\n\nمثال: صفحة كل يوم في ثلاثة مقاطع. تستمع إلى كل مقطع 3 مرات وتردّده 10 مرات. وبعد كل مقطع جديد، تردّده مع ما قبله 5 مرات. وفي النهاية، تردّد الصفحة كلها 10 مرات، ثم تسمّعها من حفظك.\n\nتظهر خطوات المقطع مرقّمة كما ستظهر في دروسك، وتُحفظ طريقتك لتستخدمها في خططك القادمة.'**
  String get wayGuide;

  /// No description provided for @waySumParts.
  ///
  /// In ar, this message translates to:
  /// **'{n} مقاطع'**
  String waySumParts(int n);

  /// No description provided for @waySumAyahs.
  ///
  /// In ar, this message translates to:
  /// **'{n} آيات لكل مقطع'**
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
  /// **'احفظ المقطع كاملًا، أو قسّمه إلى مقاطع تحفظها واحدًا واحدًا ثم تربطها. اختر طريقة جاهزة أو أنشئ طريقتك في «طريقة الحفظ».'**
  String get howWay;

  /// No description provided for @wayRestore.
  ///
  /// In ar, this message translates to:
  /// **'استعادة الأصل'**
  String get wayRestore;

  /// No description provided for @wayEditReady.
  ///
  /// In ar, this message translates to:
  /// **'عدّل «{name}»'**
  String wayEditReady(String name);

  /// No description provided for @planOrReady.
  ///
  /// In ar, this message translates to:
  /// **'أو اختر خطة جاهزة'**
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
  /// **'في هذه الأيام تراجع دون حفظ جديد. تراجع ما حفظته بالتناوب، يومًا بعد يوم، بقدر ما تحدّده لليوم.'**
  String get planReviewDaysHelp;

  /// No description provided for @planReviewNone.
  ///
  /// In ar, this message translates to:
  /// **'بلا أيام للمراجعة فقط'**
  String get planReviewNone;

  /// No description provided for @planReviewMost.
  ///
  /// In ar, this message translates to:
  /// **'الحد الأقصى للمراجعة يوميًا'**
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
  /// **'اليوم للمراجعة فقط، دون حفظ جديد. راجع كل ما حفظته ({what}).'**
  String reviewDayAll(String what);

  /// No description provided for @reviewDayShare.
  ///
  /// In ar, this message translates to:
  /// **'اليوم للمراجعة فقط، دون حفظ جديد. راجع {what} مما حفظته، واترك الباقي لأيام المراجعة القادمة.'**
  String reviewDayShare(String what);

  /// No description provided for @reviewDayDone.
  ///
  /// In ar, this message translates to:
  /// **'أكملت مراجعة اليوم.'**
  String get reviewDayDone;

  /// No description provided for @reviewedToday.
  ///
  /// In ar, this message translates to:
  /// **'راجعتَه اليوم'**
  String get reviewedToday;

  /// No description provided for @adhkarCount.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{ذكر واحد} =2{ذكران} few{{count} أذكار} many{{count} ذكرًا} other{{count} ذكر}}'**
  String adhkarCount(int count);

  /// No description provided for @adhkarSaid.
  ///
  /// In ar, this message translates to:
  /// **'قلت {done} من {all}'**
  String adhkarSaid(int done, int all);

  /// No description provided for @adhkarAllSaid.
  ///
  /// In ar, this message translates to:
  /// **'أتممت الأذكار، تقبّل الله منك.'**
  String get adhkarAllSaid;

  /// No description provided for @adhkarAgain.
  ///
  /// In ar, this message translates to:
  /// **'ابدأ من جديد'**
  String get adhkarAgain;

  /// No description provided for @adhkarTap.
  ///
  /// In ar, this message translates to:
  /// **'المس الذكر كلما قلته ليُحتسب.'**
  String get adhkarTap;

  /// No description provided for @adhkarTimes.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{مرة واحدة} =2{مرتان} few{{count} مرات} many{{count} مرة} other{{count} مرة}}'**
  String adhkarTimes(int count);

  /// No description provided for @adhkarCredit.
  ///
  /// In ar, this message translates to:
  /// **'نصوص الأذكار من كتب الحديث المذكورة معها، والآيات برواية ورش. وما لم يرد في الصحيحين، فقد صحّحه الألباني أو حسّنه، أو ذُكر حكمه في موسوعة الأحاديث النبوية.'**
  String get adhkarCredit;

  /// No description provided for @adhkarHadith.
  ///
  /// In ar, this message translates to:
  /// **'نصّ الحديث'**
  String get adhkarHadith;

  /// No description provided for @pageAbout.
  ///
  /// In ar, this message translates to:
  /// **'عن هذه الصفحة'**
  String get pageAbout;

  /// No description provided for @learnArabic.
  ///
  /// In ar, this message translates to:
  /// **'النصوص في هذا القسم بالعربية.'**
  String get learnArabic;

  /// No description provided for @learnAyah.
  ///
  /// In ar, this message translates to:
  /// **'من الآية'**
  String get learnAyah;

  /// No description provided for @learnOpenAyah.
  ///
  /// In ar, this message translates to:
  /// **'افتحها في المصحف'**
  String get learnOpenAyah;

  /// No description provided for @learnMore.
  ///
  /// In ar, this message translates to:
  /// **'اقرأ المزيد'**
  String get learnMore;

  /// No description provided for @learnLess.
  ///
  /// In ar, this message translates to:
  /// **'عرض أقل'**
  String get learnLess;

  /// No description provided for @wordsNote.
  ///
  /// In ar, this message translates to:
  /// **'نصّ الآيات وعددها ومعاني الكلمات هنا بحسب رواية حفص عن عاصم. وقد تختلف بعض الكلمات ومعانيها في رواية ورش.'**
  String get wordsNote;

  /// No description provided for @wordsCredit.
  ///
  /// In ar, this message translates to:
  /// **'معاني الكلمات: مركز تفسير للدراسات القرآنية (tafsir.net). نصّ الآيات: tanzil.net.'**
  String get wordsCredit;

  /// No description provided for @wordsAyah.
  ///
  /// In ar, this message translates to:
  /// **'الآية {n} (بحسب عدّ حفص)'**
  String wordsAyah(int n);

  /// No description provided for @wordsAll.
  ///
  /// In ar, this message translates to:
  /// **'كل كلمات الآية'**
  String get wordsAll;

  /// No description provided for @wordsFewer.
  ///
  /// In ar, this message translates to:
  /// **'إخفاء الكلمات المعروفة'**
  String get wordsFewer;

  /// No description provided for @asbabNote.
  ///
  /// In ar, this message translates to:
  /// **'ما رُوي في أسباب نزول الآيات، مع تخريجه. المصدر: مركز تفسير للدراسات القرآنية. والآيات بين القوسين كما وردت في الكتاب برواية حفص.'**
  String get asbabNote;

  /// No description provided for @asbabCount.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{موضع واحد} =2{موضعان} few{{count} مواضع} many{{count} موضعًا} other{{count} موضع}}'**
  String asbabCount(int count);

  /// No description provided for @tajweedNote.
  ///
  /// In ar, this message translates to:
  /// **'كتب منشورة في أحكام رواية ورش، لكنها لا تغني عن معلّم متقن.'**
  String get tajweedNote;

  /// No description provided for @bookDownload.
  ///
  /// In ar, this message translates to:
  /// **'تنزيل الكتاب ({mb} م.ب)'**
  String bookDownload(String mb);

  /// No description provided for @bookOnce.
  ///
  /// In ar, this message translates to:
  /// **'نزّله مرة واحدة، واقرأه بعدها دون إنترنت.'**
  String get bookOnce;

  /// No description provided for @bookFailed.
  ///
  /// In ar, this message translates to:
  /// **'لم نتمكن من تنزيل الكتاب. تحقّق من اتصالك بالإنترنت وحاول مجددًا.'**
  String get bookFailed;

  /// No description provided for @bookPages.
  ///
  /// In ar, this message translates to:
  /// **'عدد الصفحات: {n}'**
  String bookPages(int n);

  /// No description provided for @bookGoTo.
  ///
  /// In ar, this message translates to:
  /// **'انتقل إلى صفحة'**
  String get bookGoTo;

  /// No description provided for @bookPageNumber.
  ///
  /// In ar, this message translates to:
  /// **'أدخل رقم الصفحة'**
  String get bookPageNumber;

  /// No description provided for @bookPage.
  ///
  /// In ar, this message translates to:
  /// **'صفحة {n} من {all}'**
  String bookPage(int n, int all);

  /// No description provided for @bookNext.
  ///
  /// In ar, this message translates to:
  /// **'الصفحة التالية'**
  String get bookNext;

  /// No description provided for @bookBefore.
  ///
  /// In ar, this message translates to:
  /// **'الصفحة السابقة'**
  String get bookBefore;

  /// No description provided for @bookUnreadable.
  ///
  /// In ar, this message translates to:
  /// **'لم نتمكن من فتح الكتاب.'**
  String get bookUnreadable;

  /// No description provided for @learnAzraq.
  ///
  /// In ar, this message translates to:
  /// **'من طريق الأزرق'**
  String get learnAzraq;

  /// No description provided for @mutunAll.
  ///
  /// In ar, this message translates to:
  /// **'متون عامة في التجويد، لا تختصّ برواية ورش'**
  String get mutunAll;

  /// No description provided for @mutunVerses.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{بيت واحد} =2{بيتان} few{{count} أبيات} many{{count} بيتًا} other{{count} بيت}}'**
  String mutunVerses(int count);

  /// No description provided for @mutunChapter.
  ///
  /// In ar, this message translates to:
  /// **'الباب'**
  String get mutunChapter;

  /// No description provided for @mutunHide.
  ///
  /// In ar, this message translates to:
  /// **'إخفاء الشطر الثاني'**
  String get mutunHide;

  /// No description provided for @mutunHideHelp.
  ///
  /// In ar, this message translates to:
  /// **'للمساعدة على الحفظ، المس البيت لإظهاره.'**
  String get mutunHideHelp;

  /// No description provided for @mutunNext.
  ///
  /// In ar, this message translates to:
  /// **'الباب التالي: {title}'**
  String mutunNext(String title);

  /// No description provided for @mutunCredit.
  ///
  /// In ar, this message translates to:
  /// **'نصّا الجزرية والتحفة منقولان كما هما من نسختين مضبوطتين على ketabonline.com. إن وجدت خطأ، فأخبرنا.'**
  String get mutunCredit;

  /// No description provided for @hadithExplain.
  ///
  /// In ar, this message translates to:
  /// **'شرح الحديث'**
  String get hadithExplain;

  /// No description provided for @hadithLessons.
  ///
  /// In ar, this message translates to:
  /// **'فوائد الحديث'**
  String get hadithLessons;

  /// No description provided for @hadithNext.
  ///
  /// In ar, this message translates to:
  /// **'الحديث التالي'**
  String get hadithNext;

  /// No description provided for @hadithChoose.
  ///
  /// In ar, this message translates to:
  /// **'اختر بابًا'**
  String get hadithChoose;

  /// No description provided for @hadithCount.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{حديث واحد} =2{حديثان} few{{count} أحاديث} many{{count} حديثًا} other{{count} حديث}}'**
  String hadithCount(int count);

  /// No description provided for @hadithCredit.
  ///
  /// In ar, this message translates to:
  /// **'المصدر: موسوعة الأحاديث النبوية (HadeethEnc.com). النصوص منقولة كما هي.'**
  String get hadithCredit;

  /// No description provided for @homeMemorizeTile.
  ///
  /// In ar, this message translates to:
  /// **'الحفظ'**
  String get homeMemorizeTile;

  /// No description provided for @homeReviewTile.
  ///
  /// In ar, this message translates to:
  /// **'المراجعة'**
  String get homeReviewTile;

  /// No description provided for @revTitle.
  ///
  /// In ar, this message translates to:
  /// **'المراجعة'**
  String get revTitle;

  /// No description provided for @revLeft.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{مقطع واحد للمراجعة اليوم} =2{مقطعان للمراجعة اليوم} few{{count} مقاطع للمراجعة اليوم} many{{count} مقطعًا للمراجعة اليوم} other{{count} مقطع للمراجعة اليوم}}'**
  String revLeft(int count);

  /// No description provided for @revAllDone.
  ///
  /// In ar, this message translates to:
  /// **'أكملت مراجعة اليوم'**
  String get revAllDone;

  /// No description provided for @todayStartReview.
  ///
  /// In ar, this message translates to:
  /// **'ابدأ المراجعة'**
  String get todayStartReview;

  /// No description provided for @todayGoOnReview.
  ///
  /// In ar, this message translates to:
  /// **'تابع المراجعة'**
  String get todayGoOnReview;

  /// No description provided for @todayReviewDone.
  ///
  /// In ar, this message translates to:
  /// **'أحسنت، أكملت مراجعة اليوم'**
  String get todayReviewDone;

  /// No description provided for @todayNextThing.
  ///
  /// In ar, this message translates to:
  /// **'التالي: {what}'**
  String todayNextThing(String what);

  /// No description provided for @todayNextReview.
  ///
  /// In ar, this message translates to:
  /// **'المراجعة القادمة: {day}'**
  String todayNextReview(String day);

  /// No description provided for @todayTomorrow.
  ///
  /// In ar, this message translates to:
  /// **'غدًا'**
  String get todayTomorrow;

  /// No description provided for @revNotYet.
  ///
  /// In ar, this message translates to:
  /// **'لم تراجعه بعد'**
  String get revNotYet;

  /// No description provided for @revStartHelp.
  ///
  /// In ar, this message translates to:
  /// **'أضف ما تحفظه وراجعه.'**
  String get revStartHelp;

  /// No description provided for @revToday.
  ///
  /// In ar, this message translates to:
  /// **'مراجعة اليوم'**
  String get revToday;

  /// No description provided for @revNear.
  ///
  /// In ar, this message translates to:
  /// **'الماضي القريب'**
  String get revNear;

  /// No description provided for @revNearNone.
  ///
  /// In ar, this message translates to:
  /// **'لا مراجعة منه اليوم'**
  String get revNearNone;

  /// No description provided for @revFar.
  ///
  /// In ar, this message translates to:
  /// **'الماضي البعيد'**
  String get revFar;

  /// No description provided for @revFarHelp.
  ///
  /// In ar, this message translates to:
  /// **'{what} كل يوم · تتم مراجعة محفوظك كله في نحو {days, plural, =1{يوم} =2{يومين} few{{days} أيام} many{{days} يومًا} other{{days} يوم}}'**
  String revFarHelp(String what, int days);

  /// No description provided for @revFarDone.
  ///
  /// In ar, this message translates to:
  /// **'أكملت حصة اليوم من الماضي البعيد'**
  String get revFarDone;

  /// No description provided for @revFarMore.
  ///
  /// In ar, this message translates to:
  /// **'يمكنك مراجعة الحصة التالية أيضًا'**
  String get revFarMore;

  /// No description provided for @revFarNone.
  ///
  /// In ar, this message translates to:
  /// **'ينتقل ما حفظته إلى الماضي البعيد بعد 30 يومًا.'**
  String get revFarNone;

  /// No description provided for @revWeak.
  ///
  /// In ar, this message translates to:
  /// **'للتثبيت: تراجعه كل يوم حتى تسمّعه دون نظر'**
  String get revWeak;

  /// No description provided for @revRecite.
  ///
  /// In ar, this message translates to:
  /// **'سمّع'**
  String get revRecite;

  /// No description provided for @revSelf.
  ///
  /// In ar, this message translates to:
  /// **'راجعته بنفسي'**
  String get revSelf;

  /// No description provided for @revSelfDone.
  ///
  /// In ar, this message translates to:
  /// **'تمّ تسجيل المراجعة'**
  String get revSelfDone;

  /// No description provided for @revSelfAsk.
  ///
  /// In ar, this message translates to:
  /// **'هل راجعت {name} بنفسك؟'**
  String revSelfAsk(String name);

  /// No description provided for @revSelfYes.
  ///
  /// In ar, this message translates to:
  /// **'نعم، راجعته'**
  String get revSelfYes;

  /// No description provided for @revUndo.
  ///
  /// In ar, this message translates to:
  /// **'استرجاع'**
  String get revUndo;

  /// No description provided for @revMine.
  ///
  /// In ar, this message translates to:
  /// **'محفوظك'**
  String get revMine;

  /// No description provided for @revMineHelp.
  ///
  /// In ar, this message translates to:
  /// **'ما حفظته في خططك، وما تضيفه هنا من حفظك السابق'**
  String get revMineHelp;

  /// No description provided for @revMineAmount.
  ///
  /// In ar, this message translates to:
  /// **'نحو {juz} من 30 جزءًا'**
  String revMineAmount(String juz);

  /// No description provided for @revMineEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لم تضف شيئًا بعد'**
  String get revMineEmpty;

  /// No description provided for @revMineAdd.
  ///
  /// In ar, this message translates to:
  /// **'أضف ما تحفظه'**
  String get revMineAdd;

  /// No description provided for @revMineFromPlans.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{من خططك: آية واحدة} =2{من خططك: آيتان} few{من خططك: {count} آيات} many{من خططك: {count} آية} other{من خططك: {count} آية}}'**
  String revMineFromPlans(int count);

  /// No description provided for @revMineRecent.
  ///
  /// In ar, this message translates to:
  /// **'حفظته حديثًا'**
  String get revMineRecent;

  /// No description provided for @revMineLong.
  ///
  /// In ar, this message translates to:
  /// **'حفظته منذ مدة'**
  String get revMineLong;

  /// No description provided for @revRemove.
  ///
  /// In ar, this message translates to:
  /// **'إزالة'**
  String get revRemove;

  /// No description provided for @revAddTitle.
  ///
  /// In ar, this message translates to:
  /// **'ماذا تحفظ؟'**
  String get revAddTitle;

  /// No description provided for @revAddWhole.
  ///
  /// In ar, this message translates to:
  /// **'القرآن كله'**
  String get revAddWhole;

  /// No description provided for @revAddJuzs.
  ///
  /// In ar, this message translates to:
  /// **'أجزاء'**
  String get revAddJuzs;

  /// No description provided for @revAddHizbs.
  ///
  /// In ar, this message translates to:
  /// **'أحزاب'**
  String get revAddHizbs;

  /// No description provided for @revAddSurahs.
  ///
  /// In ar, this message translates to:
  /// **'سور'**
  String get revAddSurahs;

  /// No description provided for @revAddWhen.
  ///
  /// In ar, this message translates to:
  /// **'متى حفظته؟'**
  String get revAddWhen;

  /// No description provided for @revAddLongHelp.
  ///
  /// In ar, this message translates to:
  /// **'يُضاف مباشرة إلى الماضي البعيد'**
  String get revAddLongHelp;

  /// No description provided for @revAddRecentHelp.
  ///
  /// In ar, this message translates to:
  /// **'إذا حفظته خلال آخر 30 يومًا، تراجعه في الماضي القريب أولًا.'**
  String get revAddRecentHelp;

  /// No description provided for @revAddButton.
  ///
  /// In ar, this message translates to:
  /// **'أضف'**
  String get revAddButton;

  /// No description provided for @revAmount.
  ///
  /// In ar, this message translates to:
  /// **'كم تراجع يوميًا؟'**
  String get revAmount;

  /// No description provided for @revAmountHelp.
  ///
  /// In ar, this message translates to:
  /// **'من الماضي البعيد، وتبدأ كل حصة من حيث انتهت السابقة.'**
  String get revAmountHelp;

  /// No description provided for @revQuarter.
  ///
  /// In ar, this message translates to:
  /// **'ربع حزب'**
  String get revQuarter;

  /// No description provided for @revHalf.
  ///
  /// In ar, this message translates to:
  /// **'نصف حزب'**
  String get revHalf;

  /// No description provided for @revCustom.
  ///
  /// In ar, this message translates to:
  /// **'مخصص'**
  String get revCustom;

  /// No description provided for @revCustomTitle.
  ///
  /// In ar, this message translates to:
  /// **'مقدار مخصص'**
  String get revCustomTitle;

  /// No description provided for @revCustomCount.
  ///
  /// In ar, this message translates to:
  /// **'العدد'**
  String get revCustomCount;

  /// No description provided for @revDays.
  ///
  /// In ar, this message translates to:
  /// **'أيام المراجعة'**
  String get revDays;

  /// No description provided for @revDaysHelp.
  ///
  /// In ar, this message translates to:
  /// **'اختر أيام المراجعة. في بقية الأيام، لا يُطلب منك شيء، وما يحين وقت مراجعته ينتظر يوم المراجعة التالي.'**
  String get revDaysHelp;

  /// No description provided for @revHowTitle.
  ///
  /// In ar, this message translates to:
  /// **'كيف تراجع؟'**
  String get revHowTitle;

  /// No description provided for @revHowMine.
  ///
  /// In ar, this message translates to:
  /// **'أضف ما تحفظه: القرآن كله، أو أجزاء، أو أحزابًا، أو سورًا. وما تحفظه في خططك يُضاف تلقائيًا.'**
  String get revHowMine;

  /// No description provided for @revHowNear.
  ///
  /// In ar, this message translates to:
  /// **'ما حفظته في آخر 30 يومًا تراجعه بعد يوم، ثم بعد 3 و7 و14 و30 يومًا. وإذا نظرت إلى بعض الكلمات، تراجعه قبل الموعد.'**
  String get revHowNear;

  /// No description provided for @revHowFar.
  ///
  /// In ar, this message translates to:
  /// **'تراجع بقية محفوظك بالتناوب، حصة كل يوم مراجعة بالمقدار الذي تختاره. تبدأ كل حصة من حيث انتهت السابقة، حتى تراجع محفوظك كله، ثم تبدأ من جديد.'**
  String get revHowFar;

  /// No description provided for @revHowRecite.
  ///
  /// In ar, this message translates to:
  /// **'اضغط «سمّع» وسمّع من حفظك والكلمات مخفية. يتابعك تلقين، وكل كلمة تنظر إليها تُنقص نجمة.'**
  String get revHowRecite;

  /// No description provided for @revHowSelf.
  ///
  /// In ar, this message translates to:
  /// **'إذا راجعت مع شيخك أو في صلاتك، فاختر «راجعته بنفسي».'**
  String get revHowSelf;

  /// No description provided for @revHowWeak.
  ///
  /// In ar, this message translates to:
  /// **'ما نظرت إليه من الماضي البعيد تعود لمراجعته في اليوم التالي، حتى تسمّعه دون نظر.'**
  String get revHowWeak;

  /// No description provided for @revDayNote.
  ///
  /// In ar, this message translates to:
  /// **'اليوم ليس من أيام الحفظ، فلا درس جديد.'**
  String get revDayNote;

  /// No description provided for @revFrom.
  ///
  /// In ar, this message translates to:
  /// **'من'**
  String get revFrom;

  /// No description provided for @revTo.
  ///
  /// In ar, this message translates to:
  /// **'إلى'**
  String get revTo;

  /// No description provided for @revWeakTitle.
  ///
  /// In ar, this message translates to:
  /// **'للتثبيت'**
  String get revWeakTitle;

  /// No description provided for @revJuzs.
  ///
  /// In ar, this message translates to:
  /// **'الأجزاء {a}–{b}'**
  String revJuzs(int a, int b);

  /// No description provided for @revHizbs.
  ///
  /// In ar, this message translates to:
  /// **'الأحزاب {a}–{b}'**
  String revHizbs(int a, int b);

  /// No description provided for @revAddPages.
  ///
  /// In ar, this message translates to:
  /// **'صفحات'**
  String get revAddPages;

  /// No description provided for @revPerDay.
  ///
  /// In ar, this message translates to:
  /// **'{what} كل يوم'**
  String revPerDay(String what);

  /// No description provided for @revSetup.
  ///
  /// In ar, this message translates to:
  /// **'إعداد المراجعة'**
  String get revSetup;

  /// No description provided for @revMushaf.
  ///
  /// In ar, this message translates to:
  /// **'تراجع من'**
  String get revMushaf;

  /// No description provided for @revSetupSave.
  ///
  /// In ar, this message translates to:
  /// **'حفظ'**
  String get revSetupSave;

  /// No description provided for @revNothingToday.
  ///
  /// In ar, this message translates to:
  /// **'لا شيء للمراجعة اليوم'**
  String get revNothingToday;

  /// No description provided for @revDaysNone.
  ///
  /// In ar, this message translates to:
  /// **'بلا أيام مراجعة'**
  String get revDaysNone;

  /// No description provided for @revDaysNoneHelp.
  ///
  /// In ar, this message translates to:
  /// **'لم تختر أي يوم للمراجعة، لذا لن يعود إليك شيء من محفوظك للمراجعة.'**
  String get revDaysNoneHelp;

  /// No description provided for @revRestToday.
  ///
  /// In ar, this message translates to:
  /// **'اليوم ليس من أيام مراجعتك'**
  String get revRestToday;

  /// No description provided for @memDays.
  ///
  /// In ar, this message translates to:
  /// **'أيام الحفظ'**
  String get memDays;

  /// No description provided for @memDaysAll.
  ///
  /// In ar, this message translates to:
  /// **'كل يوم'**
  String get memDaysAll;

  /// No description provided for @memDaysNone.
  ///
  /// In ar, this message translates to:
  /// **'لم تحدد أيامًا للحفظ، فلا درس جديد.'**
  String get memDaysNone;

  /// No description provided for @memDaysHelp.
  ///
  /// In ar, this message translates to:
  /// **'أيام الحفظ لكل خططك. يصلك درس جديد في هذه الأيام فقط، وللمراجعة أيامها الخاصة في صفحة المراجعة.'**
  String get memDaysHelp;

  /// No description provided for @navContact.
  ///
  /// In ar, this message translates to:
  /// **'راسلنا'**
  String get navContact;

  /// No description provided for @tourNext.
  ///
  /// In ar, this message translates to:
  /// **'التالي'**
  String get tourNext;

  /// No description provided for @tourBack.
  ///
  /// In ar, this message translates to:
  /// **'السابق'**
  String get tourBack;

  /// No description provided for @tourSkip.
  ///
  /// In ar, this message translates to:
  /// **'تخطَّ'**
  String get tourSkip;

  /// No description provided for @tourDone.
  ///
  /// In ar, this message translates to:
  /// **'تم'**
  String get tourDone;

  /// No description provided for @tourCount.
  ///
  /// In ar, this message translates to:
  /// **'{n} من {all}'**
  String tourCount(int n, int all);

  /// No description provided for @tourShow.
  ///
  /// In ar, this message translates to:
  /// **'ابدأ جولة الصفحة'**
  String get tourShow;

  /// No description provided for @tourSection.
  ///
  /// In ar, this message translates to:
  /// **'التعريف بالتطبيق'**
  String get tourSection;

  /// No description provided for @tourAgain.
  ///
  /// In ar, this message translates to:
  /// **'جولة في التطبيق'**
  String get tourAgain;

  /// No description provided for @tourAgainHelp.
  ///
  /// In ar, this message translates to:
  /// **'أعد عرض جولة كل صفحة عند فتحها.'**
  String get tourAgainHelp;

  /// No description provided for @tourHomeQuran.
  ///
  /// In ar, this message translates to:
  /// **'اتلُ والمصحف أمامك'**
  String get tourHomeQuran;

  /// No description provided for @tourHomeQuranText.
  ///
  /// In ar, this message translates to:
  /// **'اضغط «تابع» ثم الميكروفون، واتلُ. يتابعك تلقين كلمة بكلمة.'**
  String get tourHomeQuranText;

  /// No description provided for @tourHomeQuick.
  ///
  /// In ar, this message translates to:
  /// **'الفهرس والبحث'**
  String get tourHomeQuick;

  /// No description provided for @tourHomeQuickText.
  ///
  /// In ar, this message translates to:
  /// **'تصفّح السور وابحث عن الآيات، واحفظ علاماتك المرجعية للعودة إلى مواضعك بسهولة.'**
  String get tourHomeQuickText;

  /// No description provided for @tourHomeWird.
  ///
  /// In ar, this message translates to:
  /// **'يومك'**
  String get tourHomeWird;

  /// No description provided for @tourHomeWirdText.
  ///
  /// In ar, this message translates to:
  /// **'حدّد مقدار وردك اليومي، وتابع تقدّمك في إحصائياتك، وحصّن نفسك بالأذكار.'**
  String get tourHomeWirdText;

  /// No description provided for @tourHomeMemorize.
  ///
  /// In ar, this message translates to:
  /// **'الحفظ والمراجعة'**
  String get tourHomeMemorize;

  /// No description provided for @tourHomeMemorizeText.
  ///
  /// In ar, this message translates to:
  /// **'احفظ وراجع يوميًا، واختبر حفظك، واكتشف الآيات المتشابهة، وتابع أخطاءك وتقدّمك.'**
  String get tourHomeMemorizeText;

  /// No description provided for @tourHomeLearn.
  ///
  /// In ar, this message translates to:
  /// **'تعلّم وافهم'**
  String get tourHomeLearn;

  /// No description provided for @tourHomeLearnText.
  ///
  /// In ar, this message translates to:
  /// **'اكتشف أدوات ومصادر تساعدك على فهم القرآن الكريم والتعمّق في معانيه.'**
  String get tourHomeLearnText;

  /// No description provided for @tourHomeBell.
  ///
  /// In ar, this message translates to:
  /// **'الإشعارات'**
  String get tourHomeBell;

  /// No description provided for @tourHomeBellText.
  ///
  /// In ar, this message translates to:
  /// **'هنا تصلك إشعارات التطبيق.'**
  String get tourHomeBellText;

  /// No description provided for @tourQuranMic.
  ///
  /// In ar, this message translates to:
  /// **'اضغط واتلُ'**
  String get tourQuranMic;

  /// No description provided for @tourQuranMicText.
  ///
  /// In ar, this message translates to:
  /// **'اضغط واتلُ من أي موضع. سيجد تلقين مكانك ويتابعك.'**
  String get tourQuranMicText;

  /// No description provided for @tourQuranPage.
  ///
  /// In ar, this message translates to:
  /// **'الصفحة'**
  String get tourQuranPage;

  /// No description provided for @tourQuranPageText.
  ///
  /// In ar, this message translates to:
  /// **'اسحب لتقلّب الصفحات، واضغط مطوّلًا على آية لعرض خياراتها، أو المس الصفحة مرة لعرضها بملء الشاشة.'**
  String get tourQuranPageText;

  /// No description provided for @tourQuranSwipe.
  ///
  /// In ar, this message translates to:
  /// **'تقليب الصفحات'**
  String get tourQuranSwipe;

  /// No description provided for @tourQuranSwipeText.
  ///
  /// In ar, this message translates to:
  /// **'اسحب لتقلّب الصفحات.'**
  String get tourQuranSwipeText;

  /// No description provided for @tourQuranScrollText.
  ///
  /// In ar, this message translates to:
  /// **'مرّر لتقلّب الصفحات.'**
  String get tourQuranScrollText;

  /// No description provided for @tourQuranFull.
  ///
  /// In ar, this message translates to:
  /// **'ملء الشاشة'**
  String get tourQuranFull;

  /// No description provided for @tourQuranFullText.
  ///
  /// In ar, this message translates to:
  /// **'المس الصفحة مرة لعرضها بملء الشاشة، ومرة أخرى لتعود.'**
  String get tourQuranFullText;

  /// No description provided for @tourQuranHold.
  ///
  /// In ar, this message translates to:
  /// **'خيارات الآية'**
  String get tourQuranHold;

  /// No description provided for @tourQuranHoldText.
  ///
  /// In ar, this message translates to:
  /// **'اضغط مطوّلًا على آية لعرض خياراتها.'**
  String get tourQuranHoldText;

  /// No description provided for @tourQuranOptions.
  ///
  /// In ar, this message translates to:
  /// **'خيارات التلاوة'**
  String get tourQuranOptions;

  /// No description provided for @tourQuranOptionsText.
  ///
  /// In ar, this message translates to:
  /// **'«إخفاء» لتتلو من حفظك، و«إطار الآية» يضع إطارًا حول آيتك، و«الأخطاء» لكشف الأخطاء.'**
  String get tourQuranOptionsText;

  /// No description provided for @tourQuranTools.
  ///
  /// In ar, this message translates to:
  /// **'أدوات الصفحة'**
  String get tourQuranTools;

  /// No description provided for @tourQuranToolsText.
  ///
  /// In ar, this message translates to:
  /// **'غيّر مظهر الصفحة، وأضف علامات مرجعية، وابحث.'**
  String get tourQuranToolsText;

  /// No description provided for @tourQuranSurah.
  ///
  /// In ar, this message translates to:
  /// **'التعريف بالسورة'**
  String get tourQuranSurah;

  /// No description provided for @tourQuranSurahText.
  ///
  /// In ar, this message translates to:
  /// **'اضغط على اسم السورة لتعرف أسماءها ومقصدها وفضائلها.'**
  String get tourQuranSurahText;

  /// No description provided for @tourLessonSteps.
  ///
  /// In ar, this message translates to:
  /// **'خطوات الدرس'**
  String get tourLessonSteps;

  /// No description provided for @tourLessonStepsText.
  ///
  /// In ar, this message translates to:
  /// **'استمع، ثم ردّد، ثم سمّع من حفظك. الخطوة الخضراء هي خطوتك الحالية.'**
  String get tourLessonStepsText;

  /// No description provided for @tourLessonMic.
  ///
  /// In ar, this message translates to:
  /// **'ابدأ من هنا'**
  String get tourLessonMic;

  /// No description provided for @tourLessonMicText.
  ///
  /// In ar, this message translates to:
  /// **'▶ للاستماع، والميكروفون للترديد والتسميع.'**
  String get tourLessonMicText;

  /// No description provided for @tourLessonPage.
  ///
  /// In ar, this message translates to:
  /// **'الآيات'**
  String get tourLessonPage;

  /// No description provided for @tourLessonPageText.
  ///
  /// In ar, this message translates to:
  /// **'اضغط مطوّلًا على آية لتسمعها أو تقرأ تفسيرها.'**
  String get tourLessonPageText;

  /// No description provided for @tourReviewReciteWhat.
  ///
  /// In ar, this message translates to:
  /// **'سمّع من حفظك'**
  String get tourReviewReciteWhat;

  /// No description provided for @tourReviewReciteWhatText.
  ///
  /// In ar, this message translates to:
  /// **'النص مخفي، وتظهر كل كلمة حين تقولها.'**
  String get tourReviewReciteWhatText;

  /// No description provided for @tourReviewReciteMicText.
  ///
  /// In ar, this message translates to:
  /// **'اضغط الميكروفون وسمّع من حفظك.'**
  String get tourReviewReciteMicText;

  /// No description provided for @tourReviewRecitePeek.
  ///
  /// In ar, this message translates to:
  /// **'إن نسيت'**
  String get tourReviewRecitePeek;

  /// No description provided for @tourReviewRecitePeekText.
  ///
  /// In ar, this message translates to:
  /// **'اضغط مطوّلًا على الكلمة لتظهر، لكنك ستفقد نجمة.'**
  String get tourReviewRecitePeekText;

  /// No description provided for @tourReviewSetup.
  ///
  /// In ar, this message translates to:
  /// **'محفوظك وإعدادات المراجعة'**
  String get tourReviewSetup;

  /// No description provided for @tourReviewStartText.
  ///
  /// In ar, this message translates to:
  /// **'أضف ما حفظته، وحدّد مقدار المراجعة اليومي، ثم اضغط «حفظ».'**
  String get tourReviewStartText;

  /// No description provided for @tourReviewTodayText.
  ///
  /// In ar, this message translates to:
  /// **'اضغط «ابدأ المراجعة» وسمّع من حفظك.'**
  String get tourReviewTodayText;

  /// No description provided for @tourReviewTodayLaterText.
  ///
  /// In ar, this message translates to:
  /// **'هنا تجد مراجعة كل يوم. اضغط «ابدأ المراجعة» عندما يحين موعدها.'**
  String get tourReviewTodayLaterText;

  /// No description provided for @tourReviewNearText.
  ///
  /// In ar, this message translates to:
  /// **'راجع ما حفظته حديثًا حتى يثبت.'**
  String get tourReviewNearText;

  /// No description provided for @tourReviewFarText.
  ///
  /// In ar, this message translates to:
  /// **'راجع كل يوم جزءًا مما حفظته سابقًا، حتى تراجعه كله.'**
  String get tourReviewFarText;

  /// No description provided for @tourReviewItem.
  ///
  /// In ar, this message translates to:
  /// **'سمّع أو سجّل مراجعتك'**
  String get tourReviewItem;

  /// No description provided for @tourReviewItemText.
  ///
  /// In ar, this message translates to:
  /// **'اضغط «سمّع» هنا، أو «راجعته بنفسي» إن راجعته من قبل، مع شيخك مثلًا.'**
  String get tourReviewItemText;

  /// No description provided for @tourReviewSetupText.
  ///
  /// In ar, this message translates to:
  /// **'اضغط لتعديل محفوظك ومقدار المراجعة اليومي.'**
  String get tourReviewSetupText;

  /// No description provided for @tourPlansReadyText.
  ///
  /// In ar, this message translates to:
  /// **'اضغط على خطة لتبدأ بها.'**
  String get tourPlansReadyText;

  /// No description provided for @tourPlansNewText.
  ///
  /// In ar, this message translates to:
  /// **'أو أنشئ خطتك بنفسك.'**
  String get tourPlansNewText;

  /// No description provided for @tourPlansTodayText.
  ///
  /// In ar, this message translates to:
  /// **'اضغط «ابدأ الدرس».'**
  String get tourPlansTodayText;

  /// No description provided for @tourPlansPlan.
  ///
  /// In ar, this message translates to:
  /// **'خطتك'**
  String get tourPlansPlan;

  /// No description provided for @tourPlansPlanText.
  ///
  /// In ar, this message translates to:
  /// **'هنا ترى تقدّمك ودرسك التالي. اضغط ⋮ لتعديل الخطة أو حذفها.'**
  String get tourPlansPlanText;

  /// No description provided for @tourPlansDaysText.
  ///
  /// In ar, this message translates to:
  /// **'الأيام التي يُضاف فيها درس جديد.'**
  String get tourPlansDaysText;

  /// No description provided for @tourChSuggestText.
  ///
  /// In ar, this message translates to:
  /// **'اقتراح لما يمكنك البدء به الآن.'**
  String get tourChSuggestText;

  /// No description provided for @tourChRangeText.
  ///
  /// In ar, this message translates to:
  /// **'اضغط لتحديد ما حفظته.'**
  String get tourChRangeText;

  /// No description provided for @tourChGamesText.
  ///
  /// In ar, this message translates to:
  /// **'اضغط على تحدٍّ لتبدأه.'**
  String get tourChGamesText;

  /// No description provided for @tourChWeakText.
  ///
  /// In ar, this message translates to:
  /// **'سمّع الآيات التي تعثّرت فيها حتى تثبت.'**
  String get tourChWeakText;

  /// No description provided for @tourChpWords.
  ///
  /// In ar, this message translates to:
  /// **'الكلمات مخفية'**
  String get tourChpWords;

  /// No description provided for @tourChpWordsText.
  ///
  /// In ar, this message translates to:
  /// **'تظهر الكلمات مع تلاوتك. إن نسيت كلمة، اضغط عليها مطوّلًا لتظهر.'**
  String get tourChpWordsText;

  /// No description provided for @tourChpMicText.
  ///
  /// In ar, this message translates to:
  /// **'اضغط على الميكروفون وسمّع من حفظك، ثم اضغط «إنهاء» لترى نتيجتك.'**
  String get tourChpMicText;

  /// No description provided for @tourChrAsk.
  ///
  /// In ar, this message translates to:
  /// **'السؤال'**
  String get tourChrAsk;

  /// No description provided for @tourChrMicText.
  ///
  /// In ar, this message translates to:
  /// **'اضغط على الميكروفون وأجب بالتلاوة.'**
  String get tourChrMicText;

  /// No description provided for @tourNpWayText.
  ///
  /// In ar, this message translates to:
  /// **'اختر كيف تحفظ كل درس. إن لم تعرف، فاختر «المقطع كاملًا».'**
  String get tourNpWayText;

  /// No description provided for @tourNpGoText.
  ///
  /// In ar, this message translates to:
  /// **'اضغط هنا لتبدأ درسك الأول.'**
  String get tourNpGoText;

  /// No description provided for @tourWirdPickText.
  ///
  /// In ar, this message translates to:
  /// **'يُحتسب وردك تلقائيًا أثناء التلاوة.'**
  String get tourWirdPickText;

  /// No description provided for @tourWirdToday.
  ///
  /// In ar, this message translates to:
  /// **'ورد اليوم'**
  String get tourWirdToday;

  /// No description provided for @tourWirdTodayText.
  ///
  /// In ar, this message translates to:
  /// **'تقدّمك اليوم. قرأت وردك دون الميكروفون؟ اضغط «لقد أتممت وردي».'**
  String get tourWirdTodayText;

  /// No description provided for @tourWirdGoalText.
  ///
  /// In ar, this message translates to:
  /// **'غيّر مقدار وردك متى شئت.'**
  String get tourWirdGoalText;

  /// No description provided for @tourWirdRemindText.
  ///
  /// In ar, this message translates to:
  /// **'في الوقت الذي تختاره.'**
  String get tourWirdRemindText;

  /// No description provided for @tourFindMic.
  ///
  /// In ar, this message translates to:
  /// **'ابحث بتلاوتك'**
  String get tourFindMic;

  /// No description provided for @tourFindMicText.
  ///
  /// In ar, this message translates to:
  /// **'اضغط على الميكروفون واتلُ ما تتذكّره من الآية.'**
  String get tourFindMicText;

  /// No description provided for @tourSearchType.
  ///
  /// In ar, this message translates to:
  /// **'اكتب ما تبحث عنه'**
  String get tourSearchType;

  /// No description provided for @tourSearchTypeText.
  ///
  /// In ar, this message translates to:
  /// **'اسم سورة أو رقم صفحة أو كلمات من آية.'**
  String get tourSearchTypeText;

  /// No description provided for @tourMutSurahText.
  ///
  /// In ar, this message translates to:
  /// **'اختر سورة لتتعرّف على متشابهاتها.'**
  String get tourMutSurahText;

  /// No description provided for @tourMutCard.
  ///
  /// In ar, this message translates to:
  /// **'الآية ومتشابهاتها'**
  String get tourMutCard;

  /// No description provided for @tourMutCardText.
  ///
  /// In ar, this message translates to:
  /// **'الكلمات المختلفة مميّزة. اضغط على أي آية لفتحها.'**
  String get tourMutCardText;

  /// No description provided for @tourMutReviewText.
  ///
  /// In ar, this message translates to:
  /// **'يخفي المتشابهات لتتذكّرها بنفسك.'**
  String get tourMutReviewText;

  /// No description provided for @tourAdhkar.
  ///
  /// In ar, this message translates to:
  /// **'عدّ الأذكار'**
  String get tourAdhkar;

  /// No description provided for @tourAdhkarText.
  ///
  /// In ar, this message translates to:
  /// **'اضغط على الذكر كلما قلته ليُحسب لك.'**
  String get tourAdhkarText;

  /// No description provided for @tourChFlash.
  ///
  /// In ar, this message translates to:
  /// **'احفظها قبل أن تختفي'**
  String get tourChFlash;

  /// No description provided for @tourChFlashText.
  ///
  /// In ar, this message translates to:
  /// **'احفظها، ثم سمّعها بعد أن تختفي. لن يبدأ العدّ حتى تغلق هذه النافذة.'**
  String get tourChFlashText;

  /// No description provided for @tourChPageStartsText.
  ///
  /// In ar, this message translates to:
  /// **'اتلُ بداية الصفحة المطلوبة من حفظك.'**
  String get tourChPageStartsText;

  /// No description provided for @tourChNextText.
  ///
  /// In ar, this message translates to:
  /// **'اتلُ الآية التي بعد هذه.'**
  String get tourChNextText;

  /// No description provided for @tourChSimilarText.
  ///
  /// In ar, this message translates to:
  /// **'اتلُ الآية التي بعد هذه، وانتبه ألّا تخلط بينها وبين متشابهاتها.'**
  String get tourChSimilarText;

  /// No description provided for @tourChWhere.
  ///
  /// In ar, this message translates to:
  /// **'اقرأ الآية'**
  String get tourChWhere;

  /// No description provided for @tourChWhereText.
  ///
  /// In ar, this message translates to:
  /// **'اقرأها، ثم اختر أين تقع.'**
  String get tourChWhereText;

  /// No description provided for @tourChPick.
  ///
  /// In ar, this message translates to:
  /// **'اختر الإجابة'**
  String get tourChPick;

  /// No description provided for @tourChPickText.
  ///
  /// In ar, this message translates to:
  /// **'اضغط على إجابتك، ثم «التالي».'**
  String get tourChPickText;

  /// No description provided for @tourChFinish.
  ///
  /// In ar, this message translates to:
  /// **'الآية بلا خاتمتها'**
  String get tourChFinish;

  /// No description provided for @tourChFinishText.
  ///
  /// In ar, this message translates to:
  /// **'تذكّر كيف تُختم هذه الآية.'**
  String get tourChFinishText;

  /// No description provided for @tourChFinishPickText.
  ///
  /// In ar, this message translates to:
  /// **'اختر الخاتمة الصحيحة، ثم اضغط «التالي».'**
  String get tourChFinishPickText;

  /// No description provided for @tourHomeBar.
  ///
  /// In ar, this message translates to:
  /// **'حسابك والإعدادات'**
  String get tourHomeBar;

  /// No description provided for @tourHomeBarText.
  ///
  /// In ar, this message translates to:
  /// **'هنا تجد حسابك وإعداداتك، ويمكنك مراسلتنا أيضًا.'**
  String get tourHomeBarText;

  /// No description provided for @tourPlansRemindText.
  ///
  /// In ar, this message translates to:
  /// **'في الوقت الذي تختاره.'**
  String get tourPlansRemindText;

  /// No description provided for @tourBadges.
  ///
  /// In ar, this message translates to:
  /// **'أوسمتك ومستواك'**
  String get tourBadges;

  /// No description provided for @tourBadgesText.
  ///
  /// In ar, this message translates to:
  /// **'ما تحصّلت عليه بدروسك وتحدّياتك.'**
  String get tourBadgesText;

  /// No description provided for @tourChRecordsText.
  ///
  /// In ar, this message translates to:
  /// **'نتائجك في التحدّيات.'**
  String get tourChRecordsText;

  /// No description provided for @tourNpMushafText.
  ///
  /// In ar, this message translates to:
  /// **'المصحف الذي تحفظ منه.'**
  String get tourNpMushafText;

  /// No description provided for @tourNpWhatText.
  ///
  /// In ar, this message translates to:
  /// **'اختر ما تريد حفظه.'**
  String get tourNpWhatText;

  /// No description provided for @tourNpPaceText.
  ///
  /// In ar, this message translates to:
  /// **'حدّد عدد الآيات أو الصفحات يوميًا، أو اختر موعدًا لإتمام الحفظ.'**
  String get tourNpPaceText;

  /// No description provided for @tourNpDaysText.
  ///
  /// In ar, this message translates to:
  /// **'لن يأتيك درس جديد إلا في هذه الأيام.'**
  String get tourNpDaysText;

  /// No description provided for @tourNpReadyText.
  ///
  /// In ar, this message translates to:
  /// **'أو ابدأ بخطة جاهزة بضغطة واحدة.'**
  String get tourNpReadyText;

  /// No description provided for @memoAlsoReview.
  ///
  /// In ar, this message translates to:
  /// **'تعديل حفظك في صفحة المراجعة أيضًا؟'**
  String get memoAlsoReview;

  /// No description provided for @memoAlsoReviewText.
  ///
  /// In ar, this message translates to:
  /// **'هل تريد تعديل محفوظك في صفحة المراجعة أيضًا؟'**
  String get memoAlsoReviewText;

  /// No description provided for @memoAlsoChallenges.
  ///
  /// In ar, this message translates to:
  /// **'تعديل حفظك في صفحة التحدّيات أيضًا؟'**
  String get memoAlsoChallenges;

  /// No description provided for @memoAlsoChallengesText.
  ///
  /// In ar, this message translates to:
  /// **'هل تريد تعديل محفوظك في صفحة التحدّيات أيضًا؟'**
  String get memoAlsoChallengesText;

  /// No description provided for @memoDontAsk.
  ///
  /// In ar, this message translates to:
  /// **'لا تسألني مرة أخرى'**
  String get memoDontAsk;

  /// No description provided for @memoYes.
  ///
  /// In ar, this message translates to:
  /// **'نعم'**
  String get memoYes;

  /// No description provided for @memoNo.
  ///
  /// In ar, this message translates to:
  /// **'لا'**
  String get memoNo;

  /// No description provided for @memoPickHelp.
  ///
  /// In ar, this message translates to:
  /// **'اختر ما تحفظه، حتى لو كانت سورًا متفرّقة، ثم اضغط «أضف».'**
  String get memoPickHelp;

  /// No description provided for @memoHadFaded.
  ///
  /// In ar, this message translates to:
  /// **'الأجزاء الباهتة موجودة في محفوظك من قبل'**
  String get memoHadFaded;

  /// No description provided for @memoHadAll.
  ///
  /// In ar, this message translates to:
  /// **'هذا موجود في محفوظك من قبل'**
  String get memoHadAll;

  /// No description provided for @chNoMistakesYet.
  ///
  /// In ar, this message translates to:
  /// **'لا يكشف تلقين الأخطاء بعد، فهو يتابع تلاوتك فقط.'**
  String get chNoMistakesYet;

  /// No description provided for @chRoundDetailsVoice.
  ///
  /// In ar, this message translates to:
  /// **'تلوت {right} من {total}'**
  String chRoundDetailsVoice(int right, int total);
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
