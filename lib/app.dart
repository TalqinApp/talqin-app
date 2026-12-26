// The app: its screens (each one alone, for a phone), its languages (Arabic first, English, more to come), its
// light and dark looks, and the basmala loader over everything until the Mushaf text is ready.
import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:go_router/go_router.dart';

import 'data/books.dart';
import 'data/mushafs.dart' show imageMushafs;
import 'data/library.dart';
import 'data/settings.dart';
import 'l10n/app_localizations.dart';
import 'services.dart';
import 'ui/update_sheet.dart';
import 'ui/desk_keys.dart';
import 'ui/frame.dart';
import 'ui/rotation.dart' show AppTurned, turnedInBrowser;
import 'ui/screens/about_screen.dart';
import 'ui/screens/reciter_download_screen.dart';
import 'ui/screens/achievements_screen.dart';
import 'ui/screens/account_screen.dart';
import 'ui/screens/contact_screen.dart';
import 'ui/screens/find_screen.dart';
import 'ui/screens/home_screen.dart';
import 'ui/screens/licenses_screen.dart';
import 'data/challenges.dart' show Game;
import 'ui/challenge_ui.dart' show GameSetup;
import 'ui/screens/challenge_passage_screen.dart';
import 'ui/screens/challenge_round_screen.dart';
import 'ui/screens/challenges_screen.dart';
import 'ui/screens/mistakes_screen.dart';
import 'ui/screens/mutashabihat_screen.dart';
import 'ui/screens/adhkar_group_screen.dart';
import 'ui/screens/adhkar_screen.dart';
import 'ui/screens/asbab_screen.dart';
import 'ui/surah_info.dart' show SurahInfoScreen;
import 'ui/screens/tafsir_screen.dart';
import 'ui/screens/book_screen.dart';
import 'ui/screens/hadith_page_screen.dart';
import 'ui/screens/hadith_screen.dart';
import 'ui/screens/mutun_screen.dart';
import 'ui/screens/poem_screen.dart';
import 'ui/screens/tajweed_screen.dart';
import 'ui/screens/words_screen.dart';
import 'ui/screens/lesson_screen.dart';
import 'ui/screens/new_plan_screen.dart';
import 'ui/screens/notifications_screen.dart';
import 'ui/screens/plans_screen.dart';
import 'ui/screens/quran_screen.dart';
import 'ui/screens/review_screen.dart';
import 'ui/screens/settings_screen.dart';
import 'ui/screens/stats_screen.dart';
import 'ui/screens/support_screen.dart';
import 'ui/screens/welcome_screen.dart';
import 'ui/screens/wird_screen.dart';
import 'ui/theme.dart';
import 'ui/widgets/alert.dart';
import 'ui/widgets/basmala_loader.dart';
import 'ui/widgets/common.dart';
import 'ui/widgets/screen_on.dart';

Mode _mode(String? s) => Mode.values.asNameMap()[s] ?? Mode.follow;

/// A screen coming in: it slides a little and fades in (and the one below fades back).
CustomTransitionPage<void> _page(GoRouterState state, Widget child, {Room room = Room.column}) =>
    CustomTransitionPage<void>(
      key: state.pageKey,
      child: Frame(room: room, child: child is HomeScreen ? child : _Loaded(child: child)),
      transitionDuration: const Duration(milliseconds: 340),
      reverseTransitionDuration: const Duration(milliseconds: 260),
      transitionsBuilder: (context, a, b, child) {
        final rtl = Directionality.of(context) == TextDirection.rtl;
        final curve = CurvedAnimation(parent: a, curve: Curves.easeOutCubic, reverseCurve: Curves.easeInCubic);
        return FadeTransition(
          opacity: curve,
          child: SlideTransition(
            position: Tween(begin: Offset(rtl ? -0.06 : 0.06, 0), end: Offset.zero).animate(curve),
            child: FadeTransition(opacity: Tween(begin: 1.0, end: 0.6).animate(b), child: child),
          ),
        );
      },
    );

/// A page opened before the Mushaf text is read (a browser's page loaded again on it, an address opened): nothing until
/// then (the basmala loader covers it), and the way to try again if it could not be had. The home page does this
/// itself.
class _Loaded extends StatelessWidget {
  final Widget child;
  const _Loaded({required this.child});

