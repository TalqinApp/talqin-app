// The app: its screens (each one alone, for a phone), its languages (Arabic first, English, more to come), its
// light and dark looks, and the basmala loader over everything until the Mushaf text is ready.
import 'dart:math' as math;
import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/foundation.dart' show defaultTargetPlatform, kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:go_router/go_router.dart';

import 'data/mushafs.dart' show imageMushafs;
import 'data/library.dart';
import 'data/settings.dart';
import 'l10n/app_localizations.dart';
import 'services.dart';
import 'ui/update_sheet.dart';
import 'ui/get_the_app.dart';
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
import 'ui/screens/lesson_screen.dart';
import 'ui/screens/new_plan_screen.dart';
import 'ui/screens/notifications_screen.dart';
import 'ui/screens/plans_screen.dart';
import 'ui/screens/quran_screen.dart';
import 'ui/screens/settings_screen.dart';
import 'ui/screens/start_screen.dart';
import 'ui/screens/stats_screen.dart';
import 'ui/screens/support_screen.dart';
import 'ui/screens/welcome_screen.dart';
import 'ui/screens/wird_screen.dart';
import 'ui/theme.dart';
import 'ui/widgets/alert.dart';
import 'ui/widgets/basmala_loader.dart';
import 'ui/widgets/screen_on.dart';

Mode _mode(String? s) => Mode.values.asNameMap()[s] ?? Mode.follow;

/// A screen coming in: it slides a little and fades in (and the one below fades back).
CustomTransitionPage<void> _page(GoRouterState state, Widget child) => CustomTransitionPage<void>(
      key: state.pageKey,
      child: child,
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

var _visits = 0;
var _opened = false; // the app's first page chosen (the Quran page again, if the app was left on it)

/// The Quran page's address: from [word], or found from the recitation ([auto]), or with the recitation going on
/// ([live]). Every visit gets its own address, so picking the place the page already has (after the marker moved away
/// from it) starts there afresh too.
/// Pages and lists drag with a mouse or a trackpad too (in a browser), not only with a finger.
class _DragAll extends MaterialScrollBehavior {
  const _DragAll();

  @override
  Set<PointerDeviceKind> get dragDevices => PointerDeviceKind.values.toSet();
}

const maxAppWidth = 720.0; // wider screens show the app at this width, in the middle

/// The Quran page at [word]'s page (its surah's title in view when the surah starts lower on it); [mark]: that ayah
/// was asked for (a bookmark, an ayah found by reciting), boxed and brought into view; [to]: its last word, the words
/// boxed exactly (similar ayahs, counted another way than the Mushaf read may count them).
String quranAddress({int? word, bool mark = false, int? to, bool auto = false, bool live = false}) =>
    Uri(path: '/quran', queryParameters: {
      if (word != null) 'word': '$word',
      if (mark) 'mark': '1',
      if (mark && to != null) 'to': '$to',
      if (auto) 'auto': '1',
      if (live) 'live': '1',
      'visit': '${++_visits}',
    }).toString();

/// An account is asked for (signed out, where Google can sign in), unless the reader went on without one because
/// Google could not sign in on their phone.
bool needsAccount(Services s) => s.account.available && s.account.known && !s.account.signedIn && !s.settings.guestOk;

final router = GoRouter(
  observers: [screenRoutes], // the Quran page and a lesson keep the screen on while shown (ScreenOn)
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
          ),
        ),
        GoRoute(
            path: 'start/:mode',
            pageBuilder: (_, s) =>
                _page(s, StartScreen(key: ValueKey(s.uri.toString()), mode: _mode(s.pathParameters['mode'])))),
        GoRoute(path: 'find', pageBuilder: (_, s) => _page(s, const FindScreen())),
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
                return _page(s, ScreenOn(child: screen));
              },
            ),
          ],
        ),
        // the ayahs that look alike: a surah's, or one ayah's (?sura=&ayah=, held on the Quran page; &to=: ayahs ayah..to,
        // the text's ayahs in an ayah the Mushaf read counts as one)
        GoRoute(
            path: 'mutashabihat',
            pageBuilder: (_, s) => _page(
                s,
                MutashabihatScreen(
                    sura: int.tryParse(s.uri.queryParameters['sura'] ?? ''),
                    ayah: int.tryParse(s.uri.queryParameters['ayah'] ?? ''),
                    to: int.tryParse(s.uri.queryParameters['to'] ?? '')))),
        GoRoute(
            path: 'plans',
            pageBuilder: (_, s) => _page(s, PlansScreen(toReminder: s.uri.queryParameters['remind'] == '1')),
            routes: [
          GoRoute(path: 'new', pageBuilder: (_, s) => _page(s, const NewPlanScreen())), // the ready plans on top
          GoRoute(path: ':id/edit', pageBuilder: (_, s) => _page(s, NewPlanScreen(planId: s.pathParameters['id']!))),
          GoRoute(
              path: ':id/lesson',
              pageBuilder: (_, s) =>
                  _page(s, ScreenOn(child: LessonScreen(key: ValueKey(s.uri.toString()), planId: s.pathParameters['id']!)))),
          GoRoute(
              path: ':id/review/:lesson',
              pageBuilder: (_, s) => _page(
                  s,
                  ScreenOn(
                    child: LessonScreen(
                        key: ValueKey(s.uri.toString()),
                        planId: s.pathParameters['id']!,
                        review: int.tryParse(s.pathParameters['lesson'] ?? '') ?? 0),
                  ))),
        ]),
        GoRoute(path: 'search', pageBuilder: (_, s) => _page(s, const StartScreen())),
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
            // a browser on an Android phone: the app on Google Play instead (the web app is for computers)
            if (kIsWeb && defaultTargetPlatform == TargetPlatform.android) return const GetTheApp();
            // an iPhone's browser, its button pressed: the app turned sideways by itself (rotation.dart)
            return ValueListenableBuilder<bool>(
              valueListenable: turnedInBrowser,
              builder: (context, turned, _) => AppTurned(on: turned, builder: (media) => _framed(media, child!)),
            );
          },
        ),
      ),
    );
  }

  /// The app as the screen holds it: the reader's text size, a wide screen's reading width, what covers every page.
  Widget _framed(MediaQueryData media, Widget child) {
    final s = widget.services;
    // a wide screen (a computer's browser, a tablet on its side): the app at a reading width, in the middle;
    // a phone on its side (a short screen) keeps its whole width, for the Mushaf's pages
    final short = media.size.height < 500;
    final width = media.size.width > maxAppWidth && !short ? maxAppWidth : media.size.width;
    final app = MediaQuery(
      // the reader's text size, within what the screens can hold
      data: media.copyWith(
          size: Size(width, media.size.height),
          textScaler: media.textScaler.clamp(minScaleFactor: 0.85, maxScaleFactor: 1.3)),
      child: Stack(children: [
        // one Scaffold around every screen: the outermost one shows a snack bar (an address to copy: links.dart) at
        // the very bottom, over the screens' own bars
        Scaffold(backgroundColor: Colors.transparent, resizeToAvoidBottomInset: false, body: child),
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
              onGone: () => setState(() => _loaderGone = true),
            ),
          ),
      ]),
    );
    if (width == media.size.width) return app;
    return _Wide(width: width, child: app);
  }
}

