// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appName => 'Talqin - تلقين';

  @override
  String get homeHeadline => 'اتلُ، وتلقين يتابعك كلمةً كلمة';

  @override
  String get homeToday => 'اليوم';

  @override
  String get homeMemorize => 'الحفظ والمراجعة';

  @override
  String get homeLearn => 'تعلّم وافهم';

  @override
  String get adhkarTitle => 'أذكار المسلم';

  @override
  String get adhkarHelp =>
      'مجموعة من الأذكار والأدعية التي يحتاجها المسلم في حياته اليومية.';

  @override
  String get tafsirTitle => 'التفسير';

  @override
  String get tafsirHelp => 'الميسر والسعدي وابن كثير وغيرها';

  @override
  String get asbabTitle => 'أسباب النزول';

  @override
  String get asbabHelp => 'لماذا نزلت الآية وفي أي سياق';

  @override
  String get surahInfoTitle => 'التعريف بالسور';

  @override
  String get surahInfoHelp => 'أسماء كل سورة ومقاصدها وفضائلها';

  @override
  String get surahInfoNote => 'اختر سورة لتعرف أسماءها ومقصدها وفضائلها';

  @override
  String get surahInfoOpen => 'التعريف بالسورة';

  @override
  String get surahInfoMakki => 'مكية';

  @override
  String get surahInfoMadani => 'مدنية';

  @override
  String surahInfoOrder(int n) {
    return 'ترتيبها في النزول: $n';
  }

  @override
  String get surahInfoGoal => 'مقصدها';

  @override
  String get surahInfoNames => 'أسماؤها';

  @override
  String get surahInfoVirtues => 'فضائلها';

  @override
  String get surahInfoBukhari => 'أخرجه البخاري';

  @override
  String get surahInfoMuslim => 'أخرجه مسلم';

  @override
  String get surahInfoBoth => 'أخرجه البخاري ومسلم';

  @override
  String surahInfoGrade(String grade) {
    return 'الحكم على الحديث: $grade';
  }

  @override
  String surahInfoMore(int count) {
    return 'أحاديث أخرى ($count)';
  }

  @override
  String get surahInfoHadiths =>
      'الأحاديث المعروضة: ما في الصحيحين، وما حُكم عليه بالصحة أو الحسن';

  @override
  String quranBack(int n) {
    return 'العودة إلى صفحة $n';
  }

  @override
  String get wordsTitle => 'معاني الكلمات';

  @override
  String get wordsHelp => 'شرح لمعاني كلمات القرآن الكريم.';

  @override
  String get tajweedTitle => 'أحكام التجويد';

  @override
  String get tajweedHelp => 'كتب في أحكام رواية ورش';

  @override
  String get mutunTitle => 'المتون القرآنية';

  @override
  String get mutunHelp => 'مجموعة من المتون في التجويد للقراءة والحفظ.';

  @override
  String get hadithTitle => 'الأحاديث';

  @override
  String get hadithHelp => 'مجموعة من الأحاديث النبوية مع شرح مبسّط لمعانيها.';

  @override
  String get navAccount => 'حسابي';

  @override
  String get navSupport => 'ادعمنا';

  @override
  String get continueTitle => 'تابع من حيث توقفت';

  @override
  String get startFatiha => 'ابدأ التلاوة';

  @override
  String get continueAction => 'تابع';

  @override
  String get homeIndexSearch => 'الفهرس والبحث';

  @override
  String get mistakesComingTitle => 'كشف الأخطاء قريبًا';

  @override
  String get mistakesComingBody =>
      'نعمل على تحسين دقة نموذج الذكاء الاصطناعي في اكتشاف أخطاء التلاوة. وستتوفر هذه الميزة قريبًا بإذن الله. وإلى ذلك الحين، يمكنك استخدام التطبيق لمتابعة تلاوتك كلمةً بكلمة.';

  @override
  String get mistakesSoonBadge => 'غير متاح حاليًا، قريبًا إن شاء الله';

  @override
  String get soonBadge => 'قريبًا إن شاء الله';

  @override
  String get followOnlyTitle => 'لم نفعّل ميزة كشف الأخطاء بعد.';

  @override
  String get followOnlyBody => 'التطبيق يتابع تلاوتك فقط، ولا ينبّهك إن أخطأت.';

  @override
  String get mistakesSoonTitle => 'كشف الأخطاء غير متاح الآن';

  @override
  String get mistakesSoonBody =>
      'الخادم لا يستجيب الآن. اتلُ بالتتبّع، وجرّب بعد قليل.';

  @override
  String get modeMemorizeTitle => 'كشف الأخطاء';

  @override
  String get modeFollowTitle => 'التتبّع فقط';

  @override
  String get modeFindTitle => 'ابحث عن آية';

  @override
  String get modeFindHelp =>
      'ابحث عن الآية بصوتك أو بالكتابة، وانتقل مباشرةً إلى موضعها في المصحف.';

  @override
  String get disclaimer =>
      'يعمل كشف الأخطاء بنموذج ذكاء اصطناعي وقد يخطئ؛ فهو للإعانة فقط وليس بديلًا عن شيخ متقن مُجاز.';

  @override
  String get deviceReady => 'جاهز';

  @override
  String deviceLoading(int percent) {
    return 'جارٍ التجهيز $percent%';
  }

  @override
  String get deviceChecking => 'جارٍ التجهيز…';

  @override
  String get deviceServer => 'غير متاح حاليًا';

  @override
  String get deviceSlow => 'جهازك بطيء في متابعة التلاوة.';

  @override
  String get deviceError => 'تعذّر التجهيز';

  @override
  String get startTitle => 'ابحث عن سورة';

  @override
  String get startAuto => 'ابدأ من أي موضع';

  @override
  String get searchTitle => 'ابحث';

  @override
  String get searchAllHint => 'سورة أو صفحة أو كلمات من آية';

  @override
  String goToPage(int page) {
    return 'انتقل إلى الصفحة $page';
  }

  @override
  String ayahCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count آية',
      few: '$count آيات',
      two: 'آيتان',
      one: 'آية واحدة',
    );
    return '$_temp0';
  }

  @override
  String pageN(int page) {
    return 'صفحة $page';
  }

  @override
  String juzN(int juz) {
    return 'الجزء $juz';
  }

  @override
  String hizbN(int hizb) {
    return 'الحزب $hizb';
  }

  @override
  String ayahN(int ayah) {
    return 'الآية $ayah';
  }

  @override
  String ayahRange(int from, int to) {
    return 'الآيات $from–$to';
  }

  @override
  String get basmala => 'البسملة';

  @override
  String surahName(String name) {
    return 'سورة $name';
  }

  @override
  String get startReciting => 'ابدأ التلاوة';

  @override
  String get stop => 'إيقاف';

  @override
  String get statusSearchStart => 'اتلُ من أي موضع…';

  @override
  String get statusSearching => 'يبحث عن موضعك…';

  @override
  String get statusListening => 'يستمع…';

  @override
  String get statusFinishing => 'ينهي تحليل آخر مقطع…';

  @override
  String get statusConnecting => 'يتصل…';

  @override
  String elsewhereAsk(String surah, int ayah) {
    return 'أنت تتلو من $surah، الآية $ayah. ننتقل إليها؟';
  }

  @override
  String get goThere => 'انتقل';

  @override
  String get stayHere => 'ابقَ هنا';

  @override
  String get unsavedTitle => 'لم تحفظ التغييرات.';

  @override
  String get unsavedLeave => 'اخرج دون حفظ';

  @override
  String placeGuess(int percent) {
    return 'ربما هنا ($percent%)، واصل التلاوة…';
  }

  @override
  String get notPlacedYet => 'لم نجد موضعك بعد، واصل التلاوة…';

  @override
  String get startToShowText => 'اضغط على الميكروفون وابدأ التلاوة.';

  @override
  String get hideText => 'إخفاء النص';

  @override
  String get countOk => 'صحيحة';

  @override
  String get countTashkeel => 'تشكيل';

  @override
  String get countLetter => 'الحروف';

  @override
  String get countMissing => 'متروكة';

  @override
  String get countUnsure => 'غير متأكد';

  @override
  String get countExtra => 'زائدة';

  @override
  String get tapWordHint => 'اضغط على أي كلمة لتسمع تلاوتك.';

  @override
  String get followTapHint => 'اضغط مطوّلًا على كلمة لعرض خيارات الآية';

  @override
  String get stopTitle => 'إيقاف التلاوة؟';

  @override
  String get stopBody => 'سيتوقف الاستماع إلى تلاوتك.';

  @override
  String get keepReciting => 'أكمل التلاوة';

  @override
  String get summaryTitle => 'نتيجة التسميع';

  @override
  String summaryWords(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count كلمة',
      few: '$count كلمات',
      two: 'كلمتان',
      one: 'كلمة واحدة',
      zero: 'لم نسمع كلمات',
    );
    return '$_temp0';
  }

  @override
  String get summaryMistakes => 'ما يحتاج إلى مراجعة';

  @override
  String get summaryNoMistakes => 'لم نجد أي أخطاء، أحسنت!';

  @override
  String get summaryNothing => 'لم نسمع شيئًا بعد.';

  @override
  String get newRecitation => 'تسميع جديد';

  @override
  String get done => 'تم';

  @override
  String get showResult => 'النتيجة';

  @override
  String get verdictOk => 'صحيحة';

  @override
  String get verdictTashkeel => 'خطأ في التشكيل';

  @override
  String get verdictLetter => 'خطأ في الحروف';

  @override
  String get verdictMissing => 'كلمة متروكة';

  @override
  String get verdictUnsure => 'غير متأكد';

  @override
  String get verdictExtra => 'كلمة زائدة';

  @override
  String get helpTashkeel => 'الحروف صحيحة، لكن أخطأت في التشكيل.';

  @override
  String get helpLetter => 'سمع التطبيق حروف مختلفة.';

  @override
  String get helpMissing => 'لم نسمع هذه الكلمة منك.';

  @override
  String get helpExtra => 'سمع التطبيق كلامًا خارجًا عن نص الآية بين كلمتين.';

  @override
  String get modelUnsure => 'النموذج غير متأكد';

  @override
  String get expected => 'الصحيح';

  @override
  String get heardFromYou => 'ما سمعه التطبيق';

  @override
  String get correctWays => 'الأوجه الصحيحة لهذه الكلمة';

  @override
  String confidence(String percent) {
    return 'نسبة التأكد: $percent%';
  }

  @override
  String get playWord => 'الكلمة بصوتك';

  @override
  String get playPhrase => 'المقطع كاملًا';

  @override
  String get reciterUnavailable =>
      'صوت القارئ غير متاح الآن. تحقّق من اتصالك بالإنترنت.';

  @override
  String get pause => 'إيقاف مؤقت';

  @override
  String get resume => 'متابعة';

  @override
  String get findPrompt =>
      'ابحث عن آية بتلاوة بضع كلمات عبر الميكروفون، أو بكتابتها في خانة البحث.';

  @override
  String get findSearching => 'يبحث عن الآية…';

  @override
  String get findListening => 'اتلُ بضع كلمات…';

  @override
  String findPlaces(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count موضع، اختر أحدها',
      many: '$count موضعًا، اختر أحدها',
      few: '$count مواضع، اختر أحدها',
      two: 'موضعان، اختر أحدهما',
      one: 'موضع واحد، اضغط عليه لتفتحه',
    );
    return '$_temp0';
  }

  @override
  String get findNone =>
      'لم يتعرف التطبيق على ما قرأت. أعد المحاولة بكلمات أكثر.';

  @override
  String get findUnsure => 'ليس هذا ما قرأت؟ أعد المحاولة بكلمات أكثر.';

  @override
  String get findTypeHint => 'أو اكتب كلمات من الآية';

  @override
  String get findTypedNone =>
      'لم نجد آية بهذه الكلمات. تحقّق مما كتبت، أو جرّب كلمات أخرى من الآية.';

  @override
  String get findSurahs => 'السور';

  @override
  String get findHizbs => 'حزب';

  @override
  String get findJuzs => 'جزء';

  @override
  String get errorConnect =>
      'تعذّر الاتصال بالخادم. تحقّق من اتصالك بالإنترنت.';

  @override
  String errorServer(String message) {
    return 'خطأ في الخادم: $message';
  }

  @override
  String get errorMic => 'اسمح للتطبيق باستخدام الميكروفون.';

  @override
  String get errorMicBusy => 'تعذّر تشغيل الميكروفون.';

  @override
  String get errorNoMic => 'لا يوجد ميكروفون.';

  @override
  String get errorFirstLoad =>
      'تعذّر تحميل المصحف. يحتاج التطبيق إلى الإنترنت لتحميل المصحف.';

  @override
  String get retry => 'أعد المحاولة';

  @override
  String get settingsTitle => 'الإعدادات';

  @override
  String get sectionAppearance => 'المظهر';

  @override
  String get language => 'اللغة';

  @override
  String get theme => 'السمة';

  @override
  String get themeSystem => 'تلقائي';

  @override
  String get themeLight => 'فاتح';

  @override
  String get themeDark => 'داكن';

  @override
  String get quranTextSize => 'حجم خط المصحف';

  @override
  String get quranTextSizeHelp =>
      'كلما كبر الخط طالت الصفحة، مرّر للأسفل لتكملها';

  @override
  String get pageLook => 'مظهر الصفحة';

  @override
  String get pageColors => 'ألوان التجويد';

  @override
  String get pageColorsHelp => 'إخفاء وإظهار ألوان التجويد';

  @override
  String get pageFrame => 'الإطار ومفتاح الألوان';

  @override
  String get pageFrameHelp => 'إظهار أو إخفاؤه إطار المصحف';

  @override
  String get pageMargins => 'هوامش الصفحة';

  @override
  String get pageMarginsHelp =>
      'إظهار الهامش حول النص، أو إخفاؤه لتكبير الكلمات';

  @override
  String get pageAlike => 'إبراز المتشابهات';

  @override
  String get pageAlikeHelp =>
      'تظليل خفيف للآيات المتشابهة، اضغط مطولًا على الآية لتراها';

  @override
  String get pageWarmth => 'درجة الاصفرار';

  @override
  String get pageWarmthHelp => 'خلفية بلون دافئ ومريح للعين';

  @override
  String get textLookTitle => 'لون الصفحة';

  @override
  String get textLookApp => 'كالتطبيق';

  @override
  String get textLookWarm => 'دافئ';

  @override
  String get otherButtons => 'أزرار أخرى';

  @override
  String get sectionReciting => 'التلاوة';

  @override
  String get haptics => 'الاهتزاز';

  @override
  String get hapticsHelp => 'عند البدء والإيقاف وعند إيجاد موضعك';

  @override
  String get sounds => 'صوت البدء والإيقاف';

  @override
  String get soundsHelp => 'تشغيل صوت تنبيهي عند بدء التلاوة وإيقافها';

  @override
  String get micAskTitle => 'أيّ ميكروفون تستعمل؟';

  @override
  String get micAskText =>
      'إذا كان الهاتف قريبًا منك، استخدم ميكروفون الهاتف للحصول على أفضل جودة صوت.';

  @override
  String get micDevice => 'ميكروفون الهاتف';

  @override
  String get micHeadset => 'ميكروفون السماعة';

  @override
  String get micDontAsk => 'لا تسألني مرة أخرى';

  @override
  String get micDontAskHelp => 'يمكنك تغيير ذلك من الإعدادات';

  @override
  String get micSetting => 'الميكروفون مع سماعة بلوتوث';

  @override
  String get micAsk => 'اسألني';

  @override
  String get sectionDevice => 'التتبّع';

  @override
  String get deviceSwitch => 'تتبّع التلاوة';

  @override
  String get deviceSwitchHelp => 'يتابع تلقين تلاوتك كلمة بكلمة.';

  @override
  String deviceSpeed(String score) {
    return 'جاهز · الأداء $score';
  }

  @override
  String get save => 'حفظ';

  @override
  String get cancel => 'إلغاء';

  @override
  String get sectionAbout => 'عن التطبيق';

  @override
  String versionN(String version) {
    return 'الإصدار $version';
  }

  @override
  String get licenses => 'التراخيص';

  @override
  String get licensesHelp => 'المصادر والأدوات المستخدمة في التطبيق';

  @override
  String get countsTitle => 'ما سمعه التطبيق حتى الآن';

  @override
  String get setupStart => 'ابدأ';

  @override
  String get errorNeedsServer =>
      'تعذّر الوصول إلى خادم كشف الأخطاء. تحقّق من اتصالك بالإنترنت، أو اتلُ بالتتبّع فقط.';

  @override
  String get followInstead => 'التتبّع فقط';

  @override
  String errorEarLoading(int percent) {
    return 'تجهيز التتبّع ($percent%)، ابدأ بعد لحظات.';
  }

  @override
  String get errorEarFailed =>
      'تعذّر تجهيز التتبّع. تحقّق من الإنترنت وحاول مجددًا.';

  @override
  String get errorEarSlow =>
      'سرعة الجهاز غير كافية لتتبّع التلاوة. يمكنك القراءة والاستماع كالمعتاد، أو استخدام جهاز أسرع لتتبّع تلاوتك.';

  @override
  String get errorEarBehind =>
      'تعذّر مواصلة التتبّع بالسرعة المطلوبة. أغلق بعض التطبيقات الأخرى وحاول مجددًا.';

  @override
  String get statusLoadingModel => 'جارٍ التجهيز…';

  @override
  String get homeTitle => 'الرئيسية';

  @override
  String get optionMistakes => 'الأخطاء';

  @override
  String get optionHide => 'إخفاء';

  @override
  String get mistakesOnHint => 'كشف الأخطاء مفعّل';

  @override
  String get mistakesOffHint => 'كشف الأخطاء متوقف، تتبّع فقط';

  @override
  String get memorizeTapHint => 'اضغط على الميكروفون واتلُ';

  @override
  String get peekHint => 'اضغط مطوّلًا على كلمة مخفية لتراها';

  @override
  String get signIn => 'سجّل الدخول';

  @override
  String get signInGoogle => 'المتابعة باستخدام Google';

  @override
  String get signingIn => 'جارٍ تسجيل الدخول…';

  @override
  String get signInFailed =>
      'تعذّر تسجيل الدخول. تحقّق من الإنترنت وأعد المحاولة.';

  @override
  String get signInUnavailable => 'تسجيل الدخول غير متاح في هذه النسخة.';

  @override
  String get fullScreen => 'ملء الشاشة';

  @override
  String get mutTitle => 'المتشابهات';

  @override
  String get mutCardHelp => 'آيات تتشابه ألفاظها، وما يفرّق بينها';

  @override
  String get mutHelp =>
      'آيات متشابهة قد يخلط بينها الحافظ، مع تمييز الكلمات المختلفة بالألوان. اضغط على أي آية لفتحها في المصحف.';

  @override
  String get mutSurah => 'السورة';

  @override
  String get mutReview => 'وضع المراجعة';

  @override
  String get mutReviewHelp => 'أخفِ المتشابهات واختبر قدرتك على تذكّرها بنفسك.';

  @override
  String mutWholeSurah(String name) {
    return 'كل متشابهات سورة $name';
  }

  @override
  String get mutNone => 'لا توجد متشابهات مسجّلة هنا.';

  @override
  String mutShow(int count) {
    return 'اعرض المتشابهات ($count)';
  }

  @override
  String mutLikeIt(int count) {
    return 'الآيات التي تشبهها ($count)';
  }

  @override
  String get mutDiffer => 'الكلمات الملوّنة تختلف عنها';

  @override
  String get mutSearch => 'ابحث عن آية بكتابتها أو بتلاوتها';

  @override
  String mutAyahRange(int from, int to) {
    return 'الآيات $from–$to';
  }

  @override
  String mutAyahPart(int ayah) {
    return 'من الآية $ayah';
  }

  @override
  String mutAyahRangePart(int from, int to) {
    return 'من الآيات $from–$to';
  }

  @override
  String mutAction(int count) {
    return 'المتشابهات ($count)';
  }

  @override
  String get mutNoneAyah => 'لا توجد متشابهات مسجّلة لهذه الآية';

  @override
  String get mutCredit =>
      'المصدر: بيانات Quran_Mutashabihat_Data من Waqar144 (برخصة CC0)، المستندة إلى عمل القارئ إدريس العاصم رحمه الله. حُوّلت من ترقيم حفص إلى ترقيم ورش، وقد لا تتطابق بعض المتشابهات مع رواية ورش لاختلاف الروايتين.';

  @override
  String get signOut => 'تسجيل الخروج';

  @override
  String get signOutTitle => 'تسجيل الخروج؟';

  @override
  String get signOutBody =>
      'بياناتك محفوظة في حسابك، وستجدها عند تسجيل الدخول مجددًا.';

  @override
  String get deleteAccount => 'حذف الحساب';

  @override
  String get deleteAccountHelp => 'يحذف حسابك وكل ما فيه نهائيًا.';

  @override
  String get deleteAccountTitle => 'حذف حسابك؟';

  @override
  String get deleteAccountBody =>
      'هل أنت متأكد من حذف حسابك؟ سيُحذف حسابك وجميع بياناتك نهائيًا، ولا يمكن التراجع عن ذلك.';

  @override
  String get deleteAction => 'احذف';

  @override
  String get accountDeleted => 'تم حذف الحساب.';

  @override
  String get deleteFailed =>
      'تعذّر حذف الحساب. تحقّق من الإنترنت وأعد المحاولة.';

  @override
  String get statsTitle => 'إحصائياتك';

  @override
  String streakCaption(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'يوم على التوالي',
      many: 'يومًا على التوالي',
      few: 'أيام على التوالي',
      two: 'يومان على التوالي',
      one: 'يوم على التوالي',
    );
    return '$_temp0';
  }

  @override
  String streakDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count يوم على التوالي',
      many: '$count يومًا على التوالي',
      few: '$count أيام على التوالي',
      two: 'يومان على التوالي',
      one: 'يوم واحد على التوالي',
      zero: 'إحصائياتك',
    );
    return '$_temp0';
  }

  @override
  String streakBest(int count) {
    return 'الأطول: $count';
  }

  @override
  String get streakDone => 'اليوم محسوب في سلسلتك';

  @override
  String get streakKeep =>
      'اتلُ ولو آية واحدة كل يوم للحفاظ على استمرارية سلسلتك';

  @override
  String get streakStart => 'ابدأ سلسلتك بتلاوة القرآن';

  @override
  String get statsToday => 'اليوم';

  @override
  String get statsTime => 'الوقت';

  @override
  String get statsAyahs => 'الآيات';

  @override
  String get statsDays => 'أيام التلاوة';

  @override
  String get statsWeek => 'آخر 7 أيام';

  @override
  String statsWeekTotal(String time) {
    return 'المجموع $time';
  }

  @override
  String get statsCalendar => 'أيام تلاوتك';

  @override
  String get statsLess => 'أقل';

  @override
  String get statsMore => 'أكثر';

  @override
  String get statsQuran => 'ما تلوته من القرآن';

  @override
  String statsCoverageWords(String words, String total) {
    return '$words من $total كلمة';
  }

  @override
  String get statsByJuz => 'جزء';

  @override
  String get statsByHizb => 'حزب';

  @override
  String get statsHizbHelp => 'يتدرّج لون الحزب بحسب مقدار تلاوتك منه';

  @override
  String statsHizbN(int hizb, String percent) {
    return 'الحزب $hizb: $percent%';
  }

  @override
  String get statsJuzHelp => 'يتدرّج لون الجزء بحسب مقدار تلاوتك منه';

  @override
  String statsJuzN(int juz, String percent) {
    return 'الجزء $juz: $percent%';
  }

  @override
  String get statsTotal => 'منذ أن بدأت';

  @override
  String durationM(int m) {
    return '$m د';
  }

  @override
  String durationHM(int h, int m) {
    return '$h س $m د';
  }

  @override
  String get wirdTitle => 'وردك اليومي';

  @override
  String get wirdPick => 'اختر وردك اليومي';

  @override
  String get wirdPickHelp => 'حدّد هدفك اليومي مع التذكير';

  @override
  String get wirdDoneToday => 'أتممت وردك اليوم';

  @override
  String get wirdContinue => 'تابع التلاوة';

  @override
  String get wirdGoal => 'هدفك كل يوم';

  @override
  String get statsPages => 'الصفحات';

  @override
  String wirdMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count دقيقة',
      few: '$count دقائق',
      two: 'دقيقتان',
      one: 'دقيقة واحدة',
    );
    return '$_temp0';
  }

  @override
  String wirdPages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count صفحة',
      few: '$count صفحات',
      two: 'صفحتان',
      one: 'صفحة واحدة',
    );
    return '$_temp0';
  }

  @override
  String wirdOfMinutes(String done, int goal) {
    String _temp0 = intl.Intl.pluralLogic(
      goal,
      locale: localeName,
      other: '$goal دقيقة',
      few: '$goal دقائق',
      two: 'دقيقتين',
      one: 'دقيقة واحدة',
    );
    return '$done من $_temp0';
  }

  @override
  String wirdOfPages(String done, int goal) {
    String _temp0 = intl.Intl.pluralLogic(
      goal,
      locale: localeName,
      other: '$goal صفحة',
      few: '$goal صفحات',
      two: 'صفحتين',
      one: 'صفحة واحدة',
    );
    return '$done من $_temp0';
  }

  @override
  String wirdOfAyahs(String done, int goal) {
    String _temp0 = intl.Intl.pluralLogic(
      goal,
      locale: localeName,
      other: '$goal آية',
      few: '$goal آيات',
      two: 'آيتين',
      one: 'آية واحدة',
    );
    return '$done من $_temp0';
  }

  @override
  String wirdKhatma(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'ختمة كل $days يوم تقريبًا',
      many: 'ختمة كل $days يومًا تقريبًا',
      few: 'ختمة كل $days أيام تقريبًا',
      two: 'ختمة كل يومين',
      one: 'ختمة كل يوم',
    );
    return '$_temp0';
  }

  @override
  String get wirdCustom => 'عدد آخر';

  @override
  String get wirdCustomTitle => 'هدف من اختيارك';

  @override
  String get wirdCustomMinutes => 'كم دقيقة كل يوم؟';

  @override
  String wirdHizbs(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count حزب',
      many: '$count حزبًا',
      few: '$count أحزاب',
      two: 'حزبان',
      one: 'حزب واحد',
    );
    return '$_temp0';
  }

  @override
  String wirdJuzs(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count جزء',
      many: '$count جزءًا',
      few: '$count أجزاء',
      two: 'جزءان',
      one: 'جزء واحد',
    );
    return '$_temp0';
  }

  @override
  String wirdOfHizbs(String done, int goal) {
    String _temp0 = intl.Intl.pluralLogic(
      goal,
      locale: localeName,
      other: '$goal حزب',
      many: '$goal حزبًا',
      few: '$goal أحزاب',
      two: 'حزبين',
      one: 'حزب واحد',
    );
    return '$done من $_temp0';
  }

  @override
  String wirdOfJuzs(String done, int goal) {
    String _temp0 = intl.Intl.pluralLogic(
      goal,
      locale: localeName,
      other: '$goal جزء',
      many: '$goal جزءًا',
      few: '$goal أجزاء',
      two: 'جزأين',
      one: 'جزء واحد',
    );
    return '$done من $_temp0';
  }

  @override
  String get wirdCustomHizbs => 'كم حزب كل يوم؟';

  @override
  String get wirdCustomJuzs => 'كم جزء كل يوم؟';

  @override
  String get wirdCustomPages => 'كم صفحة كل يوم؟';

  @override
  String get wirdCustomAyahs => 'كم آية كل يوم؟';

  @override
  String wirdCustomRange(int most) {
    return 'من 1 إلى $most';
  }

  @override
  String get wirdMarkHint => 'هل قرأت وردك دون استخدام الميكروفون؟';

  @override
  String get wirdMark => 'لقد أتممت وردي';

  @override
  String get wirdMarkAsk => 'هل أتممت وردك اليوم؟';

  @override
  String get wirdMarkYes => 'نعم، أتممته';

  @override
  String get wirdMarkedToday => 'أتممت ورد اليوم';

  @override
  String get wirdUnmark => 'استرجاع';

  @override
  String get wirdRemind => 'ذكّرني بوردي';

  @override
  String wirdRemindHelp(String time) {
    return 'يصلك تذكير يوميًا الساعة $time لإتمام وردك';
  }

  @override
  String get wirdRemindTime => 'وقت التذكير';

  @override
  String get wirdRemindDenied =>
      'الإشعارات غير مفعّلة. فعّلها من إعدادات جهازك لاستقبال التذكيرات.';

  @override
  String get wirdBattery =>
      'لضمان وصول التذكيرات، اسمح للتطبيق بالعمل في الخلفية من إعدادات البطارية.';

  @override
  String get wirdStop => 'إيقاف الورد';

  @override
  String wirdReminderBody(String goal) {
    return 'تذكير بوردك: $goal. أكمل تلاوتك.';
  }

  @override
  String get wirdChannel => 'تذكير الورد';

  @override
  String lessonAyah(String surah, int ayah) {
    return '$surah: الآية $ayah';
  }

  @override
  String lessonAyahs(String surah, int from, int to) {
    return '$surah: الآيات $from–$to';
  }

  @override
  String get reviewTitle => 'مراجعة';

  @override
  String get reviewToday => 'موعد مراجعتها اليوم: سمّعها من حفظك';

  @override
  String reviewLate(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count يوم',
      many: '$count يومًا',
      few: '$count أيام',
      two: 'يومين',
      one: 'يوم',
    );
    return 'فاتك موعد مراجعتها منذ $_temp0: سمّعها الآن';
  }

  @override
  String planLesson(int n) {
    return 'الدرس $n';
  }

  @override
  String get repeatHint =>
      'اضغط على الميكروفون وردّد الآيات كما تظهر أمامك. تُحتسب لك كل تلاوة مكتملة.';

  @override
  String get reciteHint =>
      'النص مخفي: اضغط على الميكروفون وسمّع الآيات من حفظك.';

  @override
  String get listenShort => 'استمع إلى تلاوة القارئ';

  @override
  String get repeatShort => 'ردّد الآيات والنص أمامك';

  @override
  String get testShort => 'سمّع المقطع من حفظك';

  @override
  String get reciteShort => 'سمّع الآيات من حفظك';

  @override
  String get micListen => 'اضغط للاستماع';

  @override
  String get micRepeat => 'اضغط للتكرار';

  @override
  String get micRecite => 'اضغط للتسميع';

  @override
  String get micRead => 'اضغط للقراءة';

  @override
  String get stepHow => 'كيف؟';

  @override
  String get whatIsThis => 'ما هذا؟';

  @override
  String get listenHint => 'اضغط ▶ في الأسفل واستمع إلى القارئ يتلو الآيات.';

  @override
  String get audioUnavailable =>
      'تعذّر تشغيل تلاوة القارئ حاليًا. يمكنك تخطيها أو المحاولة لاحقًا.';

  @override
  String reviewDone(String title) {
    return 'راجعت $title';
  }

  @override
  String lessonDone(String title) {
    return 'حفظت $title';
  }

  @override
  String get stepListen => 'استمع';

  @override
  String get stepRepeat => 'ردّد';

  @override
  String get stepRecite => 'سمّع';

  @override
  String get skipSteps => 'المرحلة التالية';

  @override
  String get stepBack => 'المرحلة السابقة';

  @override
  String get peekCost =>
      'يمكنك إظهار الكلمة بالضغط عليها مطوّلًا، لكن ستخسر نجمة';

  @override
  String peekLimit(int count) {
    return 'لا يمكنك إظهار أكثر من $count كلمات. أعد حفظ هذه الآيات ثم سمّعها من جديد.';
  }

  @override
  String get peekWord => 'أظهر الكلمة';

  @override
  String get peekAyah => 'أظهر الآية';

  @override
  String get reviewPeekCost =>
      'اضغط مطوّلًا على كلمة لتُظهرها أو تُظهر آيتها، وتنقص نجومك.';

  @override
  String get partsEdit => 'عدّل المقاطع';

  @override
  String get partsTitle => 'مقاطع الدرس';

  @override
  String get partsHelp => 'اضغط على نقطة لتقسم عندها أو لتلغي التقسيم.';

  @override
  String get partsCut => 'اقسم هنا';

  @override
  String get partsJoin => 'ألغِ التقسيم هنا';

  @override
  String get partsLess => 'مقاطع أقل';

  @override
  String get partsMore => 'مقاطع أكثر';

  @override
  String get partsRestart => 'إن غيّرت المقاطع، يبدأ الدرس من خطوته الأولى.';

  @override
  String get partsAsWay => 'كما في طريقتك';

  @override
  String get partsSave => 'حفظ';

  @override
  String get wellDone => 'أحسنت!';

  @override
  String pointsN(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count نقطة',
      few: '$count نقاط',
      two: 'نقطتان',
      one: 'نقطة واحدة',
    );
    return '$_temp0';
  }

  @override
  String get badgeNew => 'وسام جديد';

  @override
  String badgesN(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count وسام',
      many: '$count وسامًا',
      few: '$count أوسمة',
      two: 'وسامان',
      one: 'وسام واحد',
      zero: 'لا أوسمة بعد',
    );
    return '$_temp0';
  }

  @override
  String levelN(int n) {
    return 'المستوى $n';
  }

  @override
  String get levelLabel => 'المستوى';

  @override
  String levelNext(String points) {
    return 'تبقّى للوصول إلى المستوى التالي: $points';
  }

  @override
  String get pointsHow =>
      'كل آية تتلوها تمنحك نقطة، وتكسب نقاطًا إضافية بالاستماع والترديد وإكمال الدروس والمراجعات وتحدّيات الحفظ. وكلما جمعت نجومًا أكثر، حصلت على نقاط أكثر.';

  @override
  String get achievementsTitle => 'إنجازاتك';

  @override
  String badgeEarned(String date) {
    return 'تحصّلت عليه يوم $date';
  }

  @override
  String get badgeFirstLesson => 'أول درس';

  @override
  String get badgeFirstLessonWhy => 'أتممت درسك الأول';

  @override
  String get badgeTenLessons => 'عشرة دروس';

  @override
  String get badgeTenLessonsWhy => 'أتممت عشرة دروس';

  @override
  String get badgeFirstSurah => 'سورة كاملة';

  @override
  String get badgeFirstSurahWhy => 'حفظت سورة كاملة';

  @override
  String get badgeAyahs100 => 'مئة آية';

  @override
  String get badgeAyahs100Why => 'حفظت مئة آية في دروسك';

  @override
  String get badgeReviewer => 'مراجِع';

  @override
  String get badgeReviewerWhy => 'أتممت عشر مراجعات';

  @override
  String get badgeChallenge => 'تحدٍّ';

  @override
  String get badgeChallengeWhy => 'أتممت تحديًا في موعده';

  @override
  String get badgeStreak7 => 'أسبوع';

  @override
  String get badgeStreak7Why => 'تلوت سبعة أيام متتالية';

  @override
  String get badgeStreak30 => 'شهر';

  @override
  String get badgeStreak30Why => 'ثلاثين يومًا من التلاوة دون انقطاع';

  @override
  String get badgePages100 => 'مئة صفحة';

  @override
  String get badgePages100Why => 'تلوت مئة صفحة';

  @override
  String get badgeKhatma => 'ختمة';

  @override
  String get badgeKhatmaWhy => 'تلوت القرآن كله';

  @override
  String get plansTitle => 'خطط الحفظ';

  @override
  String get plansYours => 'خططك';

  @override
  String get moreBelow => 'المزيد في الأسفل';

  @override
  String get planStart => 'ابدأ خطة الحفظ';

  @override
  String get planStartHelp => 'استمع، ردّد، ثم سمّع';

  @override
  String get planNew => 'خطة جديدة';

  @override
  String get planDelete => 'حذف الخطة';

  @override
  String get planEdit => 'تعديل الخطة';

  @override
  String get planDeleteAsk => 'هل تريد حذف الخطة وتقدّمك فيها؟';

  @override
  String planLessonsOf(int done, int total) {
    return 'الدروس المنجزة: $done من $total';
  }

  @override
  String planLate(String date) {
    return 'انتهت مدة التحدي يوم $date، أكملها الآن';
  }

  @override
  String planDaysLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'بقي $count يوم',
      many: 'بقي $count يومًا',
      few: 'بقي $count أيام',
      two: 'بقي يومان',
      one: 'بقي يوم واحد',
      zero: 'اليوم آخر يوم',
    );
    return '$_temp0';
  }

  @override
  String get planFinished => 'أتممت الخطة';

  @override
  String get planTodayDone => 'أتممت درس اليوم';

  @override
  String get planContinue => 'أكمل الدرس';

  @override
  String get planBegin => 'ابدأ الدرس';

  @override
  String get lessonNotStarted => 'لم تبدأه بعد';

  @override
  String get lessonStarted => 'بدأته';

  @override
  String get todayLesson => 'درس اليوم';

  @override
  String get todayLessonDone => 'أحسنت، أتممت درس اليوم!';

  @override
  String todayNextLesson(String day) {
    return 'الدرس القادم: $day';
  }

  @override
  String get todayOpenReview => 'ابدأ المراجعة';

  @override
  String reviewsDue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count مراجعة اليوم',
      few: '$count مراجعات اليوم',
      two: 'مراجعتان اليوم',
      one: 'مراجعة واحدة اليوم',
    );
    return '$_temp0';
  }

  @override
  String get presetJuzAmma => 'جزء عمّ';

  @override
  String get presetMulkWeek => 'سورة الملك';

  @override
  String get presetKahfMonth => 'سورة الكهف';

  @override
  String get presetYasinWeeks => 'سورة يس';

  @override
  String get presetBaqara => 'سورة البقرة';

  @override
  String get planReciter => 'القارئ';

  @override
  String get planReady => 'خطط جاهزة';

  @override
  String get planSurah => 'السورة';

  @override
  String get planScopeSurah => 'سورة';

  @override
  String get planScopeJuz => 'جزء';

  @override
  String get planScopeSurahs => 'عدة سور';

  @override
  String get planScopeJuzs => 'عدة أجزاء';

  @override
  String get planJuz => 'الجزء';

  @override
  String get planFromSurah => 'من سورة';

  @override
  String get planToSurah => 'إلى سورة';

  @override
  String get planFromJuz => 'من الجزء';

  @override
  String get planToJuz => 'إلى الجزء';

  @override
  String get planJuzBack => 'ابدأ من آخر الجزء';

  @override
  String get planJuzBackHelp => 'السور الأخيرة أولًا، وكل سورة من أولها';

  @override
  String get planScopeHizb => 'حزب';

  @override
  String get planScopeHizbs => 'عدة أحزاب';

  @override
  String get planHizb => 'الحزب';

  @override
  String get planFromHizb => 'من الحزب';

  @override
  String get planToHizb => 'إلى الحزب';

  @override
  String get planHizbBack => 'ابدأ من آخر الحزب';

  @override
  String planHizbRange(int from, int to) {
    return 'من الحزب $from إلى الحزب $to';
  }

  @override
  String planSurahRange(String from, String to) {
    return 'من سورة $from إلى سورة $to';
  }

  @override
  String planJuzRange(int from, int to) {
    return 'من الجزء $from إلى الجزء $to';
  }

  @override
  String planAyahsRange(int from, int to) {
    return 'الآيات $from–$to';
  }

  @override
  String get planByAyahs => 'آيات كل يوم';

  @override
  String get planByDays => 'موعد للإتمام';

  @override
  String get planAyahsLabel => 'آيات كل يوم';

  @override
  String get planDaysLabel => 'أتمّها في (أيام)';

  @override
  String get planCreate => 'ابدأ الخطة';

  @override
  String get planPaceKept =>
      'الدروس التي أتممتها تبقى كما هي، والإيقاع الجديد يبدأ من الدرس القادم.';

  @override
  String planInDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تحدٍّ: أتمّها في $count يوم',
      many: 'تحدٍّ: أتمّها في $count يومًا',
      few: 'تحدٍّ: أتمّها في $count أيام',
      two: 'تحدٍّ: أتمّها في يومين',
      one: 'تحدٍّ: أتمّها في يوم',
    );
    return '$_temp0';
  }

  @override
  String get listenAyah => 'استمع إلى الآية';

  @override
  String get listenBasmala => 'استمع إلى البسملة';

  @override
  String get listenFromHere => 'استمع من هنا';

  @override
  String get reciteFromHere => 'اتلُ من هذه الآية';

  @override
  String get deleteServerFailed =>
      'تعذّر الحذف. تحقّق من اتصالك بالإنترنت وحاول مجددًا.';

  @override
  String get shareSwitch => 'مشاركة تلاواتي';

  @override
  String get shareSwitchHelp => 'لتطوير وتحسين نموذج الذكاء الاصطناعي.';

  @override
  String get shareSwitchHelpGuest => 'تُرسل دون بياناتك الشخصية.';

  @override
  String get aboutYouTitle => 'عنك (اختياري)';

  @override
  String get aboutYouHelp =>
      'يساعدنا في مراجعة البيانات وتدريب وتحسين النموذج.';

  @override
  String get publishSwitch => 'النشر في مجموعة بيانات مفتوحة';

  @override
  String get publishSwitchHelp =>
      'تُشارك التسجيلات دون اسمك أو أي معلومات عن حسابك، لدعم الأبحاث وتطوير المشاريع القرآنية.';

  @override
  String get sexLabel => 'الجنس';

  @override
  String get sexMale => 'ذكر';

  @override
  String get sexFemale => 'أنثى';

  @override
  String get ageLabel => 'العمر';

  @override
  String get ageUnder18 => 'أقل من 18';

  @override
  String get ageOver50 => 'أكثر من 50';

  @override
  String get tajweedLabel => 'التجويد';

  @override
  String get tajweedKnows => 'أعرف الأحكام';

  @override
  String get tajweedUnknown => 'لا أعرفها';

  @override
  String get notSaid => 'دون تحديد';

  @override
  String get deleteShared => 'اطلب حذف التلاوات التي شاركتها';

  @override
  String contactDeleteShared(String id) {
    return 'أريد حذف التلاوات التي شاركتها.\n\nمعرّف نسخة التطبيق: $id';
  }

  @override
  String get deleteAlsoShared => 'احذف أيضًا التلاوات التي شاركتها';

  @override
  String get deleteAlsoSharedHelp =>
      'تساعد مشاركة تلاوتك على تحسين دقة نموذج الذكاء الاصطناعي.';

  @override
  String get bookmarks => 'العلامات';

  @override
  String get bookmarkAyah => 'احفظ هذه الآية';

  @override
  String get bookmarkedAyah => 'محفوظة (اضغط لإزالتها)';

  @override
  String get bookmarkPage => 'احفظ هذه الصفحة';

  @override
  String get bookmarkedPage => 'الصفحة محفوظة (اضغط لإزالتها)';

  @override
  String get bookmarkDelete => 'حذف';

  @override
  String get aiNoteTitle => 'تنبيه';

  @override
  String get aiNoteDontShow => 'لا تُظهره مرة أخرى';

  @override
  String get aiNoteOk => 'حسنًا';

  @override
  String get aiNoteIcon => 'عن كشف الأخطاء';

  @override
  String licensesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ترخيص',
      many: '$count ترخيصًا',
      few: '$count تراخيص',
      two: 'ترخيصان',
      one: 'ترخيص واحد',
    );
    return '$_temp0';
  }

  @override
  String get updateTitle => 'إصدار جديد من تلقين';

  @override
  String get updateWhatsNew => 'ما الجديد';

  @override
  String get updateNow => 'حدّث الآن';

  @override
  String get updateBody => 'حدّث التطبيق لتصلك أحدث الميزات والإصلاحات.';

  @override
  String get updateLater => 'لاحقًا';

  @override
  String get updateRequired => 'هذا التحديث ضروري لمواصلة استعمال التطبيق';

  @override
  String get countryLabel => 'البلد';

  @override
  String get countrySearch => 'ابحث عن بلد';

  @override
  String get ayahBefore => 'الآية السابقة';

  @override
  String get ayahAfter => 'الآية التالية';

  @override
  String get playSpeed => 'سرعة التلاوة';

  @override
  String get lessonSkipped =>
      'أكمل تسميع الكلمات والآيات المتبقية لإنهاء الدرس.';

  @override
  String get startOver => 'من البداية';

  @override
  String get bookmarkRename => 'تسمية العلامة';

  @override
  String get bookmarkNameHint => 'مثلًا: الورد اليومي';

  @override
  String get bookmarkPages => 'الصفحات';

  @override
  String get bookmarkAyahs => 'الآيات';

  @override
  String bookmarkMoved(String name, int page) {
    return '«$name» الآن على الصفحة $page';
  }

  @override
  String bookmarkSaveHere(int page) {
    return 'احفظ الصفحة $page فيها';
  }

  @override
  String get bookmarksEmptyPages => 'لا توجد صفحات محفوظة بعد.';

  @override
  String get bookmarksEmptyPagesHome => 'لا توجد صفحات محفوظة بعد.';

  @override
  String get bookmarksEmptyAyahs => 'لا توجد آيات محفوظة بعد.';

  @override
  String get undo => 'استرجاع';

  @override
  String get more => 'المزيد';

  @override
  String get planReadyHelp => 'ابدأ بضغطة واحدة.';

  @override
  String get planWhat => 'ماذا تريد أن تحفظ؟';

  @override
  String get planHowMuch => 'كم تحفظ كل يوم؟';

  @override
  String get planHowMuchHelp =>
      'عدد الآيات أو الصفحات التي تريد حفظها يوميًا، أو المدة التي تخطّط لإتمام الحفظ خلالها.';

  @override
  String planReadyStarted(int percent) {
    return 'بدأتها · $percent٪';
  }

  @override
  String get planReadyDone => 'أتممتها';

  @override
  String get presetJuzAmmaAbout =>
      'من سورة الناس إلى سورة النبأ، بدءًا من الآخر.';

  @override
  String get presetMulkAbout => 'سورة الملك كاملة، صفحة كل يوم.';

  @override
  String get presetKahfAbout => 'سورة الكهف كاملة، صفحة كل يوم.';

  @override
  String get presetYasinAbout => 'سورة يس كاملة، صفحة كل يوم.';

  @override
  String get presetBaqaraAbout => 'سورة البقرة كاملة، صفحة كل يوم.';

  @override
  String get scrollDownHint => 'مرّر للأسفل لتنتقل بين الصفحات';

  @override
  String get scrollDownRest => 'مرّر للأسفل لترى بقية الصفحة';

  @override
  String get contactTitle => 'تواصل معنا';

  @override
  String get contactSubtitle => 'سؤال، أو مشكلة، أو اقتراح';

  @override
  String get contactHelp => 'لا تتردد في مراسلتنا.';

  @override
  String get contactQuestion => 'سؤال';

  @override
  String get contactProblem => 'مشكلة';

  @override
  String get contactIdea => 'اقتراح';

  @override
  String get contactName => 'الاسم';

  @override
  String get contactEmail => 'البريد الإلكتروني';

  @override
  String get contactBadEmail => 'أدخل بريد إلكتروني صحيح.';

  @override
  String get contactRequired => 'هذا الحقل مطلوب.';

  @override
  String get contactMessageQuestion => 'سؤالك';

  @override
  String get contactMessageProblem =>
      'ما الذي حدث؟ أخبرنا بالمشكلة التي واجهتك.';

  @override
  String get contactMessageIdea => 'اقتراحك';

  @override
  String get contactSend => 'أرسل';

  @override
  String get contactSending => 'جارٍ الإرسال…';

  @override
  String get contactSent => 'وصلتنا رسالتك';

  @override
  String get contactSentHelp => 'شكرًا لتواصلك معنا، تم استلام رسالتك.';

  @override
  String get contactBack => 'رجوع';

  @override
  String get contactAnother => 'أرسل رسالة أخرى';

  @override
  String get contactNoConnection =>
      'تعذّر الإرسال. تحقّق من الإنترنت وأعد المحاولة.';

  @override
  String get contactGithubHelp =>
      'إذا تعذّر إرسال رسالتك من هنا، يمكنك مراسلتنا عبر GitHub Issues. تذكّر أن ما تنشره هناك يكون متاحًا للجميع، وأنك تحتاج إلى حساب على GitHub. تجنّب مشاركة أي معلومات شخصية.';

  @override
  String get contactOnGithub => 'التواصل عبر GitHub';

  @override
  String get errorQuiet => 'انتهت الجلسة بسبب عدم النشاط.';

  @override
  String get shareNoMore => 'لا تسألني مرة أخرى';

  @override
  String lineQueue(int position, String wait) {
    return 'أنت رقم $position في الانتظار (نحو $wait). تابع تلاوتك، وسنعرض لك الأخطاء إن وجدت فور وصول دورك.';
  }

  @override
  String waitSeconds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ثانية',
      few: '$count ثوانٍ',
      two: 'ثانيتين',
      one: 'ثانية',
    );
    return '$_temp0';
  }

  @override
  String waitMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count دقيقة',
      few: '$count دقائق',
      two: 'دقيقتين',
      one: 'دقيقة',
    );
    return '$_temp0';
  }

  @override
  String get offBusy =>
      'خادم كشف الأخطاء مزدحم الآن، جرّب بعد قليل. يمكنك مواصلة التلاوة دون كشف الأخطاء.';

  @override
  String get offFull =>
      'خادم كشف الأخطاء ممتلئ الآن، جرّب بعد قليل. يمكنك مواصلة التلاوة دون كشف الأخطاء. ';

  @override
  String get offDown =>
      'خادم كشف الأخطاء متوقف الآن، جرّب بعد قليل. يمكنك مواصلة التلاوة دون كشف الأخطاء. ';

  @override
  String get offElsewhere =>
      'كشف الأخطاء الآن يتبع أحدث تلاوة لك، يمكنك مواصلة التلاوة.';

  @override
  String offLimit(String time, String when) {
    return 'انتهى وقت استخدام ميزة كشف الأخطاء المتاح لك اليوم ($time). يمكنك استخدامها مجددًا $when، أو مواصلة التلاوة دون كشف الأخطاء.';
  }

  @override
  String get limitTitle => 'بلغت الحدّ اليومي لاستخدام ميزة كشف الأخطاء.';

  @override
  String get atMidnight => 'عند منتصف الليل';

  @override
  String atHour(String time) {
    return 'الساعة $time';
  }

  @override
  String leftMinutesShort(int count) {
    return 'بقي $count د';
  }

  @override
  String timeLow(String time) {
    return 'كشف الأخطاء: بقي $time اليوم';
  }

  @override
  String get checkingToday => 'كشف الأخطاء اليوم';

  @override
  String checkingLeft(String left, String total, String when) {
    return 'بقي $left من $total، ويتجدد $when';
  }

  @override
  String get offSignIn =>
      'سجّل الدخول لاستخدام ميزة كشف الأخطاء، أو تابع التلاوة دونها.';

  @override
  String get needSignIn => 'سجّل الدخول لاستخدام ميزة كشف الأخطاء.';

  @override
  String needSignInFree(String time) {
    return 'كشف الأخطاء مجاني، $time كل يوم، ويحتاج إلى حساب.';
  }

  @override
  String get mistakesTitle => 'أخطائي';

  @override
  String mistakesEmpty(int count) {
    return 'لا توجد أخطاء حتى الآن. ستظهر هنا آخر $count خطأ في تلاوتك، ويمكنك حذفها متى شئت.';
  }

  @override
  String get mistakesStats => 'الإحصائيات';

  @override
  String get mistakesHistory => 'السجل';

  @override
  String get mistakesWords => 'أكثر الكلمات خطأً';

  @override
  String get mistakesLetters => 'أكثر الحروف والحركات خطأً';

  @override
  String get mistakesWeeks => 'كل أسبوع';

  @override
  String mistakesPer100(String value) {
    return '$value لكل 100 كلمة';
  }

  @override
  String mistakesTimes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count مرة',
      few: '$count مرات',
      two: 'مرتان',
      one: 'مرة',
    );
    return '$_temp0';
  }

  @override
  String get mistakesDelete => 'حذف جميع أخطائي المحفوظة';

  @override
  String get mistakesDeleteSure => 'ستُحذف جميع الأخطاء المحفوظة نهائيًا.';

  @override
  String get mistakesMore => 'المزيد';

  @override
  String get mistakesNeedInternet => 'كشف الأخطاء يتطلب اتصالًا بالإنترنت.';

  @override
  String get newTitle => 'تلاوة جديدة؟';

  @override
  String get newBody => 'ستختفي نتيجة التلاوة السابقة. هل اطّلعت عليها؟';

  @override
  String get newProSaved => 'أخطاؤك محفوظة في «أخطائي» لتراجعها لاحقًا.';

  @override
  String get newStart => 'تلاوة جديدة';

  @override
  String get mistakesCardHelp => 'أخطاؤك السابقة وإحصائياتها';

  @override
  String get mistakesSignIn =>
      'سجّل الدخول لحفظ أخطائك، ومراجعتها ومتابعة تقدّمك.';

  @override
  String get lessonCheckSoon =>
      'كشف الأخطاء قريبًا إن شاء الله: نعمل على تحسين نماذجنا.';

  @override
  String get lessonNotChecked =>
      'لم تكن ميزة كشف الأخطاء مفعّلة أثناء هذه التلاوة. فعّلها أثناء التسميع إذا أردت.';

  @override
  String get lessonClean => 'سمّعت بلا أخطاء، ما شاء الله.';

  @override
  String lessonMistakes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count خطأً، تراها ملوّنة في النص.',
      few: '$count أخطاء، تراها ملوّنة في النص.',
      two: 'خطآن، تراهما ملوّنين في النص.',
      one: 'خطأ واحد، تراه ملوّنًا في النص.',
    );
    return '$_temp0';
  }

  @override
  String get reportThis => 'أخطأ التطبيق في الحكم؟';

  @override
  String get reportDone => 'تم الإبلاغ';

  @override
  String get reportSending => 'جارٍ إرسال البلاغ…';

  @override
  String get reportWhy => 'ما الذي حدث؟';

  @override
  String get reportHeardWrong => 'قرأتها صحيحة لكنه سمعها خطأ';

  @override
  String get reportWaqf => 'لم ينتبه للوقف أو الوصل';

  @override
  String get reportAnotherWay => 'قرأتها بوجه آخر صحيح عند ورش';

  @override
  String get reportWrongWord => 'الحكم على كلمة غير التي قرأتها';

  @override
  String get reportNoise => 'كان هناك ضجيج أو تقطّع في الصوت';

  @override
  String get reportOther => 'سبب آخر';

  @override
  String get reportMissed => 'قرأتها خطأ لكنه إعتبرها صحيحة';

  @override
  String get reportNote => 'ملاحظة (اختيارية)';

  @override
  String get reportSend => 'أرسل';

  @override
  String get reportWhat => 'سيتم ارسال التسجيل ليارجعه فريقنا.';

  @override
  String get reportThanks => 'شكرًا لك، تم إرسال بلاغك بنجاح.';

  @override
  String get appShortName => 'تلقين';

  @override
  String get next => 'التالي';

  @override
  String get introBody => 'يتابع تلاوتك، ويكشف أخطاءك، ويعينك على وردك وحفظك.';

  @override
  String get introFollow => 'يتابعك';

  @override
  String get introMistakes => 'يكشف أخطاءك';

  @override
  String get introWird => 'وردك وحفظك';

  @override
  String get demoFollowPrompt => 'اضغط على الميكروفون واتلُ هذه الآية:';

  @override
  String get demoFollowClear => 'اتلُ بصوت واضح ليسمعك التطبيق جيدًا.';

  @override
  String get demoFollowReady => 'لحظة، نجهّز الاستماع…';

  @override
  String get demoFollowDone => 'أحسنت! هكذا يتابعك تلقين في المصحف كله.';

  @override
  String get demoFollowTitle => 'ميزة تتبّع التلاوة';

  @override
  String get demoFollowBody => 'اتلُ، وتلقين يتابعك كلمة بكلمة. جرّب الآن!';

  @override
  String get demoCantRecite => 'تخطي';

  @override
  String get demoChecking => 'يراجع تلاوتك';

  @override
  String get demoExample => 'مثال على اكتشاف الأخطاء';

  @override
  String get demoMistakesTitle => 'أخطاؤك بعد كل وقفة';

  @override
  String get demoMistakesBody =>
      'اتلُ، ودع تلقين يكشف لك أخطاءك واحدةً تلو الأخرى.';

  @override
  String get demoTajweedSoon =>
      'أخطاء التجويد غير مدعومة حاليًا، ونعمل على إضافتها.';

  @override
  String demoStreak(int days) {
    return '$days أيام متتالية';
  }

  @override
  String demoBestStreak(int days) {
    return 'أطول مداومة: $days يومًا';
  }

  @override
  String get demoWirdToday => 'ورد اليوم';

  @override
  String demoWirdPages(int done, int total) {
    return '$done من $total صفحات';
  }

  @override
  String get demoPlan => 'خطة الحفظ: سورة الملك';

  @override
  String get demoReview => 'مراجعة اليوم';

  @override
  String get demoWirdTitle => 'حافظ على وردك';

  @override
  String get demoWirdBody =>
      'حدّد وردك اليومي وتلقَّ تذكيراتك، ونظّم حفظك ومراجعتك، وتابع تقدّمك لتستمر في رحلتك مع القرآن.';

  @override
  String get demoWirdBodyWeb =>
      'حدّد وردك اليومي، ونظّم حفظك ومراجعتك، وتابع تقدّمك لتستمر في رحلتك مع القرآن.';

  @override
  String get demoWirdNote => 'كل تلاوة تُضاف تلقائيًا إلى إحصاءاتك.';

  @override
  String get signUpTitle => 'أنشئ حسابك مجانًا';

  @override
  String get signUpBody =>
      'حسابك يحفظ وردك وخططك وإحصاءاتك وتقدّمك على جميع أجهزتك.';

  @override
  String get signUpWithout => 'المتابعة بلا حساب';

  @override
  String get signUpWithoutHelp =>
      'كل الميزات متاحة دون حساب، ويُحفظ تقدّمك على هذا الجهاز. يتيح لك الحساب مزامنة تقدّمك بين أجهزتك، كما أنه مطلوب لاستخدام ميزة كشف الأخطاء. ويمكنك إنشاء حساب في أي وقت.';

  @override
  String get signUpTerms => 'بالمتابعة، أنت توافق على';

  @override
  String get signUpTermsLink => 'شروط الاستخدام وسياسة الخصوصية';

  @override
  String get termsAndPrivacy => 'الشروط والخصوصية';

  @override
  String get mushafTitle => 'إعدادات المصحف';

  @override
  String get mushafBody =>
      'اختر المصحف الذي تقرأ منه. يمكنك تغييره لاحقًا من الإعدادات.';

  @override
  String get mushafStart => 'ابدأ الآن';

  @override
  String get mushafMaghribi => 'نص ورش لمجمع الملك فهد';

  @override
  String get mushafMaghribiHelp =>
      'نص المجمع بالضبط المغربي، قابل لتغيير الحجم.';

  @override
  String mushafPages(int pages) {
    return '$pages صفحة';
  }

  @override
  String get settingListening => 'الاستماع';

  @override
  String get settingSpeed => 'سرعة التلاوة';

  @override
  String get sectionQuranLook => 'مظهر القرآن';

  @override
  String get settingMushaf => 'المصحف وحجم الخط';

  @override
  String get sectionNotifications => 'الإشعارات';

  @override
  String get settingRemindHelp => 'تذكير يومي بوردك';

  @override
  String get sectionDownloads => 'التنزيلات';

  @override
  String get settingAudio => 'تلاوات القرّاء على جهازك';

  @override
  String settingAudioSize(String size) {
    return '$size ميغابايت';
  }

  @override
  String get settingAudioHelp =>
      'تُنزَّل الآيات التي تستمع إليها لتتمكّن من تشغيلها دون إنترنت.';

  @override
  String get settingAudioClear => 'حذف';

  @override
  String get settingAudioClearTitle => 'حذف تلاوات القرّاء؟';

  @override
  String get settingAudioClearBody =>
      'تُحذف الآيات المخزّنة على جهازك، وتُنزّل مجددًا عند الاستماع إليها.';

  @override
  String get sectionPrivacy => 'الخصوصية';

  @override
  String get profileTitle => 'الملف الشخصي';

  @override
  String get aboutTalqin => 'عن تلقين';

  @override
  String get sectionTalqin => 'تلقين';

  @override
  String get followUs => 'تابعنا';

  @override
  String get aboutTalqinHelp => 'تعرّف على تلقين وهدفه';

  @override
  String get aboutAyahRef => '[القمر: 17]';

  @override
  String get aboutAyahMeaning => '';

  @override
  String get aboutWhat1 =>
      'تلقين تطبيق يعينك على تلاوة القرآن الكريم وحفظه ومراجعته برواية ورش عن نافع. ونرجو أن يكون عونًا لك، لا بديلًا عن الشيخ.';

  @override
  String get aboutWhat2 =>
      'يستمع تلقين إلى تلاوتك ويتابعها كلمةً كلمةً، ويقلّب الصفحات معك، ويعينك على الحفظ بخطط تحددها بنفسك ومراجعات في وقتها، وورد يومي، وكشف أخطاء الحروف والحركات والكلمات، ونحن نعمل جاهدين لتحسينه وإضافة كشف أخطاء التجويد.';

  @override
  String get aboutWhyTitle => 'لماذا رواية ورش؟';

  @override
  String get aboutWhy1 =>
      'رواية ورش عن نافع هي رواية أكثر أهل شمال إفريقيا وغربها، يتلو بها ملايين المسلمين كل يوم. ومع ذلك لم تحظَ باهتمام كبير في الأدوات الحديثة، والبيانات الصوتية فيها قليلة.';

  @override
  String get aboutWhy2 => 'لذلك بدأنا العمل على سدّ هذه الفجوة.';

  @override
  String get aboutSupportTitle => 'ادعم تلقين';

  @override
  String get aboutSupport1 => 'تلقين مجاني بالكامل، وبدون إعلانات.';

  @override
  String get aboutSupport2 =>
      'ويمكنك المساهمة في تطويره بمشاركة تلاواتك، والإبلاغ عن الأخطاء التي تلاحظها، ومشاركته مع الآخرين ليستفيدوا منه.';

  @override
  String get aboutSupportAction => 'ساهم معنا';

  @override
  String get supportIntro =>
      'تلقين مجاني بالكامل، ونريد أن يبقى كذلك. إليك بعض الطرق التي يمكنك المساهمة بها.';

  @override
  String get supportGiveTitle => 'التبرعات';

  @override
  String get supportGiveBody =>
      'لم نفتح باب التبرعات بعد. ستجد التفاصيل على موقعنا:';

  @override
  String get supportVoiceTitle => 'شارك تلاواتك';

  @override
  String get supportVoiceBody =>
      'تساعد تلاواتك في تدريب الذكاء الاصطناعي وتحسين دقته في التعرّف على التلاوة وكشف الأخطاء.';

  @override
  String get supportVoiceOn =>
      'أنت تساهم في تطوير تلقين بمشاركة تلاواتك، جزاك الله خيرًا.';

  @override
  String get supportReportTitle => 'أخبرنا بما أخطأ فيه';

  @override
  String get supportReportBody =>
      'كلمة لم يتعرّف عليها بشكل صحيح، أو خطأ في صفحة، أو ميزة لا تعمل كما ينبغي. بلاغك يساعدنا على إصلاحه ليستفيد الجميع.';

  @override
  String get supportCodeTitle => 'طوّر معنا';

  @override
  String get supportCodeBody =>
      'مبرمج، أو مصمّم، أو معلّم قرآن، أو مترجم؟ أخبرنا كيف تحب أن تساهم.';

  @override
  String get supportTellTitle => 'شاركه مع الآخرين';

  @override
  String get supportTellBody => 'شارك تلقين مع أصدقائك وساعدنا في نشره.';

  @override
  String get aboutSharingTitle => 'تلاوتك والبيانات المفتوحة';

  @override
  String get aboutSharing =>
      'لمن شاء أن يشارك تلاواته معنا، فهي تُستخدم لتدريب النموذج وتحسينه؛ فكلما كانت البيانات كثيرة ومتنوعة من أصوات وأعمار مختلفة، زادت دقة النموذج.';

  @override
  String get aboutDua =>
      'نسأل الله أن يتقبّل هذا العمل، وأن يجعله خالصًا لوجهه، نافعًا لعباده، وأن يرزقنا وإياكم حسن تلاوة كتابه والعمل به.';

  @override
  String get shareApp => 'شارك التطبيق';

  @override
  String shareAppText(String link) {
    return 'تلقين: اتلُ القرآن، وتلقين يتابعك كلمة بكلمة ويكشف أخطاءك. $link';
  }

  @override
  String get rateApp => 'قيّم التطبيق';

  @override
  String get rateAppHelp => 'على Google Play';

  @override
  String joinedOn(String date) {
    return 'انضممت في $date';
  }

  @override
  String get shareAskTitle => 'ساعدنا في تحسين تلقين';

  @override
  String get shareAskBody =>
      'يتعلّم تلقين متابعة التلاوة وكشف الأخطاء من تلاوات حقيقية بأصوات مختلفة. بموافقتك، تُرسَل تسجيلات تلاوتك داخل التطبيق، مع الكلمات التي تابعها، إلى خوادم تلقين، ويستعملها فريقنا لتدريب نماذج الذكاء الاصطناعي وتحسينها، فتعمّ الفائدة مع كل من يتلو القرآن بإذن الله.';

  @override
  String get shareAskWhat =>
      'يُرسَل صوت تلاوتك فقط، دون أي بيانات أخرى من جهازك. نحتفظ بالتسجيلات داخل خوادمنا، وبنسخة مجهولة الهوية في مساحة خاصة بنا على Hugging Face، لا يمكن الوصول إليها إلا من قِبل فريقنا.';

  @override
  String get shareAskNot =>
      'لا نبيع تسجيلاتك، ولا ننشرها إلا إذا سمحت بذلك بنفسك من الإعدادات.';

  @override
  String get shareAskStop =>
      'يمكنك إيقافها متى شئت، وحذف ما أرسلته، من قسم الخصوصية في الإعدادات.';

  @override
  String get shareAskAgainTitle => 'هل تساعدنا في تحسين تلقين؟';

  @override
  String get shareAskOk => 'حسنًا، أوافق';

  @override
  String get shareAskNo => 'لا، شكرًا';

  @override
  String get shareAskThanks => 'جزاك الله خيرًا!';

  @override
  String get shareAskAbout =>
      'إن شئت، أخبرنا قليلًا عنك لتساعدنا على تدريب النموذج (اختياري):';

  @override
  String get shareIsOn => 'مفعّلة، جزاك الله خيرًا';

  @override
  String get shareIsOff => 'متوقفة';

  @override
  String get shareWhy =>
      'مشاركة تلاوتك تساعدنا في تحسين دقة نموذج الذكاء الاصطناعي، لتعمّ الفائدة بإذن الله.';

  @override
  String get shareOffTitle => 'إيقاف مشاركة تلاوتك؟';

  @override
  String get shareOffBody =>
      'مشاركة تلاواتك تساعدنا في تحسين دقة نموذج الذكاء الاصطناعي، لتعمّ الفائدة بإذن الله. ';

  @override
  String get shareKeep => 'أبقِ المشاركة';

  @override
  String get shareStop => 'إيقاف';

  @override
  String get shareThanks => 'جزاك الله خيرًا! تلاواتك تساعد تلقين على التحسّن.';

  @override
  String get demoHideTitle => 'ميزة إخفاء الكلمات';

  @override
  String get demoHideBody =>
      'أخفِ النص بالضغط على زر «إخفاء»، وابدأ التلاوة. ستظهر لك كل كلمة عند قراءتها.';

  @override
  String get mushafMaarifah => 'مصحف دار المعرفة المجوّد';

  @override
  String get mushafMaarifahShop => 'اقتنِ نسخته الورقية';

  @override
  String get mushafWarsh6236 => 'مصحف ورش مصوّر';

  @override
  String get mushafWarsh6236Help => 'أرقام آياته على العدّ الكوفي.';

  @override
  String get mushafKfqc => 'مصحف ورش لمجمع الملك فهد';

  @override
  String get mushafKfqcShort => 'مصحف المجمع';

  @override
  String get mushafKfqcHelp => 'مصحف مجمع الملك فهد لطباعة المصحف الشريف.';

  @override
  String get mushafShathili => 'مصحف الشاذلي';

  @override
  String get mushafShathiliHelp =>
      'مصحف ورش الجزائري (طبعة مجمع الملك فهد) مصوّر، وأرقام آياته على العدّ الكوفي. صفحاته في التطبيق، تعمل بلا إنترنت.';

  @override
  String get mushafPagesSource => 'مصدر الصفحات المصوّرة';

  @override
  String get mushafPagesShort => 'صفحات مصوّرة';

  @override
  String get countMadani => 'عدّ مدني';

  @override
  String get countKufi => 'عدّ كوفي';

  @override
  String get mushafMaarifahHelp =>
      'صفحاته المصوّرة بألوان التجويد، برواية ورش. تُنزَّل كل صفحة حين تقرؤها.';

  @override
  String get mushafDownload => 'المصحف على جهازك';

  @override
  String get mushafDownloadAll => 'تنزيل الكل';

  @override
  String get mushafDownloadStop => 'إيقاف';

  @override
  String get mushafDownloadHelp =>
      'نزّل صفحاته كلها (نحو 60 ميغابايت) لتقرأه بلا إنترنت.';

  @override
  String mushafDownloading(int done, int total) {
    return 'يُنزَّل: $done من $total صفحة';
  }

  @override
  String mushafOnPhone(int done, int total) {
    return '$done من $total صفحة';
  }

  @override
  String get mushafDownloadFailed =>
      'توقّف التنزيل. تحقّق من اتصالك بالإنترنت ثم أعد المحاولة.';

  @override
  String get readingMode => 'وضع القراءة';

  @override
  String get readingModeHelp => 'اختر كيف تريد قراءة القرآن';

  @override
  String get readingMushaf => 'المصحف';

  @override
  String get readingSideways => 'عند تدوير الجهاز';

  @override
  String get pagesTurn => 'تقليب الصفحات';

  @override
  String get pagesSwipe => 'بالسحب جانبًا';

  @override
  String get pagesSwipeHelp => 'صفحة بعد صفحة كالكتاب';

  @override
  String get pagesScroll => 'بالتمرير للأسفل';

  @override
  String get pagesScrollHelp => 'الصفحات متتابعة';

  @override
  String get sidewaysOne => 'صفحة بعرض الشاشة';

  @override
  String get sidewaysOneHelp => 'تمرّر الصفحة إلى الأسفل';

  @override
  String get sidewaysTwo => 'صفحتان متقابلتان';

  @override
  String get sidewaysTwoHelp => 'كالمصحف المفتوح';

  @override
  String get readingWide => 'في النافذة العريضة';

  @override
  String get wideOne => 'صفحة واحدة';

  @override
  String get wideOneHelp => 'في وسط النافذة';

  @override
  String get leaveFullScreen => 'الخروج من ملء الشاشة';

  @override
  String get keyTurn => 'قلب الصفحات';

  @override
  String get keyRecite =>
      'بدء التلاوة وإيقافها، أو إيقاف القارئ مؤقتًا ومتابعته';

  @override
  String get keyHide => 'إخفاء النص وإظهاره';

  @override
  String get keyWord => 'خيارات الآية';

  @override
  String get keyBack => 'رجوع';

  @override
  String get pageBefore => 'الصفحة السابقة';

  @override
  String get pageAfter => 'الصفحة التالية';

  @override
  String get turnSideways => 'اقلب الشاشة أفقيًا';

  @override
  String get turnUpright => 'أعد الشاشة عموديًا';

  @override
  String get readingImages => 'مصحف دار المعرفة';

  @override
  String get readingImagesHelp => 'صفحات المصحف بألوان التجويد';

  @override
  String get readingMaghribi => 'نص المجمع';

  @override
  String get readingOriginal => 'نص ورش لمجمع الملك فهد قابل لتغيير الحجم';

  @override
  String get dabtMaghribi => 'بالضبط المغربي';

  @override
  String get optionAyahBox => 'إطار الآية';

  @override
  String get ayahBoxTip => 'إطار يبيّن الآية التي تتلوها';

  @override
  String get pageLoading => 'جارٍ تحميل الصفحة…';

  @override
  String get stripScroll => 'مرِّر لترى البقية';

  @override
  String get pageOffline => 'تعذّر تحميل الصفحة. تحقّق من اتصالك بالإنترنت.';

  @override
  String get pageOfflineHelp => 'نزّل صفحات المصحف كلها لتقرأ دون إنترنت.';

  @override
  String get pageDownloadAll => 'تنزيل كل الصفحات';

  @override
  String get mushafDownloadAskTitle => 'تنزيل المصحف كاملًا';

  @override
  String get mushafDownloadAskBody =>
      'حجم التنزيل نحو 60 ميغابايت. أبقِ التطبيق مفتوحًا حتى يكتمل التنزيل، وستبقى الشاشة مضاءة تلقائيًا. إن خرجت من التطبيق، سيُستأنف التنزيل عند عودتك.';

  @override
  String get mushafDownloadAskGo => 'نزّل الآن';

  @override
  String get pageOrTextA => 'أو اضغط على';

  @override
  String get pageOrTextB => 'في الأعلى لقراءة نص مجمع الملك فهد دون إنترنت.';

  @override
  String get browserSignInTitle => 'أكمل في المتصفح';

  @override
  String get browserSignInBody =>
      'فتحنا صفحة Google في متصفحك. اختر حسابك، ثم عُد إلى تلقين.';

  @override
  String get signInOtherWay =>
      'هذا البريد مرتبط بحساب تلقين آخر. جرّب تسجيل الدخول باستخدام Google أو البريد الإلكتروني وكلمة المرور.';

  @override
  String get howPlansTitle => 'كيف تعمل خطط الحفظ؟';

  @override
  String get howListen => 'استمع إلى تلاوة آيات الدرس بالعدد الذي تختاره.';

  @override
  String get howRepeat =>
      'ردّد الآيات والنص أمامك، وتلقين يتابعك كلمة بكلمة ويعدّ تكراراتك.';

  @override
  String get howRecite =>
      'سمّع من حفظك والنص مخفي. تظهر كل كلمة حين تتلوها، ولك ثلاث نظرات إن نسيت.';

  @override
  String get howReviewTitle => 'راجع';

  @override
  String get howReview =>
      'تبدأ مراجعة كل درس بعد يوم من حفظه بشكل تلقائي، ثم تتباعد المراجعات تدريجيًا: بعد 3 أيام، ثم 7، ثم 14، ثم 30 يومًا، وبعدها كل شهرين أو ثلاثة لترسيخ الحفظ.';

  @override
  String get howPointsTitle => 'اكسب النقاط';

  @override
  String get howPoints =>
      'تكسب نقاطًا وأوسمة مع كل درس ومراجعة، ويمكن لتلقين تذكيرك بدروسك إن شئت.';

  @override
  String get howPlansOk => 'فهمت';

  @override
  String get planMushaf => 'تحفظ من';

  @override
  String get lessonRemind => 'ذكّرني بدروسي';

  @override
  String lessonRemindHelp(String time) {
    return 'نذكّرك بدروسك كل يوم $time';
  }

  @override
  String get remindByTime => 'في وقت محدّد';

  @override
  String get remindBySalah => 'مع الصلوات';

  @override
  String remindAfterAdhan(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'بعد الأذان بـ $n دقيقة',
      many: 'بعد الأذان بـ $n دقيقة',
      few: 'بعد الأذان بـ $n دقائق',
      two: 'بعد الأذان بدقيقتين',
      one: 'بعد الأذان بدقيقة',
    );
    return '$_temp0';
  }

  @override
  String remindBeforeAdhan(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'قبل الأذان بـ $n دقيقة',
      many: 'قبل الأذان بـ $n دقيقة',
      few: 'قبل الأذان بـ $n دقائق',
      two: 'قبل الأذان بدقيقتين',
      one: 'قبل الأذان بدقيقة',
    );
    return '$_temp0';
  }

  @override
  String get remindHourAfter => 'بعد الأذان بساعة';

  @override
  String get remindHourBefore => 'قبل الأذان بساعة';

  @override
  String get remindAtAdhan => 'عند الأذان';

  @override
  String get salahFajr => 'الفجر';

  @override
  String get salahDhuhr => 'الظهر';

  @override
  String get salahAsr => 'العصر';

  @override
  String get salahMaghrib => 'المغرب';

  @override
  String get salahIsha => 'العشاء';

  @override
  String get salahAll => 'كل صلاة';

  @override
  String wirdRemindSalah(String when, String prayers) {
    return 'نذكّرك بوردك $when: $prayers';
  }

  @override
  String lessonRemindSalah(String when, String prayers) {
    return 'نذكّرك بدروسك $when: $prayers';
  }

  @override
  String get salahWhich => 'أيّ الصلوات؟';

  @override
  String get salahNone => 'اختر صلاة واحدة على الأقل';

  @override
  String get salahPlace => 'مدينتك';

  @override
  String get salahPlaceNone => 'اختر مدينتك لحساب مواقيت الصلاة فيها.';

  @override
  String get salahPlaceChange => 'تغيير';

  @override
  String get salahPlaceChoose => 'اختر';

  @override
  String get salahUseGps => 'استخدم موقعي الحالي';

  @override
  String get salahGpsHelp =>
      'نستخدم موقعك لحساب المواقيت فقط. يبقى على جهازك ويتحدّث تلقائيًا عند السفر.';

  @override
  String salahGpsNear(String city) {
    return 'موقعي: قرب $city';
  }

  @override
  String get salahSearch => 'ابحث عن مدينتك';

  @override
  String get salahNoCity =>
      'لم نجد مدينة بهذا الاسم. جرّب اسمًا آخر أو استخدم موقعك.';

  @override
  String get salahLocating => 'جارٍ تحديد موقعك…';

  @override
  String get salahGpsOff =>
      'خدمة الموقع متوقفة على جهازك. فعّلها ثم أعد المحاولة.';

  @override
  String get salahGpsDenied =>
      'لم تسمح بالوصول إلى موقعك. اختر مدينتك من القائمة.';

  @override
  String get salahGpsDeniedForever =>
      'الوصول إلى موقعك محظور. اسمح به من إعدادات التطبيق، أو اختر مدينتك من القائمة.';

  @override
  String get salahGpsFailed =>
      'تعذّر تحديد موقعك. أعد المحاولة أو اختر مدينتك من القائمة.';

  @override
  String get openLocationSettings => 'إعدادات الموقع';

  @override
  String get openAppSettings => 'إعدادات التطبيق';

  @override
  String get salahMethod => 'طريقة الحساب';

  @override
  String salahMethodAuto(String name) {
    return 'المعتمدة في بلدك: $name';
  }

  @override
  String methodName(String m) {
    String _temp0 = intl.Intl.selectLogic(m, {
      'algerian': 'وزارة الشؤون الدينية والأوقاف الجزائرية',
      'morocco': 'وزارة الأوقاف المغربية',
      'tunisia': 'وزارة الشؤون الدينية التونسية',
      'egyptian': 'الهيئة المصرية العامة للمساحة',
      'ummAlQura': 'تقويم أم القرى (مكة المكرمة)',
      'gulfRegion': 'منطقة الخليج',
      'kuwait': 'الكويت',
      'qatar': 'قطر',
      'dubai': 'دبي',
      'jordan': 'الأردن',
      'turkiye': 'رئاسة الشؤون الدينية التركية',
      'karachi': 'جامعة العلوم الإسلامية بكراتشي',
      'singapore': 'سنغافورة وماليزيا',
      'indonesian': 'وزارة الشؤون الدينية الإندونيسية',
      'tehran': 'معهد الجيوفيزياء بطهران',
      'russia': 'الإدارة الدينية لمسلمي روسيا',
      'france': 'اتحاد المنظمات الإسلامية في فرنسا',
      'portugal': 'الجالية الإسلامية في لشبونة',
      'northAmerica': 'الجمعية الإسلامية لأمريكا الشمالية',
      'other': 'رابطة العالم الإسلامي',
    });
    return '$_temp0';
  }

  @override
  String get salahHanafi => 'العصر بالمذهب الحنفي';

  @override
  String get salahHanafiHelp => 'يكون وقت العصر حين يبلغ ظلّ الشيء ضعف طوله.';

  @override
  String get salahTimesNote =>
      'تُحسب مواقيت الصلاة يوميًا على جهازك دون إنترنت. وقد تختلف بضع دقائق عن مواقيت مسجدك.';

  @override
  String get lessonReminderTitle => 'دروس الحفظ';

  @override
  String get lessonReminderBody => 'حان وقت درس اليوم ومراجعاته.';

  @override
  String get lessonChannel => 'تذكير الدروس';

  @override
  String get openNotificationSettings => 'إعدادات الإشعارات';

  @override
  String get lockScreenTitle => 'على شاشة القفل';

  @override
  String get lockScreenHelp =>
      'لإظهار التذكيرات على شاشة القفل، اسمح بذلك من إعدادات جهازك.';

  @override
  String get openBatterySettings => 'إعدادات البطارية';

  @override
  String get settingLessonRemindHelp => 'تذكير يومي بدروس الحفظ';

  @override
  String get planAyahRepeats => 'تكرار كل آية عند الاستماع';

  @override
  String get wirdPickShort => 'حدّد وردك اليومي';

  @override
  String streakShort(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count يوم',
      many: '$count يومًا',
      few: '$count أيام',
      two: 'يومان',
      one: 'يوم واحد',
      zero: 'إحصائياتك',
    );
    return '$_temp0';
  }

  @override
  String get wirdShort => 'وردك اليومي';

  @override
  String get statsShort => 'إحصائياتك';

  @override
  String get tafsirAction => 'تفسير الآية';

  @override
  String get dayAyahTitle => 'آية اليوم';

  @override
  String get tafsirInApp => 'في التطبيق';

  @override
  String get tafsirOffline => 'تعذّر تحميل التفسير من الإنترنت.';

  @override
  String get tafsirUseMuyassar => 'اقرأ التفسير الميسر (دون إنترنت)';

  @override
  String get tafsirNotes => 'الحواشي';

  @override
  String get tafsirSource =>
      'المصدر: مركز تفسير للدراسات القرآنية (tafsir.net)';

  @override
  String get tafsirHafs =>
      'هذا التفسير مكتوب برواية حفص، وقد تختلف بعض الكلمات في رواية ورش.';

  @override
  String get tafsirLoading => 'جاري التحميل…';

  @override
  String get signInEmail => 'المتابعة بالبريد الإلكتروني';

  @override
  String get emailSignInTitle => 'الدخول بالبريد الإلكتروني';

  @override
  String get emailSignUpTitle => 'إنشاء حساب';

  @override
  String get emailForgotTitle => 'نسيت كلمة المرور؟';

  @override
  String get emailSignInHelp => 'سجّل الدخول ببريدك الإلكتروني وكلمة المرور.';

  @override
  String get emailSignUpHelp =>
      'سنرسل إليك رابطًا عبر بريدك الإلكتروني لتأكيد حسابك.';

  @override
  String get emailResetHelp =>
      'أدخل بريدك الإلكتروني لإرسال رابط إعادة تعيين كلمة المرور.';

  @override
  String get emailName => 'اسمك';

  @override
  String get emailNameRequired => 'اكتب اسمك.';

  @override
  String get emailAddress => 'البريد الإلكتروني';

  @override
  String get emailProviders =>
      'إستخدم بريد من مزوّد معروف مثل Gmail أو Outlook أو Hotmail أو Yahoo أو iCloud وغيرها.';

  @override
  String get emailBadFormat => 'عنوان البريد الإلكتروني غير صحيح.';

  @override
  String get emailBadProvider =>
      'لا يُقبل البريد من هذا المزوّد. يُرجى استخدام مزوّد معروف مثل Gmail أو Outlook أو Hotmail أو Yahoo أو iCloud وغيرها.';

  @override
  String get emailPassword => 'كلمة المرور';

  @override
  String get emailCurrentPassword => 'كلمة المرور الحالية';

  @override
  String get emailNewPassword => 'كلمة المرور الجديدة';

  @override
  String get emailShowPassword => 'إظهار كلمة المرور';

  @override
  String get emailHidePassword => 'إخفاء كلمة المرور';

  @override
  String get passwordRequired => 'اكتب كلمة المرور.';

  @override
  String passwordHint(int n) {
    return '$n أحرف على الأقل، فيها حروف وأرقام.';
  }

  @override
  String passwordShort(int n) {
    return '$n أحرف على الأقل.';
  }

  @override
  String get passwordSimple => 'استخدم حروفًا وأرقامًا معًا.';

  @override
  String get passwordWeak => 'كلمة المرور سهلة التخمين. اختر كلمة أقوى.';

  @override
  String get emailSignUpAction => 'إنشاء حسابي';

  @override
  String get emailToSignUp => 'ليس لديك حساب؟ أنشئ حسابًا';

  @override
  String get emailToSignIn => 'لديك حساب؟ سجّل الدخول';

  @override
  String get emailInUse =>
      'لديك حساب بهذا البريد من قبل. سجّل الدخول، أو اختر كلمة مرور جديدة من «نسيت كلمة المرور؟».';

  @override
  String get emailWrongPassword =>
      'البريد الإلكتروني أو كلمة المرور غير صحيحة. إن سجّلت حسابك عبر Google، فادخل بزرّ Google.';

  @override
  String get emailDisabled => 'حسابك موقوف. تواصل معنا.';

  @override
  String get emailTooMany => 'محاولات كثيرة. انتظر بضع دقائق ثم حاول مجددًا.';

  @override
  String get emailOffline =>
      'لا يوجد اتصال بالإنترنت. تحقّق من اتصالك ثم حاول مجددًا.';

  @override
  String get emailNotOpen =>
      'التسجيل بالبريد الإلكتروني غير متاح بعد. استخدم Google حاليًا.';

  @override
  String get emailSignInAgain =>
      'لحماية حسابك، سجّل الخروج ثم سجّل الدخول مجددًا وأعد المحاولة.';

  @override
  String get emailResetSend => 'أرسل لي الرابط';

  @override
  String emailResetSent(String email) {
    return 'إن كان $email مرتبطًا بحساب في تلقين، فستصلك رسالة فيها رابط لاختيار كلمة مرور جديدة. تحقّق من البريد غير المرغوب فيه أيضًا.';
  }

  @override
  String get emailBackToSignIn => 'العودة إلى تسجيل الدخول';

  @override
  String get emailConfirmTitle => 'أكّد بريدك الإلكتروني';

  @override
  String emailConfirmBody(String email) {
    return 'أرسلنا رابط التأكيد إلى $email. افتح الرابط لتفعيل حسابك.';
  }

  @override
  String get emailConfirmSpam =>
      'لم يصلك؟ تحقّق من رسائل الـ spam أو في العروض.';

  @override
  String get emailConfirmed => 'أكّدته';

  @override
  String get emailNotYet =>
      'لم يتأكّد بريدك بعد. افتح الرابط في الرسالة ثم حاول مجددًا.';

  @override
  String get emailSendAgain => 'أرسل الرابط مرة أخرى';

  @override
  String emailSendAgainIn(int seconds) {
    return 'إعادة الإرسال بعد $seconds ث';
  }

  @override
  String get emailSentAgain => 'أرسلنا الرسالة. تحقّق من بريدك الوارد.';

  @override
  String get emailOtherAccount => 'استعمل حسابًا آخر';

  @override
  String get emailConfirmAction => 'تأكيد';

  @override
  String get changePassword => 'تغيير كلمة المرور';

  @override
  String get changePasswordDone => 'تم تغيير كلمة المرور.';

  @override
  String get changePasswordForgot => 'نسيتها؟ أرسل لي رابطًا';

  @override
  String get deletePasswordTitle => 'كلمة المرور';

  @override
  String get deletePasswordBody => 'أدخل كلمة المرور لتأكيد حذف حسابك.';

  @override
  String get emailTaken =>
      'هذا البريد مرتبط بحساب آخر في تلقين، ربما عبر Google. سجّل الدخول بالطريقة التي أنشأت بها الحساب.';

  @override
  String reciterSurahsOnPhone(int count) {
    return '$count من 114 سورة';
  }

  @override
  String get reciterNotDownloaded => 'لم تُنزّل بعد';

  @override
  String reciterDownloadingNow(String surah, int done, int total) {
    return 'جارٍ التنزيل: $surah · $done من $total';
  }

  @override
  String reciterDownloadTitle(String name) {
    return 'تنزيل $name';
  }

  @override
  String get reciterDownloadHelp =>
      'اختر السور التي تريد سماعها دون إنترنت. تبقى على جهازك حتى تحذفها.';

  @override
  String get reciterSelectAll => 'تحديد الكل';

  @override
  String get reciterDownloaded => 'منزّلة';

  @override
  String reciterDownloadSelected(String size) {
    return 'تنزيل المحدّد · $size';
  }

  @override
  String get reciterDownloadAskTitle => 'تنزيل السور المحدّدة؟';

  @override
  String reciterDownloadAskBody(String size) {
    return 'الحجم نحو $size. أبقِ التطبيق مفتوحًا حتى يكتمل التنزيل، وستبقى الشاشة مضاءة تلقائيًا. إذا خرجت من التطبيق، يستأنف التنزيل عند عودتك. يمكنك إيقافه متى شئت، وسيبقى ما نُزّل.';
  }

  @override
  String get reciterDownloadGo => 'تنزيل';

  @override
  String get reciterDownloadDone => 'اكتمل التنزيل.';

  @override
  String get reciterDownloadFailed =>
      'توقف التنزيل. تحقّق من اتصالك بالإنترنت وحاول مجددًا. ما نُزّل سيبقى على جهازك.';

  @override
  String get reciterDownloadBusy =>
      'تلاوات قارئ آخر قيد التنزيل. انتظر حتى يكتمل التنزيل.';

  @override
  String get reciterNotForDownload =>
      'تعذّر جلب تلاوات هذا القارئ. تحقّق من اتصالك بالإنترنت.';

  @override
  String get reciterDelete => 'حذف تلاوات هذا القارئ من جهازك';

  @override
  String get reciterDeleteBody =>
      'ستُحذف كل تلاوات هذا القارئ من جهازك، سواء نزّلتها أو استمعت إليها. وستُنزل من جديد عند الاستماع إليها.';

  @override
  String get planScopePages => 'صفحات';

  @override
  String get planFromPage => 'من الصفحة';

  @override
  String get planToPage => 'إلى الصفحة';

  @override
  String planPageRange(int from, int to) {
    return 'من الصفحة $from إلى الصفحة $to';
  }

  @override
  String get planByPages => 'صفحات كل يوم';

  @override
  String get planPagesLabel => 'صفحات كل يوم';

  @override
  String get planPagesHelp =>
      'كل درس يقتصر على سورة واحدة. إذا انتهت السورة وسط الصفحة، تبدأ السورة التالية في درس جديد.';

  @override
  String reviewNext(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'يعود للمراجعة بعد $days يومًا',
      few: 'يعود للمراجعة بعد $days أيام',
      two: 'يعود للمراجعة بعد يومين',
      one: 'يعود للمراجعة غدًا',
    );
    return '$_temp0';
  }

  @override
  String get chTitle => 'تحدّيات الحفظ';

  @override
  String get chCardHelp => 'راجع حفظك بتحدّيات تشبه اختبار المعلّم';

  @override
  String get howChTitle => 'كيف تعمل تحدّيات الحفظ؟';

  @override
  String get howChRange =>
      'اختر السور أو الأجزاء أو الأحزاب التي تحفظها، أو اكتب أرقام الصفحات أو الآيات. تأتي الأسئلة منها، ويمكنك تغيير اختيارك متى شئت.';

  @override
  String get howChPick =>
      'اختر التحدّي وحدّد المقطع، ثم اختر المستوى أو عدد الأسئلة إن وُجد هذا الخيار، واضغط «ابدأ».';

  @override
  String get howChAnswerTitle => 'أجب';

  @override
  String get howChAnswer =>
      'اتلُ الإجابة من حفظك وتلقين يستمع إليك. وفي «أكمل الآية» و«أين هذه الآية؟» اختر الإجابة باللمس، دون تلاوة.';

  @override
  String get howChHelpTitle => 'إن نسيت';

  @override
  String get howChHelp =>
      'اضغط مطوّلًا على الكلمة المخفية لتظهر، أو اضغط «تلميح» أو «أظهر الإجابة» في أسئلة التلاوة.';

  @override
  String get howChWeak =>
      'ستجد في أعلى صفحة التحدّيات الآيات التي أخطأت فيها أو احتجت إلى مساعدة فيها. راجعها، وستختفي من القائمة حين تتلوها دون مساعدة.';

  @override
  String get howChPoints =>
      'تكسب نقاطًا مع كل تحدٍّ تكمله، وتحصل على أوسمة كلما تقدّمت.';

  @override
  String get chHidden => 'اختبر حفظك';

  @override
  String get chHiddenHelp => 'اتلُ مقطعًا تختاره والكلمات مخفية';

  @override
  String get chFlash => 'اعرض ثم أخفِ';

  @override
  String get chFlashHelp => 'تظهر الآيات لثوانٍ ثم تختفي، فَتْلُها من ذاكرتك';

  @override
  String get chPageStarts => 'أوائل الصفحات';

  @override
  String get chPageStartsHelp => 'نذكر رقم الصفحة، واتلُ أولها';

  @override
  String get chNextAyah => 'اقرأ الآية التالية';

  @override
  String get chNextAyahHelp => 'نعرض آية، واتلُ التي بعدها';

  @override
  String get chFinishAyah => 'أكمل الآية';

  @override
  String get chFinishAyahHelp => 'نعرض آية ناقصة، فاختر كيف تنتهي';

  @override
  String get chSimilar => 'المتشابهات';

  @override
  String get chSimilarHelp =>
      'اتلُ الآية دون أن تخلط بينها وبين الآيات المشابهة لها';

  @override
  String get chWhereIs => 'أين هذه الآية؟';

  @override
  String get chWhereIsHelp =>
      'اختر السورة أو الجزء أو الحزب أو الصفحة، دون تلاوة';

  @override
  String get chRangeTitle => 'ما أحفظه';

  @override
  String get chStepRange => 'حدّد ما تحفظه';

  @override
  String get chStepGames => 'اختر تحدّيًا';

  @override
  String get chRangeHelp =>
      'اختر ما تحفظه من السور أو الأجزاء أو الأحزاب، ويمكنك اختيار أكثر من واحد. أو اكتب أرقام الصفحات أو الآيات، ثم احفظ اختيارك.';

  @override
  String chSurahCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count سورة',
      few: '$count سور',
      two: 'سورتان',
      one: 'سورة واحدة',
    );
    return '$_temp0';
  }

  @override
  String chAyahStretches(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count مقطع من الآيات',
      many: '$count مقطعًا من الآيات',
      few: '$count مقاطع من الآيات',
      two: 'مقطعان من الآيات',
      one: 'مقطع من الآيات',
    );
    return '$_temp0';
  }

  @override
  String get chInsideChosen => 'العناصر الباهتة مشمولة في اختيارك';

  @override
  String get chRangeNone => 'لم تحدّد ما تحفظه بعد';

  @override
  String get chSearchSurah => 'ابحث عن سورة بالاسم أو الرقم';

  @override
  String get chNoSurahFound => 'لا توجد سورة بهذا الاسم';

  @override
  String get chClearAll => 'مسح الكل';

  @override
  String get chNotHere => 'هذا المقطع غير موجود في المصحف. تحقّق من الأرقام.';

  @override
  String chWillAdd(String what) {
    return 'سيُضاف عند الحفظ: $what';
  }

  @override
  String get chRangeFirst => 'حدّد ما تحفظه أولًا لتأتي الأسئلة منه.';

  @override
  String get chFromPlans => 'أضف ما حفظته في خطط الحفظ';

  @override
  String get chRemove => 'احذف';

  @override
  String get chSurah => 'سورة';

  @override
  String get chJuz => 'جزء';

  @override
  String get chHizb => 'حزب';

  @override
  String get chPagesKind => 'صفحات';

  @override
  String get chAyahsKind => 'آيات';

  @override
  String get chFromPage => 'من الصفحة';

  @override
  String get chToPage => 'إلى الصفحة';

  @override
  String get chFrom => 'من سورة';

  @override
  String get chTo => 'إلى سورة';

  @override
  String get chAyah => 'الآية';

  @override
  String chPages(int from, int to) {
    return 'الصفحات $from–$to';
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
  String get chWhichPassage => 'أي مقطع تريد أن تختبر حفظك فيه؟';

  @override
  String get chPlayIn => 'الأسئلة من';

  @override
  String get chAllMemorized => 'كل ما أحفظه';

  @override
  String get chOneStretch => 'مقطع أختاره';

  @override
  String get chLevel => 'المستوى';

  @override
  String get chEasy => 'سهل';

  @override
  String get chMedium => 'متوسط';

  @override
  String get chHard => 'صعب';

  @override
  String get chEasyHelp => 'تظهر أول وآخر كلمة من كل آية';

  @override
  String get chMediumHelp => 'تظهر أول كلمة من كل آية فقط';

  @override
  String get chHardHelp => 'جميع الكلمات مخفية';

  @override
  String get chFlashLong => 'وقت طويل';

  @override
  String get chFlashMid => 'متوسط';

  @override
  String get chFlashShort => 'لمحة';

  @override
  String get chLevelSurah => 'السورة';

  @override
  String get chLevelJuz => 'الجزء';

  @override
  String get chLevelHizb => 'الحزب';

  @override
  String get chLevelPage => 'الصفحة';

  @override
  String get chQuestions => 'عدد الأسئلة';

  @override
  String get chStart => 'ابدأ';

  @override
  String get chChooseOne => 'اختر واحدًا';

  @override
  String get chPickHelp =>
      'اختر ما تريد أن تختبر حفظك فيه. يمكنك اختيار أكثر من واحد.';

  @override
  String get chLevelOneAnswer =>
      'بعض المستويات معطّلة لأن أسئلتها كلها لها الجواب نفسه.';

  @override
  String get chSuggested => 'تحدٍّ مقترح';

  @override
  String chSuggestWeak(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count موضع تعثّرت فيها',
      many: '$count موضعًا تعثّرت فيها',
      few: '$count مواضع تعثّرت فيها',
      two: 'موضعان تعثّرت فيهما',
      one: 'موضع واحد تعثّرت فيه',
    );
    return '$_temp0';
  }

  @override
  String get chWeakTitle => 'تحتاج إلى مراجعة';

  @override
  String get chWeakHelp =>
      'آيات احتجت إلى مساعدة في تلاوتها. راجعها، وستختفي من القائمة حين تتلوها دون مساعدة.';

  @override
  String chWeakTimes(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'احتجت مساعدة $n مرة',
      many: 'احتجت مساعدة $n مرة',
      few: 'احتجت مساعدة $n مرات',
      two: 'احتجت مساعدة مرتين',
      one: 'احتجت مساعدة مرة',
    );
    return '$_temp0';
  }

  @override
  String get chWeakAside => 'ثبّتها';

  @override
  String get chPractise => 'سمّع';

  @override
  String chShowAll(int n) {
    return 'عرض الكل ($n)';
  }

  @override
  String get chShowLess => 'عرض أقل';

  @override
  String get chRecords => 'إحصائياتك';

  @override
  String get chRightAnswers => 'إجابات صحيحة';

  @override
  String get chPlayed => 'تحدّيات مكتملة';

  @override
  String get chBadgeFirst => 'البداية';

  @override
  String get chBadgeFirstHelp => 'أكملت أول تحدٍّ';

  @override
  String get chBadgeAll => 'المستكشف';

  @override
  String get chBadgeAllHelp => 'جرّبت جميع التحدّيات';

  @override
  String get chBadgeDaily7 => 'أسبوع من الاستمرار';

  @override
  String get chBadgeDaily7Help => 'أكملت تحدّي اليوم 7 أيام متتالية';

  @override
  String get chBadgeDaily30 => 'شهر من الاستمرار';

  @override
  String get chBadgeDaily30Help => 'أكملت تحدّي اليوم 30 يومًا متتاليًا';

  @override
  String get chBadgeRight100 => 'مئة إجابة';

  @override
  String get chBadgeRight100Help => 'مئة إجابة صحيحة';

  @override
  String get chBadgeSimilar => 'تمييز المتشابهات';

  @override
  String get chBadgeSimilarHelp => 'تلوت 25 آية من المتشابهات بشكل صحيح';

  @override
  String get chBadgeHardPage => 'صفحة دون نظر';

  @override
  String get chBadgeHardPageHelp => 'تلوت صفحة كاملة على «صعب» دون أي مساعدة';

  @override
  String get chBadgeHardHizb => 'حافظ الحزب';

  @override
  String get chBadgeHardHizbHelp =>
      'تلوت حزبًا كاملًا على «صعب» بنتيجة 90 أو أكثر';

  @override
  String get chBadgeHardJuz => 'حافظ الجزء';

  @override
  String get chBadgeHardJuzHelp => 'جزء كامل على مستوى «صعب» بنتيجة ٩٠ أو أكثر';

  @override
  String chBadgeEarned(String name) {
    return 'وسام جديد: $name';
  }

  @override
  String chPeeks(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'نظرت إلى $n كلمة',
      many: 'نظرت إلى $n كلمة',
      few: 'نظرت إلى $n كلمات',
      two: 'نظرت إلى كلمتين',
      one: 'نظرت إلى كلمة',
    );
    return '$_temp0';
  }

  @override
  String get chCompare => 'قارن بينهما';

  @override
  String get chResult3 => 'ممتاز، بارك الله فيك!';

  @override
  String get chResult2 => 'أحسنت!';

  @override
  String get chResult1 => 'جيد، واصل المراجعة!';

  @override
  String get chResult0 => 'تحتاج إلى مزيد من المراجعة';

  @override
  String chScore(int score) {
    return '$score من 100';
  }

  @override
  String chPassageDetails(int done, int total) {
    return 'تلوت $done من $total كلمة دون مساعدة';
  }

  @override
  String chRoundDetails(int right, int total) {
    return 'أصبت $right من $total';
  }

  @override
  String get chResultWeak => 'آيات تحتاج إلى مراجعة';

  @override
  String get chResultWeakHelp =>
      'أضفناها إلى «مواضع تحتاج مراجعة» في صفحة التحدّيات.';

  @override
  String get chAgain => 'أعِد التحدّي';

  @override
  String get chBackToChallenges => 'العودة إلى التحدّيات';

  @override
  String get chNoPassage => 'تعذّر عرض المقطع. اختر مقطعًا آخر.';

  @override
  String get chNoQuestions =>
      'لا توجد أسئلة كافية فيما تحفظه. أضف المزيد إلى «ما أحفظه».';

  @override
  String get chNoSimilar =>
      'لا توجد آيات متشابهة فيما تحفظه. أضف سورًا أخرى إلى «ما أحفظه».';

  @override
  String chMemorizeNow(int seconds) {
    return 'احفظها جيدًا، ستختفي بعد $seconds ث';
  }

  @override
  String chWordsDone(int done, int total) {
    return '$done من $total كلمة';
  }

  @override
  String chSheetOf(int n, int total) {
    return '$n / $total';
  }

  @override
  String get chPreviewHint => 'ستختفي الكلمات ويبدأ الاستماع تلقائيًا';

  @override
  String get chReady => 'جاهز';

  @override
  String get chQuietPaused =>
      'توقّف الاستماع لطول الصمت، ولم يضع شيء. اضغط على الميكروفون لتكمل من حيث توقفت.';

  @override
  String get chQuietPausedRound =>
      'توقّف الاستماع لطول الصمت. اضغط على الميكروفون لتجيب، أو استخدم التلميح.';

  @override
  String get chSkippedHint => 'تجاوزت بعض الكلمات (بالأحمر). اتلُها لتكمل.';

  @override
  String get chGapHint => 'تجاوزت آية أو أكثر. اتلُها لتكمل.';

  @override
  String get chReciteHint =>
      'اتلُ من حفظك، وستظهر الكلمات مع تلاوتك. اضغط مطوّلًا على أي كلمة لتراها.';

  @override
  String get chPausedHint => 'توقّف مؤقتًا. اضغط على الميكروفون لتكمل.';

  @override
  String get chStartHint => 'اضغط على الميكروفون وابدأ التلاوة من حفظك';

  @override
  String get chFinish => 'إنهاء';

  @override
  String get chPause => 'إيقاف مؤقت';

  @override
  String chAskPage(int page) {
    return 'اتلُ بداية الصفحة $page';
  }

  @override
  String get chAskNext => 'اتلُ الآية التي تلي هذه';

  @override
  String get chAskSimilar => 'اتلُ الآية التي تلي هذه، وانتبه لمتشابهاتها';

  @override
  String get chRight => 'أحسنت!';

  @override
  String get chWrong => 'ليست هذه الآية المطلوبة';

  @override
  String chWrongAt(String where) {
    return 'تلوت من موضع آخر: $where';
  }

  @override
  String chWrongAlike(String where) {
    return 'خلطت بينها وبين آية مشابهة: $where';
  }

  @override
  String chWentPast(String where) {
    return 'تجاوزتَ الآية المطلوبة دون أن نسمعها بوضوح. وصلنا في تلاوتك إلى $where. اضغط على الميكروفون واتلُ الآية المطلوبة.';
  }

  @override
  String get chHint => 'تلميح';

  @override
  String get chShowMe => 'أظهر الإجابة';

  @override
  String get chSeeResult => 'النتيجة';

  @override
  String get chListeningRound => 'نستمع… اتلُ الإجابة';

  @override
  String get chTapToAnswer => 'اضغط على الميكروفون وأجب بالتلاوة';

  @override
  String get chWhichSurah => 'في أي سورة هذه الآية؟';

  @override
  String get chWhichHizb => 'في أي حزب هذه الآية؟';

  @override
  String get chWhichJuz => 'في أي جزء هذه الآية؟';

  @override
  String get chWhichPage => 'في أي صفحة هذه الآية؟';

  @override
  String get chHowItEnds => 'بمَ تُختم هذه الآية؟';

  @override
  String get chFinishEasyHelp => 'الكلمة الأخيرة مخفية، والخيارات مختلفة عنها';

  @override
  String get chFinishMediumHelp =>
      'الكلمة الأخيرة مخفية، والخيارات تشبهها في القافية';

  @override
  String get chFinishHardHelp =>
      'الكلمتان الأخيرتان مخفيتان، والخيارات شديدة الشبه بهما';

  @override
  String get badgesLessons => 'الدروس والتلاوة';

  @override
  String get chBadgesThere => 'أوسمتك ومستواك';

  @override
  String get notificationsTitle => 'الإشعارات';

  @override
  String notificationsNew(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count إشعار جديد',
      many: '$count إشعارًا جديدًا',
      few: '$count إشعارات جديدة',
      two: 'إشعاران جديدان',
      one: 'إشعار جديد',
    );
    return '$_temp0';
  }

  @override
  String get noticesHideAll => 'إخفاء الكل';

  @override
  String get noticeHide => 'إخفاء';

  @override
  String get noticeHidden => 'أُخفي الإشعار';

  @override
  String get noticesHidden => 'أُخفيت الإشعارات';

  @override
  String get noticesEmpty => 'لا إشعارات الآن';

  @override
  String get noticesEmptyHelp =>
      'هنا تظهر أوسمتك الجديدة، والمستويات التي تصل إليها، وكل جديد في تلقين.';

  @override
  String noticeLevel(int n) {
    return 'بلغت المستوى $n';
  }

  @override
  String get noticeLevelHelp => 'أحسنت! اضغط لترى نقاطك وأوسمتك.';

  @override
  String noticeUpdate(String version) {
    return 'إصدار جديد من تلقين: $version';
  }

  @override
  String get noticeUpdateHelp => 'حدّث التطبيق لتجربة ما هو جديد.';

  @override
  String get noticeNow => 'الآن';

  @override
  String noticeMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'منذ $count دقيقة',
      few: 'منذ $count دقائق',
      two: 'منذ دقيقتين',
      one: 'منذ دقيقة',
    );
    return '$_temp0';
  }

  @override
  String noticeHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'منذ $count ساعة',
      few: 'منذ $count ساعات',
      two: 'منذ ساعتين',
      one: 'منذ ساعة',
    );
    return '$_temp0';
  }

  @override
  String get noticeYesterday => 'أمس';

  @override
  String get chCountOther => 'عدد آخر';

  @override
  String chCountUpTo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'حتى $count سؤال فيما اخترت',
      many: 'حتى $count سؤالًا فيما اخترت',
      few: 'حتى $count أسئلة فيما اخترت',
      two: 'سؤالان فقط فيما اخترت',
      one: 'سؤال واحد فقط فيما اخترت',
      zero: 'لا أسئلة فيما اخترت',
    );
    return '$_temp0';
  }

  @override
  String chCountRange(int most) {
    return 'من 1 إلى $most';
  }

  @override
  String get stepListenWhole => 'استمع إلى المقطع كاملًا';

  @override
  String stepListenPart(int n) {
    return 'استمع إلى المقطع $n';
  }

  @override
  String get stepRepeatWhole => 'ردّد المقطع كاملًا';

  @override
  String stepRepeatPart(int n) {
    return 'ردّد المقطع $n';
  }

  @override
  String stepRepeatParts(int a, int b) {
    return 'ردّد المقاطع $a–$b معًا';
  }

  @override
  String stepTestPart(int n) {
    return 'سمّع المقطع $n من حفظك';
  }

  @override
  String get stepTestWhole => 'تدرّب على تسميع المقطع من حفظك';

  @override
  String get stepReciteAll => 'سمّع المقطع كاملًا من حفظك';

  @override
  String stepAyahs(int a, int b) {
    return 'الآيات $a–$b';
  }

  @override
  String stepAyah(int a) {
    return 'الآية $a';
  }

  @override
  String stepAyahPart(int a) {
    return 'جزء من الآية $a';
  }

  @override
  String stepAyahsFromTo(int a, int b) {
    return 'من الآية $a إلى الآية $b';
  }

  @override
  String stepOf(int n, int total) {
    return 'الخطوة $n من $total';
  }

  @override
  String get stepsAll => 'كل الخطوات';

  @override
  String get stepsAllHelp => 'اضغط على أي خطوة للانتقال إليها.';

  @override
  String stepsPart(int n, int total) {
    return 'المقطع $n من $total';
  }

  @override
  String get stepsBefore => 'قبل أن تبدأ';

  @override
  String get stepsEnd => 'في النهاية';

  @override
  String get stepsHere => 'أنت هنا';

  @override
  String get introWhat => 'ما ستفعله';

  @override
  String introTimes(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n مرة',
      many: '$n مرة',
      few: '$n مرات',
      two: 'مرتين',
      one: 'مرة واحدة',
    );
    return '$_temp0';
  }

  @override
  String introListen(String times) {
    return 'استمع إلى القارئ $times';
  }

  @override
  String introRepeat(String times) {
    return 'ردّدها والنص أمامك $times';
  }

  @override
  String introRepeatFade(String times) {
    return 'ردّدها $times مع إخفاء النص تدريجيًا';
  }

  @override
  String introTest(String times) {
    return 'سمّعها من حفظك $times';
  }

  @override
  String introTestHints(String times) {
    return 'سمّعها من حفظك $times مع تقليل التلميحات كل مرة';
  }

  @override
  String get introRecite => 'سمّع الآيات كلها من حفظك لتحصل على النجوم';

  @override
  String get introGoListen => 'ابدأ الاستماع';

  @override
  String get introGoRepeat => 'ابدأ الترديد';

  @override
  String get introGoRecite => 'ابدأ التسميع';

  @override
  String get introText => 'اعرض النص أولًا';

  @override
  String get introHide => 'لا تعرض هذه البطاقة في الخطوات التالية';

  @override
  String get testHint =>
      'النص مخفي. سمّع المقطع من حفظك، وستظهر الكلمات مع تلاوتك. اضغط مطوّلًا على كلمة لتراها.';

  @override
  String get holdAyahTip =>
      'اضغط مطوّلًا على آية لتستمع إليها وحدها أو تقرأ تفسيرها.';

  @override
  String get planWay => 'طريقة الحفظ';

  @override
  String get wayWhole => 'المقطع كاملًا';

  @override
  String get wayParts => 'مقاطع ثم الكل';

  @override
  String get wayLinked => 'مقاطع مع الربط';

  @override
  String get wayAyahs => 'آية آية مع الربط';

  @override
  String get wayWholeHelp =>
      'تستمع إلى المقطع كاملًا وتردّده، ثم تسمّعه من حفظك.';

  @override
  String get wayPartsHelp =>
      'ثلاثة مقاطع: تستمع إلى كل واحد وتردّده، ثم تردّدها كلها معًا.';

  @override
  String get wayLinkedHelp =>
      'ثلاثة مقاطع: تستمع إلى كل واحد وتردّده وتربطه بما قبله، ثم تردّدها كلها معًا.';

  @override
  String get wayAyahsHelp => 'تستمع إلى كل آية وتردّدها، ثم تربطها بما قبلها.';

  @override
  String get wayFade => 'يختفي النص تدريجيًا';

  @override
  String get wayFadeParts => 'مقاطع مع إخفاء النص';

  @override
  String get wayFadeHelp =>
      'ردّد الدرس مع إخفاء النص تدريجيًا، ثم سمّعه بتلميحات أقل كل مرة.';

  @override
  String get wayFadePartsHelp =>
      'ثلاثة مقاطع: ردّد كل مقطع مع إخفاء النص تدريجيًا، ثم سمّعه بالتلميحات واربطه بما قبله.';

  @override
  String get wayForWhole => 'للدروس القصيرة';

  @override
  String get wayForParts => 'للدروس الطويلة';

  @override
  String get wayForLinked => 'إذا كنت تنسى بداية الدرس عند الوصول إلى نهايته';

  @override
  String get wayForAyahs => 'إذا كنت تفضّل الحفظ على مهل';

  @override
  String get wayForFade => 'إذا كنت تحفظ بالنظر إلى النص';

  @override
  String get wayForFadeParts =>
      'إذا كنت تحفظ بالنظر إلى النص، في الدروس الطويلة';

  @override
  String get wayTagLink => 'مع الربط';

  @override
  String get wayTagFade => 'إخفاء النص';

  @override
  String get wayTagHints => 'تلميحات أقل';

  @override
  String get wayFadeOption => 'أخفِ النص تدريجيًا';

  @override
  String get wayHintsOption => 'تلميحات أقل في كل مرة';

  @override
  String planSumLessons(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n درس',
      many: '$n درسًا',
      few: '$n دروس',
      two: 'درسين',
      one: 'درس واحد',
    );
    return '$_temp0';
  }

  @override
  String planSumDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n يوم',
      many: '$n يومًا',
      few: '$n أيام',
      two: 'يومين',
      one: 'يوم واحد',
    );
    return '$_temp0';
  }

  @override
  String planSummary(String what, String lessons, String days) {
    return 'ستحفظ $what خلال $lessons، وتُتمّ الخطة في نحو $days.';
  }

  @override
  String get mapTitle => 'خريطة حفظك';

  @override
  String get mapHelp =>
      'كل مربع يمثّل جزءًا، ويمتلئ بحسب ما حفظت منه. اضغط على جزء لترى سوره.';

  @override
  String get mapFirm => 'ثابت';

  @override
  String get mapFresh => 'حفظته حديثًا';

  @override
  String get mapWeak => 'يحتاج إلى مراجعة';

  @override
  String get mapReviewNow => 'راجعه الآن';

  @override
  String get mapNone => 'لم تحفظ منه شيئًا بعد';

  @override
  String get wayMine => 'طرقي';

  @override
  String get wayNew => 'أنشئ طريقتك';

  @override
  String get wayEditOwn => 'تعديل';

  @override
  String wayDeleteAsk(String name) {
    return 'هل تريد حذف «$name»؟ ستبقى الخطط التي أنشأتها بهذه الطريقة كما هي.';
  }

  @override
  String get wayThisPlan => 'طريقة هذه الخطة';

  @override
  String get wayTitleNew => 'طريقة جديدة';

  @override
  String get wayTitleEdit => 'تعديل الطريقة';

  @override
  String get wayName => 'اسم الطريقة';

  @override
  String wayNameDefault(int n) {
    return 'طريقتي $n';
  }

  @override
  String get wayCut => 'تقسيم المقطع';

  @override
  String get wayCutWhole => 'كاملًا';

  @override
  String get wayCutParts => 'مقاطع';

  @override
  String get wayCutAyahs => 'آيات';

  @override
  String get wayPartsCount => 'عدد المقاطع';

  @override
  String get wayAyahsAPart => 'آيات في كل مقطع';

  @override
  String get wayCutHelpWhole =>
      'تأخذ المقطع كاملًا دفعة واحدة، كما في الطريقة المعتادة.';

  @override
  String get wayCutHelpParts =>
      'مقاطع متقاربة في الطول، تنتهي عند نهاية الآية أو عند موضع وقف في الآية الطويلة.';

  @override
  String get wayCutHelpAyahs =>
      'كل مقطع آية أو بضع آيات. وإذا كان الأخير قصيرًا جدًا، يُضمّ إلى ما قبله.';

  @override
  String get wayFirst => 'قبل البدء: استمع إلى المقطع كاملًا';

  @override
  String get wayEachPart => 'لكل مقطع';

  @override
  String get wayTheLesson => 'للمقطع كاملًا';

  @override
  String get wayListen => 'استمع إلى القارئ';

  @override
  String get wayRepeat => 'ردّد والنص أمامك';

  @override
  String get wayTest => 'تدرّب على التسميع';

  @override
  String get wayLink => 'اربط كل مقطع جديد';

  @override
  String get wayLinkNone => 'دون ربط';

  @override
  String get wayLinkAll => 'بكل ما قبله';

  @override
  String get wayLinkPrevious => 'بالمقطع السابق';

  @override
  String get wayLinkRepeat => 'ردّدها معًا';

  @override
  String get wayEnd => 'في الختام: ردّد المقطع كاملًا';

  @override
  String get wayLast =>
      'تسمّع المقطع كاملًا من حفظك في آخر خطوة دائمًا، وتحصل على النجوم منها.';

  @override
  String get waySteps => 'خطوات المقطع';

  @override
  String wayExample(String lesson) {
    return 'مثال: $lesson';
  }

  @override
  String wayExamplePage(String lesson) {
    return 'مثال: صفحة كاملة، $lesson';
  }

  @override
  String get wayFirstLesson => 'كيف يسير الدرس الأول؟';

  @override
  String get wayShowSteps => 'شاهد مثالًا على الخطوات';

  @override
  String wayShort(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'الدرس قصير، سيُقسّم إلى $n مقطعًا فقط.',
      few: 'الدرس قصير، سيُقسّم إلى $n مقاطع فقط.',
      two: 'الدرس قصير، سيُقسّم إلى مقطعين فقط.',
      one: 'الدرس قصير، ستحفظه كاملًا دون تقسيم.',
    );
    return '$_temp0';
  }

  @override
  String wayStepsCount(int n) {
    return 'الخطوات: $n';
  }

  @override
  String wayMore(int n) {
    return 'و$n خطوات أخرى';
  }

  @override
  String wayShowRest(int n) {
    return 'اعرض باقي الخطوات ($n)';
  }

  @override
  String wayPartIs(int n, String ayahs) {
    return 'المقطع $n: $ayahs';
  }

  @override
  String get waySave => 'احفظها واستعملها';

  @override
  String get wayGuideTitle => 'كيف تصنع طريقتك؟';

  @override
  String get wayGuide =>
      'اختر كيف تحفظ المقطع: كاملًا، أو في مقاطع متقاربة الطول، أو آية آية. ثم حدّد لكل مقطع كم مرة تستمع إلى القارئ، وكم مرة تردّد والنص أمامك، وإن شئت، كم مرة تسمّع من حفظك. اربط كل مقطع جديد بما قبله حتى يتماسك حفظك، ثم ردّد المقطع كاملًا في النهاية.\n\nمثال: صفحة كل يوم في ثلاثة مقاطع. تستمع إلى كل مقطع 3 مرات وتردّده 10 مرات. وبعد كل مقطع جديد، تردّده مع ما قبله 5 مرات. وفي النهاية، تردّد الصفحة كلها 10 مرات، ثم تسمّعها من حفظك.\n\nتظهر خطوات المقطع مرقّمة كما ستظهر في دروسك، وتُحفظ طريقتك لتستخدمها في خططك القادمة.';

  @override
  String waySumParts(int n) {
    return '$n مقاطع';
  }

  @override
  String waySumAyahs(int n) {
    return '$n آيات لكل مقطع';
  }

  @override
  String get waySumAyah => 'آية آية';

  @override
  String waySumListen(int n) {
    return 'استماع $n';
  }

  @override
  String waySumRepeat(int n) {
    return 'ترديد $n';
  }

  @override
  String waySumTest(int n) {
    return 'تسميع $n';
  }

  @override
  String waySumLink(int n) {
    return 'ربط ×$n';
  }

  @override
  String waySumEnd(int n) {
    return 'الكل ×$n';
  }

  @override
  String waySumFirst(int n) {
    return 'الكل أولًا ×$n';
  }

  @override
  String get howWay =>
      'احفظ المقطع كاملًا، أو قسّمه إلى مقاطع تحفظها واحدًا واحدًا ثم تربطها. اختر طريقة جاهزة أو أنشئ طريقتك في «طريقة الحفظ».';

  @override
  String get wayRestore => 'استعادة الأصل';

  @override
  String wayEditReady(String name) {
    return 'عدّل «$name»';
  }

  @override
  String get planOrReady => 'أو اختر خطة جاهزة';

  @override
  String planPageDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'صفحة كل يوم · $count يوم',
      many: 'صفحة كل يوم · $count يومًا',
      few: 'صفحة كل يوم · $count أيام',
      two: 'صفحة كل يوم · يومان',
      one: 'صفحة كل يوم · يوم واحد',
    );
    return '$_temp0';
  }

  @override
  String get planReviewDays => 'أيام المراجعة';

  @override
  String get planReviewDaysHelp =>
      'في هذه الأيام تراجع دون حفظ جديد. تراجع ما حفظته بالتناوب، يومًا بعد يوم، بقدر ما تحدّده لليوم.';

  @override
  String get planReviewNone => 'بلا أيام للمراجعة فقط';

  @override
  String get planReviewMost => 'الحد الأقصى للمراجعة يوميًا';

  @override
  String get reviewUnitPage => 'صفحات';

  @override
  String get reviewUnitHizb => 'أحزاب';

  @override
  String get reviewUnitJuz => 'أجزاء';

  @override
  String reviewPages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count صفحة',
      many: '$count صفحة',
      few: '$count صفحات',
      two: 'صفحتان',
      one: 'صفحة',
    );
    return '$_temp0';
  }

  @override
  String reviewHizbs(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count حزب',
      many: '$count حزبًا',
      few: '$count أحزاب',
      two: 'حزبان',
      one: 'حزب',
    );
    return '$_temp0';
  }

  @override
  String reviewJuzs(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count جزء',
      many: '$count جزءًا',
      few: '$count أجزاء',
      two: 'جزآن',
      one: 'جزء',
    );
    return '$_temp0';
  }

  @override
  String planReviewSummary(String days, String most) {
    return '$days · حتى $most';
  }

  @override
  String get reviewDayTitle => 'يوم مراجعة';

  @override
  String reviewDayAll(String what) {
    return 'اليوم للمراجعة فقط، دون حفظ جديد. راجع كل ما حفظته ($what).';
  }

  @override
  String reviewDayShare(String what) {
    return 'اليوم للمراجعة فقط، دون حفظ جديد. راجع $what مما حفظته، واترك الباقي لأيام المراجعة القادمة.';
  }

  @override
  String get reviewDayDone => 'أكملت مراجعة اليوم.';

  @override
  String get reviewedToday => 'راجعتَه اليوم';

  @override
  String adhkarCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ذكر',
      many: '$count ذكرًا',
      few: '$count أذكار',
      two: 'ذكران',
      one: 'ذكر واحد',
    );
    return '$_temp0';
  }

  @override
  String adhkarSaid(int done, int all) {
    return 'قلت $done من $all';
  }

  @override
  String get adhkarAllSaid => 'أتممت الأذكار، تقبّل الله منك.';

  @override
  String get adhkarAgain => 'ابدأ من جديد';

  @override
  String get adhkarTap => 'المس الذكر كلما قلته ليُحتسب.';

  @override
  String adhkarTimes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count مرة',
      many: '$count مرة',
      few: '$count مرات',
      two: 'مرتان',
      one: 'مرة واحدة',
    );
    return '$_temp0';
  }

  @override
  String get adhkarCredit =>
      'نصوص الأذكار من كتب الحديث المذكورة معها، والآيات برواية ورش. وما لم يرد في الصحيحين، فقد صحّحه الألباني أو حسّنه، أو ذُكر حكمه في موسوعة الأحاديث النبوية.';

  @override
  String get adhkarHadith => 'نصّ الحديث';

  @override
  String get pageAbout => 'عن هذه الصفحة';

  @override
  String get learnArabic => 'النصوص في هذا القسم بالعربية.';

  @override
  String get learnAyah => 'من الآية';

  @override
  String get learnOpenAyah => 'افتحها في المصحف';

  @override
  String get learnMore => 'اقرأ المزيد';

  @override
  String get learnLess => 'عرض أقل';

  @override
  String get wordsNote =>
      'نصّ الآيات وعددها ومعاني الكلمات هنا بحسب رواية حفص عن عاصم. وقد تختلف بعض الكلمات ومعانيها في رواية ورش.';

  @override
  String get wordsCredit =>
      'معاني الكلمات: مركز تفسير للدراسات القرآنية (tafsir.net). نصّ الآيات: tanzil.net.';

  @override
  String wordsAyah(int n) {
    return 'الآية $n (بحسب عدّ حفص)';
  }

  @override
  String get wordsAll => 'كل كلمات الآية';

  @override
  String get wordsFewer => 'إخفاء الكلمات المعروفة';

  @override
  String get asbabNote =>
      'ما رُوي في أسباب نزول الآيات، مع تخريجه. المصدر: مركز تفسير للدراسات القرآنية. والآيات بين القوسين كما وردت في الكتاب برواية حفص.';

  @override
  String asbabCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count موضع',
      many: '$count موضعًا',
      few: '$count مواضع',
      two: 'موضعان',
      one: 'موضع واحد',
    );
    return '$_temp0';
  }

  @override
  String get tajweedNote =>
      'كتب منشورة في أحكام رواية ورش، لكنها لا تغني عن معلّم متقن.';

  @override
  String bookDownload(String mb) {
    return 'تنزيل الكتاب ($mb م.ب)';
  }

  @override
  String get bookOnce => 'نزّله مرة واحدة، واقرأه بعدها دون إنترنت.';

  @override
  String get bookFailed =>
      'لم نتمكن من تنزيل الكتاب. تحقّق من اتصالك بالإنترنت وحاول مجددًا.';

  @override
  String bookPages(int n) {
    return 'عدد الصفحات: $n';
  }

  @override
  String get bookGoTo => 'انتقل إلى صفحة';

  @override
  String get bookPageNumber => 'أدخل رقم الصفحة';

  @override
  String bookPage(int n, int all) {
    return 'صفحة $n من $all';
  }

  @override
  String get bookNext => 'الصفحة التالية';

  @override
  String get bookBefore => 'الصفحة السابقة';

  @override
  String get bookUnreadable => 'لم نتمكن من فتح الكتاب.';

  @override
  String get learnAzraq => 'من طريق الأزرق';

  @override
  String get mutunAll => 'متون عامة في التجويد، لا تختصّ برواية ورش';

  @override
  String mutunVerses(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count بيت',
      many: '$count بيتًا',
      few: '$count أبيات',
      two: 'بيتان',
      one: 'بيت واحد',
    );
    return '$_temp0';
  }

  @override
  String get mutunChapter => 'الباب';

  @override
  String get mutunHide => 'إخفاء الشطر الثاني';

  @override
  String get mutunHideHelp => 'للمساعدة على الحفظ، المس البيت لإظهاره.';

  @override
  String mutunNext(String title) {
    return 'الباب التالي: $title';
  }

  @override
  String get mutunCredit =>
      'نصّا الجزرية والتحفة منقولان كما هما من نسختين مضبوطتين على ketabonline.com. إن وجدت خطأ، فأخبرنا.';

  @override
  String get hadithExplain => 'شرح الحديث';

  @override
  String get hadithLessons => 'فوائد الحديث';

  @override
  String get hadithNext => 'الحديث التالي';

  @override
  String get hadithChoose => 'اختر بابًا';

  @override
  String hadithCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count حديث',
      many: '$count حديثًا',
      few: '$count أحاديث',
      two: 'حديثان',
      one: 'حديث واحد',
    );
    return '$_temp0';
  }

  @override
  String get hadithCredit =>
      'المصدر: موسوعة الأحاديث النبوية (HadeethEnc.com). النصوص منقولة كما هي.';

  @override
  String get homeMemorizeTile => 'الحفظ';

  @override
  String get homeReviewTile => 'المراجعة';

  @override
  String get revTitle => 'المراجعة';

  @override
  String revLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count مقطع للمراجعة اليوم',
      many: '$count مقطعًا للمراجعة اليوم',
      few: '$count مقاطع للمراجعة اليوم',
      two: 'مقطعان للمراجعة اليوم',
      one: 'مقطع واحد للمراجعة اليوم',
    );
    return '$_temp0';
  }

  @override
  String get revAllDone => 'أكملت مراجعة اليوم';

  @override
  String get todayStartReview => 'ابدأ المراجعة';

  @override
  String get todayGoOnReview => 'تابع المراجعة';

  @override
  String get todayReviewDone => 'أحسنت، أكملت مراجعة اليوم';

  @override
  String todayNextThing(String what) {
    return 'التالي: $what';
  }

  @override
  String todayNextReview(String day) {
    return 'المراجعة القادمة: $day';
  }

  @override
  String get todayTomorrow => 'غدًا';

  @override
  String get revNotYet => 'لم تراجعه بعد';

  @override
  String get revStartHelp => 'أضف ما تحفظه وراجعه.';

  @override
  String get revToday => 'مراجعة اليوم';

  @override
  String get revNear => 'الماضي القريب';

  @override
  String get revNearNone => 'لا مراجعة منه اليوم';

  @override
  String get revFar => 'الماضي البعيد';

  @override
  String revFarHelp(String what, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days يوم',
      many: '$days يومًا',
      few: '$days أيام',
      two: 'يومين',
      one: 'يوم',
    );
    return '$what كل يوم · تتم مراجعة محفوظك كله في نحو $_temp0';
  }

  @override
  String get revFarDone => 'أكملت حصة اليوم من الماضي البعيد';

  @override
  String get revFarMore => 'يمكنك مراجعة الحصة التالية أيضًا';

  @override
  String get revFarNone => 'ينتقل ما حفظته إلى الماضي البعيد بعد 30 يومًا.';

  @override
  String get revWeak => 'للتثبيت: تراجعه كل يوم حتى تسمّعه دون نظر';

  @override
  String get revRecite => 'سمّع';

  @override
  String get revSelf => 'راجعته بنفسي';

  @override
  String get revSelfDone => 'تمّ تسجيل المراجعة';

  @override
  String revSelfAsk(String name) {
    return 'هل راجعت $name بنفسك؟';
  }

  @override
  String get revSelfYes => 'نعم، راجعته';

  @override
  String get revUndo => 'استرجاع';

  @override
  String get revMine => 'محفوظك';

  @override
  String get revMineHelp => 'ما حفظته في خططك، وما تضيفه هنا من حفظك السابق';

  @override
  String revMineAmount(String juz) {
    return 'نحو $juz من 30 جزءًا';
  }

  @override
  String get revMineEmpty => 'لم تضف شيئًا بعد';

  @override
  String get revMineAdd => 'أضف ما تحفظه';

  @override
  String revMineFromPlans(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'من خططك: $count آية',
      many: 'من خططك: $count آية',
      few: 'من خططك: $count آيات',
      two: 'من خططك: آيتان',
      one: 'من خططك: آية واحدة',
    );
    return '$_temp0';
  }

  @override
  String get revMineRecent => 'حفظته حديثًا';

  @override
  String get revMineLong => 'حفظته منذ مدة';

  @override
  String get revRemove => 'إزالة';

  @override
  String get revAddTitle => 'ماذا تحفظ؟';

  @override
  String get revAddWhole => 'القرآن كله';

  @override
  String get revAddJuzs => 'أجزاء';

  @override
  String get revAddHizbs => 'أحزاب';

  @override
  String get revAddSurahs => 'سور';

  @override
  String get revAddWhen => 'متى حفظته؟';

  @override
  String get revAddLongHelp => 'يُضاف مباشرة إلى الماضي البعيد';

  @override
  String get revAddRecentHelp =>
      'إذا حفظته خلال آخر 30 يومًا، تراجعه في الماضي القريب أولًا.';

  @override
  String get revAddButton => 'أضف';

  @override
  String get revAmount => 'كم تراجع يوميًا؟';

  @override
  String get revAmountHelp =>
      'من الماضي البعيد، وتبدأ كل حصة من حيث انتهت السابقة.';

  @override
  String get revQuarter => 'ربع حزب';

  @override
  String get revHalf => 'نصف حزب';

  @override
  String get revCustom => 'مخصص';

  @override
  String get revCustomTitle => 'مقدار مخصص';

  @override
  String get revCustomCount => 'العدد';

  @override
  String get revDays => 'أيام المراجعة';

  @override
  String get revDaysHelp =>
      'اختر أيام المراجعة. في بقية الأيام، لا يُطلب منك شيء، وما يحين وقت مراجعته ينتظر يوم المراجعة التالي.';

  @override
  String get revHowTitle => 'كيف تراجع؟';

  @override
  String get revHowMine =>
      'أضف ما تحفظه: القرآن كله، أو أجزاء، أو أحزابًا، أو سورًا. وما تحفظه في خططك يُضاف تلقائيًا.';

  @override
  String get revHowNear =>
      'ما حفظته في آخر 30 يومًا تراجعه بعد يوم، ثم بعد 3 و7 و14 و30 يومًا. وإذا نظرت إلى بعض الكلمات، تراجعه قبل الموعد.';

  @override
  String get revHowFar =>
      'تراجع بقية محفوظك بالتناوب، حصة كل يوم مراجعة بالمقدار الذي تختاره. تبدأ كل حصة من حيث انتهت السابقة، حتى تراجع محفوظك كله، ثم تبدأ من جديد.';

  @override
  String get revHowRecite =>
      'اضغط «سمّع» وسمّع من حفظك والكلمات مخفية. يتابعك تلقين، وكل كلمة تنظر إليها تُنقص نجمة.';

  @override
  String get revHowSelf =>
      'إذا راجعت مع شيخك أو في صلاتك، فاختر «راجعته بنفسي».';

  @override
  String get revHowWeak =>
      'ما نظرت إليه من الماضي البعيد تعود لمراجعته في اليوم التالي، حتى تسمّعه دون نظر.';

  @override
  String get revDayNote => 'اليوم ليس من أيام الحفظ، فلا درس جديد.';

  @override
  String get revFrom => 'من';

  @override
  String get revTo => 'إلى';

  @override
  String get revWeakTitle => 'للتثبيت';

  @override
  String revJuzs(int a, int b) {
    return 'الأجزاء $a–$b';
  }

  @override
  String revHizbs(int a, int b) {
    return 'الأحزاب $a–$b';
  }

  @override
  String get revAddPages => 'صفحات';

  @override
  String revPerDay(String what) {
    return '$what كل يوم';
  }

  @override
  String get revSetup => 'إعداد المراجعة';

  @override
  String get revMushaf => 'تراجع من';

  @override
  String get revSetupSave => 'حفظ';

  @override
  String get revNothingToday => 'لا شيء للمراجعة اليوم';

  @override
  String get revDaysNone => 'بلا أيام مراجعة';

  @override
  String get revDaysNoneHelp =>
      'لم تختر أي يوم للمراجعة، لذا لن يعود إليك شيء من محفوظك للمراجعة.';

  @override
  String get revRestToday => 'اليوم ليس من أيام مراجعتك';

  @override
  String get memDays => 'أيام الحفظ';

  @override
  String get memDaysAll => 'كل يوم';

  @override
  String get memDaysNone => 'لم تحدد أيامًا للحفظ، فلا درس جديد.';

  @override
  String get memDaysHelp =>
      'أيام الحفظ لكل خططك. يصلك درس جديد في هذه الأيام فقط، وللمراجعة أيامها الخاصة في صفحة المراجعة.';

  @override
  String get navContact => 'راسلنا';

  @override
  String get tourNext => 'التالي';

  @override
  String get tourBack => 'السابق';

  @override
  String get tourSkip => 'تخطَّ';

  @override
  String get tourDone => 'تم';

  @override
  String tourCount(int n, int all) {
    return '$n من $all';
  }

  @override
  String get tourShow => 'ابدأ جولة الصفحة';

  @override
  String get tourSection => 'التعريف بالتطبيق';

  @override
  String get tourAgain => 'جولة في التطبيق';

  @override
  String get tourAgainHelp => 'أعد عرض جولة كل صفحة عند فتحها.';

  @override
  String get tourHomeQuran => 'اتلُ والمصحف أمامك';

  @override
  String get tourHomeQuranText =>
      'اضغط «تابع» ثم الميكروفون، واتلُ. يتابعك تلقين كلمة بكلمة.';

  @override
  String get tourHomeQuick => 'الفهرس والبحث';

  @override
  String get tourHomeQuickText =>
      'تصفّح السور وابحث عن الآيات، واحفظ علاماتك المرجعية للعودة إلى مواضعك بسهولة.';

  @override
  String get tourHomeWird => 'يومك';

  @override
  String get tourHomeWirdText =>
      'حدّد مقدار وردك اليومي، وتابع تقدّمك في إحصائياتك، وحصّن نفسك بالأذكار.';

  @override
  String get tourHomeMemorize => 'الحفظ والمراجعة';

  @override
  String get tourHomeMemorizeText =>
      'احفظ وراجع يوميًا، واختبر حفظك، واكتشف الآيات المتشابهة، وتابع أخطاءك وتقدّمك.';

  @override
  String get tourHomeLearn => 'تعلّم وافهم';

  @override
  String get tourHomeLearnText =>
      'اكتشف أدوات ومصادر تساعدك على فهم القرآن الكريم والتعمّق في معانيه.';

  @override
  String get tourHomeBell => 'الإشعارات';

  @override
  String get tourHomeBellText => 'هنا تصلك إشعارات التطبيق.';

  @override
  String get tourQuranMic => 'اضغط واتلُ';

  @override
  String get tourQuranMicText =>
      'اضغط واتلُ من أي موضع. سيجد تلقين مكانك ويتابعك.';

  @override
  String get tourQuranPage => 'الصفحة';

  @override
  String get tourQuranPageText =>
      'اسحب لتقلّب الصفحات، واضغط مطوّلًا على آية لعرض خياراتها، أو المس الصفحة مرة لعرضها بملء الشاشة.';

  @override
  String get tourQuranSwipe => 'تقليب الصفحات';

  @override
  String get tourQuranSwipeText => 'اسحب لتقلّب الصفحات.';

  @override
  String get tourQuranScrollText => 'مرّر لتقلّب الصفحات.';

  @override
  String get tourQuranFull => 'ملء الشاشة';

  @override
  String get tourQuranFullText =>
      'المس الصفحة مرة لعرضها بملء الشاشة، ومرة أخرى لتعود.';

  @override
  String get tourQuranHold => 'خيارات الآية';

  @override
  String get tourQuranHoldText => 'اضغط مطوّلًا على آية لعرض خياراتها.';

  @override
  String get tourQuranOptions => 'خيارات التلاوة';

  @override
  String get tourQuranOptionsText =>
      '«إخفاء» لتتلو من حفظك، و«إطار الآية» يضع إطارًا حول آيتك، و«الأخطاء» لكشف الأخطاء.';

  @override
  String get tourQuranTools => 'أدوات الصفحة';

  @override
  String get tourQuranToolsText =>
      'غيّر مظهر الصفحة، وأضف علامات مرجعية، وابحث.';

  @override
  String get tourQuranSurah => 'التعريف بالسورة';

  @override
  String get tourQuranSurahText =>
      'اضغط على اسم السورة لتعرف أسماءها ومقصدها وفضائلها.';

  @override
  String get tourLessonSteps => 'خطوات الدرس';

  @override
  String get tourLessonStepsText =>
      'استمع، ثم ردّد، ثم سمّع من حفظك. الخطوة الخضراء هي خطوتك الحالية.';

  @override
  String get tourLessonMic => 'ابدأ من هنا';

  @override
  String get tourLessonMicText => '▶ للاستماع، والميكروفون للترديد والتسميع.';

  @override
  String get tourLessonPage => 'الآيات';

  @override
  String get tourLessonPageText =>
      'اضغط مطوّلًا على آية لتسمعها أو تقرأ تفسيرها.';

  @override
  String get tourReviewReciteWhat => 'سمّع من حفظك';

  @override
  String get tourReviewReciteWhatText => 'النص مخفي، وتظهر كل كلمة حين تقولها.';

  @override
  String get tourReviewReciteMicText => 'اضغط الميكروفون وسمّع من حفظك.';

  @override
  String get tourReviewRecitePeek => 'إن نسيت';

  @override
  String get tourReviewRecitePeekText =>
      'اضغط مطوّلًا على الكلمة لتظهر، لكنك ستفقد نجمة.';

  @override
  String get tourReviewSetup => 'محفوظك وإعدادات المراجعة';

  @override
  String get tourReviewStartText =>
      'أضف ما حفظته، وحدّد مقدار المراجعة اليومي، ثم اضغط «حفظ».';

  @override
  String get tourReviewTodayText => 'اضغط «ابدأ المراجعة» وسمّع من حفظك.';

  @override
  String get tourReviewTodayLaterText =>
      'هنا تجد مراجعة كل يوم. اضغط «ابدأ المراجعة» عندما يحين موعدها.';

  @override
  String get tourReviewNearText => 'راجع ما حفظته حديثًا حتى يثبت.';

  @override
  String get tourReviewFarText =>
      'راجع كل يوم جزءًا مما حفظته سابقًا، حتى تراجعه كله.';

  @override
  String get tourReviewItem => 'سمّع أو سجّل مراجعتك';

  @override
  String get tourReviewItemText =>
      'اضغط «سمّع» هنا، أو «راجعته بنفسي» إن راجعته من قبل، مع شيخك مثلًا.';

  @override
  String get tourReviewSetupText =>
      'اضغط لتعديل محفوظك ومقدار المراجعة اليومي.';

  @override
  String get tourPlansReadyText => 'اضغط على خطة لتبدأ بها.';

  @override
  String get tourPlansNewText => 'أو أنشئ خطتك بنفسك.';

  @override
  String get tourPlansTodayText => 'اضغط «ابدأ الدرس».';

  @override
  String get tourPlansPlan => 'خطتك';

  @override
  String get tourPlansPlanText =>
      'هنا ترى تقدّمك ودرسك التالي. اضغط ⋮ لتعديل الخطة أو حذفها.';

  @override
  String get tourPlansDaysText => 'الأيام التي يُضاف فيها درس جديد.';

  @override
  String get tourChSuggestText => 'اقتراح لما يمكنك البدء به الآن.';

  @override
  String get tourChRangeText => 'اضغط لتحديد ما حفظته.';

  @override
  String get tourChGamesText => 'اضغط على تحدٍّ لتبدأه.';

  @override
  String get tourChWeakText => 'سمّع الآيات التي تعثّرت فيها حتى تثبت.';

  @override
  String get tourChpWords => 'الكلمات مخفية';

  @override
  String get tourChpWordsText =>
      'تظهر الكلمات مع تلاوتك. إن نسيت كلمة، اضغط عليها مطوّلًا لتظهر.';

  @override
  String get tourChpMicText =>
      'اضغط على الميكروفون وسمّع من حفظك، ثم اضغط «إنهاء» لترى نتيجتك.';

  @override
  String get tourChrAsk => 'السؤال';

  @override
  String get tourChrMicText => 'اضغط على الميكروفون وأجب بالتلاوة.';

  @override
  String get tourNpWayText =>
      'اختر كيف تحفظ كل درس. إن لم تعرف، فاختر «المقطع كاملًا».';

  @override
  String get tourNpGoText => 'اضغط هنا لتبدأ درسك الأول.';

  @override
  String get tourWirdPickText => 'يُحتسب وردك تلقائيًا أثناء التلاوة.';

  @override
  String get tourWirdToday => 'ورد اليوم';

  @override
  String get tourWirdTodayText =>
      'تقدّمك اليوم. قرأت وردك دون الميكروفون؟ اضغط «لقد أتممت وردي».';

  @override
  String get tourWirdGoalText => 'غيّر مقدار وردك متى شئت.';

  @override
  String get tourWirdRemindText => 'في الوقت الذي تختاره.';

  @override
  String get tourFindMic => 'ابحث بتلاوتك';

  @override
  String get tourFindMicText =>
      'اضغط على الميكروفون واتلُ ما تتذكّره من الآية.';

  @override
  String get tourSearchType => 'اكتب ما تبحث عنه';

  @override
  String get tourSearchTypeText => 'اسم سورة أو رقم صفحة أو كلمات من آية.';

  @override
  String get tourMutSurahText => 'اختر سورة لتتعرّف على متشابهاتها.';

  @override
  String get tourMutCard => 'الآية ومتشابهاتها';

  @override
  String get tourMutCardText =>
      'الكلمات المختلفة مميّزة. اضغط على أي آية لفتحها.';

  @override
  String get tourMutReviewText => 'يخفي المتشابهات لتتذكّرها بنفسك.';

  @override
  String get tourAdhkar => 'عدّ الأذكار';

  @override
  String get tourAdhkarText => 'اضغط على الذكر كلما قلته ليُحسب لك.';

  @override
  String get tourChFlash => 'احفظها قبل أن تختفي';

  @override
  String get tourChFlashText =>
      'احفظها، ثم سمّعها بعد أن تختفي. لن يبدأ العدّ حتى تغلق هذه النافذة.';

  @override
  String get tourChPageStartsText => 'اتلُ بداية الصفحة المطلوبة من حفظك.';

  @override
  String get tourChNextText => 'اتلُ الآية التي بعد هذه.';

  @override
  String get tourChSimilarText =>
      'اتلُ الآية التي بعد هذه، وانتبه ألّا تخلط بينها وبين متشابهاتها.';

  @override
  String get tourChWhere => 'اقرأ الآية';

  @override
  String get tourChWhereText => 'اقرأها، ثم اختر أين تقع.';

  @override
  String get tourChPick => 'اختر الإجابة';

  @override
  String get tourChPickText => 'اضغط على إجابتك، ثم «التالي».';

  @override
  String get tourChFinish => 'الآية بلا خاتمتها';

  @override
  String get tourChFinishText => 'تذكّر كيف تُختم هذه الآية.';

  @override
  String get tourChFinishPickText => 'اختر الخاتمة الصحيحة، ثم اضغط «التالي».';

  @override
  String get tourHomeBar => 'حسابك والإعدادات';

  @override
  String get tourHomeBarText =>
      'هنا تجد حسابك وإعداداتك، ويمكنك مراسلتنا أيضًا.';

  @override
  String get tourPlansRemindText => 'في الوقت الذي تختاره.';

  @override
  String get tourBadges => 'أوسمتك ومستواك';

  @override
  String get tourBadgesText => 'ما تحصّلت عليه بدروسك وتحدّياتك.';

  @override
  String get tourChRecordsText => 'نتائجك في التحدّيات.';

  @override
  String get tourNpMushafText => 'المصحف الذي تحفظ منه.';

  @override
  String get tourNpWhatText => 'اختر ما تريد حفظه.';

  @override
  String get tourNpPaceText =>
      'حدّد عدد الآيات أو الصفحات يوميًا، أو اختر موعدًا لإتمام الحفظ.';

  @override
  String get tourNpDaysText => 'لن يأتيك درس جديد إلا في هذه الأيام.';

  @override
  String get tourNpReadyText => 'أو ابدأ بخطة جاهزة بضغطة واحدة.';

  @override
  String get memoAlsoReview => 'تعديل حفظك في صفحة المراجعة أيضًا؟';

  @override
  String get memoAlsoReviewText =>
      'هل تريد تعديل محفوظك في صفحة المراجعة أيضًا؟';

  @override
  String get memoAlsoChallenges => 'تعديل حفظك في صفحة التحدّيات أيضًا؟';

  @override
  String get memoAlsoChallengesText =>
      'هل تريد تعديل محفوظك في صفحة التحدّيات أيضًا؟';

  @override
  String get memoDontAsk => 'لا تسألني مرة أخرى';

  @override
  String get memoYes => 'نعم';

  @override
  String get memoNo => 'لا';

  @override
  String get memoPickHelp =>
      'اختر ما تحفظه، حتى لو كانت سورًا متفرّقة، ثم اضغط «أضف».';

  @override
  String get memoHadFaded => 'الأجزاء الباهتة موجودة في محفوظك من قبل';

  @override
  String get memoHadAll => 'هذا موجود في محفوظك من قبل';

  @override
  String get chNoMistakesYet =>
      'لا يكشف تلقين الأخطاء بعد، فهو يتابع تلاوتك فقط.';

  @override
  String chRoundDetailsVoice(int right, int total) {
    return 'تلوت $right من $total';
  }
}