  @override
  Widget build(BuildContext context) {
    final library = TalqinScope.of(context).library;
    return ListenableBuilder(
      listenable: library,
      builder: (context, _) => library.index != null
          ? child
          : Backdrop(
              child: Scaffold(
                backgroundColor: Colors.transparent,
                body: SafeArea(child: library.state == LibraryState.failed ? const SetupFailed() : const SizedBox.shrink()),
              ),
            ),
    );
  }
}

var _visits = 0;
var _opened = false; // the app's first page chosen (the Quran page again, if the app was left on it)

/// Pages and lists drag with a mouse or a trackpad too (in a browser), not only with a finger.
class _DragAll extends MaterialScrollBehavior {
  const _DragAll();

  @override
  Set<PointerDeviceKind> get dragDevices => PointerDeviceKind.values.toSet();
}

/// The Quran page at [word]'s page (its surah's title in view when the surah starts lower on it); [mark]: that ayah
/// was asked for (a bookmark, an ayah found by reciting), boxed and brought into view; [to]: its last word, the words
/// boxed exactly (similar ayahs, counted another way than the Mushaf read may count them).
/// The Quran page's address: from [word], or found from the recitation ([auto]), or with the recitation going on
/// ([live]). Every visit gets its own address, so picking the place the page already has (after the marker moved away
/// from it) starts there afresh too.
String quranAddress({int? word, bool mark = false, int? to, bool auto = false, bool live = false}) =>
    Uri(path: '/quran', queryParameters: {
      if (word != null) 'word': '$word',
      if (mark) 'mark': '1',
      if (mark && to != null) 'to': '$to',
      if (auto) 'auto': '1',
      if (live) 'live': '1',
      'visit': '${++_visits}',
    }).toString();

/// An account is asked for (signed out, where signing in works), unless the reader chose to go on without one.
bool needsAccount(Services s) => s.account.available && s.account.known && !s.account.signedIn && !s.settings.guestOk;