/// A wide screen around the app: the app's own background out to the window's edges, a faint lattice of
/// eight-pointed stars that fades in away from the app, and the app in the middle as a page with a soft edge.
class _Wide extends StatelessWidget {
  final double width;
  final Widget child;
  const _Wide({required this.width, required this.child});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final dark = Theme.of(context).brightness == Brightness.dark;
    Widget glow(Alignment at, Color color) => Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: RadialGradient(center: at, radius: 1.3, colors: [color, color.withValues(alpha: 0)]),
            ),
          ),
        );
    return DecoratedBox(
      decoration: BoxDecoration(color: c.page),
      child: Stack(children: [
        glow(const Alignment(-1.2, -1.1), c.glow1),
        glow(const Alignment(1.2, 1.1), c.glow2),
        Positioned.fill(child: RepaintBoundary(child: CustomPaint(painter: _Stars(c.primary, width)))),
        Center(
          child: DecoratedBox(
            decoration: BoxDecoration(
              border: Border.symmetric(vertical: BorderSide(color: c.line)),
              boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: dark ? 0.4 : 0.07), blurRadius: 48)],
            ),
            child: SizedBox(width: width, child: child),
          ),
        ),
      ]),
    );
  }
}

/// Eight-pointed stars (two squares, one turned by 45°) in staggered rows, none under the app ([gap] wide in the
/// middle), fainter near it.
class _Stars extends CustomPainter {
  final Color color;
  final double gap;
  _Stars(this.color, this.gap);

  static const _cell = 76.0, _r = 21.0;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1;
    final edge = (size.width - gap) / 2; // the room on each side
    var row = 0;
    for (var y = _cell / 2; y < size.height + _cell; y += _cell * 0.87, row++) {
      for (var x = (row.isOdd ? _cell : _cell / 2); x < size.width + _cell; x += _cell) {
        final away = math.min(x, size.width - x); // from the window's edge
        if (away > edge - _cell * 0.55) continue; // under the app, or touching it
        final fade = 1 - (away / edge).clamp(0.0, 1.0); // strongest at the window's edges
        paint.color = color.withValues(alpha: 0.04 + 0.12 * fade);
        canvas.drawPath(_star(Offset(x, y)), paint);
      }
    }
  }

  static Path _star(Offset o) {
    final path = Path();
    const inner = _r * 0.7654; // where the two squares cross: r·cos 45° / cos 22.5°
    for (var k = 0; k < 16; k++) {
      final a = k * math.pi / 8 - math.pi / 2;
      final r = k.isEven ? _r : inner;
      final p = o + Offset(math.cos(a) * r, math.sin(a) * r);
      k == 0 ? path.moveTo(p.dx, p.dy) : path.lineTo(p.dx, p.dy);
    }
    return path..close();
  }

  @override
  bool shouldRepaint(_Stars old) => old.color != color || old.gap != gap;
}