final router = GoRouter(
  observers: [screenRoutes], // the Quran page and a lesson keep the screen on while shown (ScreenOn)
  onException: (_, _, router) => router.go('/'), // an address the app does not have (an old link): the home page
  redirect: (context, state) {
    final at = state.matchedLocation;
    if (autoStart.isNotEmpty) return at == '/' ? quranAddress() : null; // phone tests: straight to the Quran page
    final s = TalqinScope.of(context);
    // the first time: the welcome steps before anything else; signed out later: the account step alone
    if (!s.settings.setupDone) return at == '/welcome' ? null : '/welcome';
    if (needsAccount(s)) return at == '/welcome' ? null : '/welcome?only=account';
    // left on the Quran page last time: it opens there again, over the dashboard (a phone; a browser keeps its address)
    if (!_opened) {
      _opened = true;
      if (at == '/' && !kIsWeb && s.settings.reopenQuran && !s.reminders.openedByReminder) return quranAddress();
    }
    // signed in: the account step's own next step (about them) before the dashboard, which it goes to itself
    return at == '/welcome' && state.uri.queryParameters['only'] != 'account' ? '/' : null;
  },
  routes: [
    GoRoute(
        path: '/welcome',
        pageBuilder: (_, s) => _page(
            s, WelcomeScreen(key: ValueKey(s.uri.toString()), signInOnly: s.uri.queryParameters['only'] == 'account'))),
    // the app opens on the dashboard; the Quran page and the rest open over it
    GoRoute(
      path: '/',
      pageBuilder: (_, s) => _page(s, const HomeScreen()),
      routes: [
        GoRoute(
          path: 'quran',
          pageBuilder: (_, s) => _page(
            s,
            ScreenOn(
              child: ReopenHere(
                child: QuranScreen(
                  key: ValueKey(s.uri.toString()), // another place is another screen (the page's own key is the pattern)
                  start: int.tryParse(s.uri.queryParameters['word'] ?? ''),
                  mark: s.uri.queryParameters['mark'] == '1',
                  markTo: int.tryParse(s.uri.queryParameters['to'] ?? ''),
                  auto: s.uri.queryParameters['auto'] == '1',
                  live: s.uri.queryParameters['live'] == '1',
                ),
              ),
            ),
            room: Room.pages,
          ),
        ),
        GoRoute(
            path: 'start/:mode',
            pageBuilder: (_, s) =>
                _page(s, FindScreen(key: ValueKey(s.uri.toString()), mode: _mode(s.pathParameters['mode'])))),
        GoRoute(path: 'find', pageBuilder: (_, s) => _page(s, FindScreen(pick: s.uri.queryParameters['pick'] == '1'))),
        GoRoute(path: 'account', pageBuilder: (_, s) => _page(s, const AccountScreen())),
        GoRoute(path: 'stats', pageBuilder: (_, s) => _page(s, const StatsScreen())),
        GoRoute(
            path: 'wird',
            pageBuilder: (_, s) => _page(s, WirdScreen(toReminder: s.uri.queryParameters['remind'] == '1'))),
        GoRoute(path: 'achievements', pageBuilder: (_, s) => _page(s, const AchievementsScreen())),
        GoRoute(path: 'support', pageBuilder: (_, s) => _page(s, const SupportScreen())),
        GoRoute(path: 'notifications', pageBuilder: (_, s) => _page(s, const NotificationsScreen())),
        GoRoute(path: 'mistakes', pageBuilder: (_, s) => _page(s, const MistakesScreen())),
        // تحدّيات الحفظ: the games' page, and a game played (?g=game&l=level&n=questions&r=stretches; the screen kept on)
        GoRoute(
          path: 'challenges',
          pageBuilder: (_, s) => _page(s, const ChallengesScreen()),
          routes: [
            GoRoute(
              path: 'play',
              pageBuilder: (_, s) {
                final setup = GameSetup.parse(s.uri.queryParameters);
                final key = ValueKey(s.uri.toString());
                final Widget screen = setup == null
                    ? const ChallengesScreen()
                    : switch (setup.game) {
                        Game.hidden || Game.flash => PassageScreen(key: key, setup: setup),
                        Game.whereIs => WhereScreen(key: key, setup: setup),
                        Game.finishAyah => FinishScreen(key: key, setup: setup),
                        _ => RoundScreen(key: key, setup: setup),
                      };
                return _page(s, ScreenOn(child: screen), room: screen is PassageScreen ? Room.pages : Room.column);
              },
            ),
          ],
        ),
        // the adhkar (the screen kept on while they are said), and the learn part
        GoRoute(
          path: 'adhkar',
          pageBuilder: (_, s) => _page(s, const AdhkarScreen()),
          routes: [
            GoRoute(
                path: ':id',
                pageBuilder: (_, s) => _page(s, ScreenOn(child: AdhkarGroupScreen(key: ValueKey(s.uri.path), id: s.pathParameters['id']!)))),
          ],
        ),
        GoRoute(path: 'words', pageBuilder: (_, s) => _page(s, const WordsScreen())),
        GoRoute(
            path: 'tafsir', // ?sura=&ayah=: opened at that ayah (the day's ayah)
            pageBuilder: (_, s) => _page(
                s,
                TafsirScreen(
                    sura: int.tryParse(s.uri.queryParameters['sura'] ?? '') ?? 1,
                    ayah: int.tryParse(s.uri.queryParameters['ayah'] ?? '') ?? 1))),
        GoRoute(path: 'asbab', pageBuilder: (_, s) => _page(s, const AsbabScreen())),
        GoRoute(
            path: 'surahs',
            pageBuilder: (_, s) =>
                _page(s, SurahInfoScreen(sura: int.tryParse(s.uri.queryParameters['sura'] ?? '') ?? 1))),
        GoRoute(
            path: 'book/:id',
            pageBuilder: (_, s) => _page(
                s, ScreenOn(child: BookScreen(books.firstWhere((b) => b.id == s.pathParameters['id'], orElse: () => books.first))))),
        GoRoute(path: 'tajweed', pageBuilder: (_, s) => _page(s, const TajweedScreen())),
        GoRoute(
          path: 'mutun',
          pageBuilder: (_, s) => _page(s, const MutunScreen()),
          routes: [
            GoRoute(
                path: ':id',
                pageBuilder: (_, s) => _page(s, PoemScreen(key: ValueKey(s.uri.path), id: s.pathParameters['id']!))),
          ],
        ),
        GoRoute(
          path: 'hadith',
          pageBuilder: (_, s) => _page(s, const HadithScreen()),
          routes: [
            GoRoute(
                path: ':id',
                pageBuilder: (_, s) => _page(
                    s, HadithPageScreen(key: ValueKey(s.uri.path), id: int.tryParse(s.pathParameters['id']!) ?? 0))),
          ],
        ),
        // the ayahs that look alike: a surah's, or one ayah's (?sura=&ayah=, held on the Quran page; &to=: ayahs
        // ayah..to, the text's ayahs in an ayah the Mushaf read counts as one)
        GoRoute(
            path: 'mutashabihat',
            pageBuilder: (_, s) => _page(
                s,
                MutashabihatScreen(
                    sura: int.tryParse(s.uri.queryParameters['sura'] ?? ''),
                    ayah: int.tryParse(s.uri.queryParameters['ayah'] ?? ''),
                    to: int.tryParse(s.uri.queryParameters['to'] ?? '')))),
        // the review of what the reader memorized; a part of it recited (?kind=&key=: hifz.dart's)
        GoRoute(path: 'review', pageBuilder: (_, s) => _page(s, const ReviewScreen()), routes: [
          GoRoute(
              path: 'recite',
              pageBuilder: (_, s) => _page(
                  s,
                  ScreenOn(
                    child: LessonScreen(
                        key: ValueKey(s.uri.toString()),
                        planId: 'review',
                        part: s.uri.queryParameters['kind'] ?? 'far',
                        partKey: s.uri.queryParameters['key'] ?? ''),
                  ),
                  room: Room.lesson)),
        ]),
        GoRoute(
            path: 'plans',
            pageBuilder: (_, s) => _page(s, PlansScreen(toReminder: s.uri.queryParameters['remind'] == '1')),
            routes: [
          GoRoute(path: 'new', pageBuilder: (_, s) => _page(s, const NewPlanScreen())), // the ready plans on top
          GoRoute(path: ':id/edit', pageBuilder: (_, s) => _page(s, NewPlanScreen(planId: s.pathParameters['id']!))),
          GoRoute(
              path: ':id/lesson',
              pageBuilder: (_, s) =>
                  _page(
                  s, ScreenOn(child: LessonScreen(key: ValueKey(s.uri.toString()), planId: s.pathParameters['id']!)),
                  room: Room.lesson)),
          GoRoute(
              path: ':id/review/:lesson',
              pageBuilder: (_, s) => _page(
                  s,
                  ScreenOn(
                    child: LessonScreen(
                        key: ValueKey(s.uri.toString()),
                        planId: s.pathParameters['id']!,
                        review: int.tryParse(s.pathParameters['lesson'] ?? '') ?? 0),
                  ),
                  room: Room.lesson)),
        ]),
        GoRoute(path: 'search', pageBuilder: (_, s) => _page(s, const FindScreen())),
        GoRoute(path: 'settings', pageBuilder: (_, s) => _page(s, const SettingsScreen()), routes: [
          GoRoute(
              path: 'mushaf',
              pageBuilder: (_, s) =>
                  _page(s, MushafSettingsScreen(toDownload: s.uri.queryParameters['download'] == '1'))),
          GoRoute(path: 'listening', pageBuilder: (_, s) => _page(s, const ListeningScreen()), routes: [
            GoRoute(
                path: 'download/:reciter',
                pageBuilder: (_, s) => _page(s, ReciterDownloadScreen(reciter: s.pathParameters['reciter']!))),
          ]),
          GoRoute(path: 'sharing', pageBuilder: (_, s) => _page(s, const SharingScreen())),
          GoRoute(
              path: 'contact',
              pageBuilder: (_, s) => _page(s, ContactScreen(deleteShared: s.uri.queryParameters['about'] == 'delete-shared'))),
          GoRoute(path: 'about', pageBuilder: (_, s) => _page(s, const AboutScreen()), routes: [
            GoRoute(path: 'licenses', pageBuilder: (_, s) => _page(s, const LicensesScreen()), routes: [
              GoRoute(
                  path: ':package',
                  pageBuilder: (_, s) => _page(s, LicenseScreen(name: s.pathParameters['package'] ?? ''))),
            ]),
          ]),
        ]),
      ],
    ),
  ],
);

class TalqinApp extends StatefulWidget {
  final Services services;
  final bool loader; // the basmala loader at the start (screen tests go without)
  const TalqinApp({super.key, required this.services, this.loader = true});

  @override
  State<TalqinApp> createState() => _TalqinAppState();
}

class _TalqinAppState extends State<TalqinApp> with WidgetsBindingObserver {
  // made once: a change of another setting (the text size, an option) then leaves the whole app's look alone
  final _light = talqinTheme(Brightness.light);
  final _dark = talqinTheme(Brightness.dark);
  late bool _loaderGone = !widget.loader;
  // the app behind the loader: built only once its drawing is still (its first build, the home's, is heavy: half a
  // second on a slow phone, unseen on a picture that does not move); nothing behind the drawing until then
  late bool _behind = !widget.loader;
  late final AppLifecycleListener _life;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this); // before the router's own: the phone's back comes here first
    // the app off the screen and back: the whole Mushaf's download, and a reciter's, wait, then go on
    final mushafs = widget.services.mushafs, audio = widget.services.audio;
    final images = [for (final m in imageMushafs.keys) mushafs.imagesOf(m)]; // each page-image Mushaf's
    _life = AppLifecycleListener(onHide: () {
      for (final i in images) {
        i.appHidden();
      }
      audio.appHidden();
    }, onShow: () {
      for (final i in images) {
        i.appShown();
      }
      audio.appShown();
    });
    // a reminder tapped: the lessons' to the plans, the wird's to the Quran page, where the reader stopped
    // signed in or out: the router looks again (an account is asked for, or the steps are done)
    widget.services.account.addListener(router.refresh);
    final reminders = widget.services.reminders;
    reminders.onOpen = (kind) {
      if (kind == 'lessons') return router.go('/plans');
      router.go(quranAddress(word: widget.services.settings.lastWord));
    };
    if (reminders.openedByReminder) reminders.onOpen!(reminders.openedBy);
  }

  /// The phone's back over a newer version's page: as its "later".
  @override
  Future<bool> didPopRoute() async {
    if (widget.services.update.value == null) return false;
    widget.services.update.value = null;
    return true;
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    widget.services.account.removeListener(router.refresh);
    _life.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.services;
    return TalqinScope(
      services: s,
      child: ListenableBuilder(
        listenable: s.settings,
        builder: (context, _) => MaterialApp.router(
          debugShowCheckedModeBanner: false,
          onGenerateTitle: (context) => AppLocalizations.of(context).appName,
          locale: s.settings.locale,
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          theme: _light,
          darkTheme: _dark,
          themeMode: s.settings.themeMode,
          routerConfig: router,
          scrollBehavior: const _DragAll(),
          builder: (context, child) {
            // an iPhone's browser, its button pressed: the app turned sideways by itself (rotation.dart)
            return ValueListenableBuilder<bool>(
              valueListenable: turnedInBrowser,
              builder: (context, turned, _) => AppTurned(on: turned, builder: (media) => DeskKeys(child: _framed(media, child!))),
            );
          },
        ),
      ),
    );
  }

  /// The app as the screen holds it: the reader's text size, what covers every page (each screen has its own width in a
  /// big window: ui/frame.dart).
  Widget _framed(MediaQueryData media, Widget child) {
    final s = widget.services;
    return MediaQuery(
      // the reader's text size, within what the screens can hold
      data: media.copyWith(textScaler: media.textScaler.clamp(minScaleFactor: 0.85, maxScaleFactor: 1.3)),
      child: Stack(children: [
        // one Scaffold around every screen: the outermost one shows a snack bar (an address to copy: links.dart) at
        // the very bottom, over the screens' own bars
        Scaffold(backgroundColor: Colors.transparent, resizeToAvoidBottomInset: false, body: _behind ? child : null),
        // a short alert (widgets/alert.dart): at the bottom, over everything, taps going through it
        const AlertHost(),
        // a newer version announced: over everything, each time the app is opened, until it is updated or put off
        ValueListenableBuilder(
          valueListenable: s.update,
          builder: (context, r, _) =>
              r == null ? const SizedBox.shrink() : Positioned.fill(child: UpdateWall(release: r, onLater: () => s.update.value = null)),
        ),
        if (!_loaderGone)
          ListenableBuilder(
            listenable: s.library,
            builder: (context, _) => BasmalaLoader(
              done: s.library.state != LibraryState.loading,
              onStill: () => setState(() => _behind = true),
              onGone: () => setState(() => _loaderGone = true),
            ),
          ),
      ]),
    );
  }
}
