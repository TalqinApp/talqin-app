// The first run, step by step: welcome (and the language), following tried for real on Al-Ahzab 56, reciting with the
// text hidden and mistake detection each shown by an example, keeping a wird, the account (Google or an email), about the reader (for their shared recitations: only a
// reader who never said), the Mushaf's look and text size; then the dashboard opens, mistake detection on when the
// reader's plan has it (else following only). Signed out later, the account step comes back alone (and about them, the same way).
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../data/account.dart';
import '../../l10n/app_localizations.dart';
import '../../services.dart';
import '../links.dart';
import '../mistakes_soon.dart';
import '../mushaf_look.dart';
import '../onboarding/follow_demo.dart';
import '../onboarding/hide_demo.dart';
import '../onboarding/mistake_demo.dart';
import '../onboarding/wird_demo.dart';
import '../share_sheet.dart' show AboutYou;
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/fade_in.dart';
import 'account_screen.dart' show AccountAvatar, SignInButtons;
import 'email_screen.dart';
import '../widgets/alert.dart';

enum _Step { intro, follow, hide, mistakes, wird, account, aboutYou, mushaf }

class WelcomeScreen extends StatefulWidget {
  final bool signInOnly; // the account step alone (signed out after the first run)
  const WelcomeScreen({super.key, this.signInOnly = false});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  late final Services s = context.talqin;
  late final List<_Step> _steps = widget.signInOnly ? const [_Step.account, _Step.aboutYou] : _Step.values;
  final _follow = GlobalKey<FollowDemoState>();
  int _i = 0;
  bool _heard = false; // the live step: words were heard
  bool _signInFailed = false; // Google could not sign in here: the reader may go on without an account
  bool _aboutYou = false; // the step about the reader is among the steps (decided as the account step is left)
  bool _finishing = false; // the plan asked for, before Al-Fatiha opens
  bool _inEmail = false; // the email screen open over the steps (it goes on by itself)
  bool _confirming = false; // an email account waiting for its email to be confirmed
  bool _listening = false;

  _Step get _step => _steps[_i];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_listening) return;
    _listening = true;
    _confirming = s.account.needsConfirming;
    s.account.addListener(_onAccount);
  }

  @override
  void dispose() {
    s.account.removeListener(_onAccount);
    super.dispose();
  }

  /// An email confirmed on the account step itself (the app opened again before it was): on, once the server takes
  /// the account (else it is signed out again, and the reader told why).
  void _onAccount() {
    final waiting = s.account.needsConfirming;
    final confirmed = _confirming && !waiting && s.account.signedIn;
    _confirming = waiting;
    if (confirmed && !_inEmail && mounted && _step == _Step.account) _confirmedHere();
  }

  Future<void> _confirmedHere() async {
    final no = await emailRefusal(s, AppLocalizations.of(context));
    if (!mounted) return;
    if (no != null) {
      showAlert(no, duration: const Duration(seconds: 8));
    } else {
      await _next();
    }
  }

  Future<void> _leaveStep() async {
    if (_step == _Step.follow) await _follow.currentState?.leave();
  }

  Future<void> _next() async {
    await _leaveStep();
    if (!mounted) return;
    if (_step == _Step.account) {
      // about them: a signed-in reader who shares (said yes already, with the account) and never said anything (what
      // the account kept is read first); else the question over the dashboard asks it after a yes
      final r = s.recordings;
      if (s.account.signedIn) await r.untilKnown(const Duration(seconds: 5));
      if (!mounted) return;
      _aboutYou = s.account.signedIn && r.on && r.details.isEmpty;
    }
    var i = _i + 1;
    if (i < _steps.length && _steps[i] == _Step.aboutYou && !_aboutYou) i++;
    if (i < _steps.length) return setState(() => _i = i);
    if (widget.signInOnly) return context.go('/');
    _finish();
  }

  Future<void> _back() async {
    if (_i == 0) return;
    await _leaveStep();
    var i = _i - 1;
    if (i > 0 && _steps[i] == _Step.aboutYou && !_aboutYou) i--;
    if (mounted) setState(() => _i = i);
  }

  /// Done: the dashboard opens; mistake detection on when the reader's plan has it (and some of
  /// it is left), else following only. The plan asked for first when it is not known yet (a few seconds at most);
  /// not known even then (no internet), it turns on by itself once it is (services.dart).
  Future<void> _finish() async {
    final sub = s.subscription;
    if (s.account.signedIn && !sub.known) {
      setState(() => _finishing = true);
      try {
        await sub.refresh().timeout(const Duration(seconds: 4));
      } on Object catch (e) {
        debugPrint('welcome: the plan not known now: $e');
      }
      if (!mounted) return;
    }
    final can = sub.known && sub.checks && !sub.usedUp;
    if (sub.known) s.settings.checkByPlan = can;
    s.settings.checkMistakes = can; // on from the start with a plan that has it; the reader's choice from now on
    s.settings.checkOffByReader = false;
    s.settings.setupDone = true;
    context.go('/');
  }

  Future<void> _signIn(SignInWith by) async {
    if (by == SignInWith.email) {
      // its own steps (an account made, its email confirmed): on once they are done
      _inEmail = true;
      final done = await EmailScreen.open(context);
      _inEmail = false;
      if (done && mounted) await _next();
      return;
    }
    final t = AppLocalizations.of(context);
    try {
      if (await s.account.signIn(by) && mounted) await _next();
    } on Object catch (e) {
      debugPrint('welcome: sign-in failed: $e');
      final other = Account.otherWay(e); // signed up another way: not a failure of this phone
      if (mounted && !other) setState(() => _signInFailed = true);
      showAlert(other ? t.signInOtherWay : '${t.signInFailed} (${Account.reason(e)})');
    }
  }

  void _withoutAccount() {
    s.settings.guestOk = true;
    _next();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return PopScope(
      canPop: _i == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _back();
      },
      child: Backdrop(
        child: Scaffold(
          backgroundColor: Colors.transparent,
          body: SafeArea(
            child: ListenableBuilder(
              listenable: Listenable.merge([s.library, s.account, s.settings]),
              builder: (context, _) => Column(children: [
                if (_step != _Step.intro && !widget.signInOnly) _TopBar(at: _i, of: _steps.length - 1, onBack: _back),
                Expanded(
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 280),
                    switchInCurve: Curves.easeOutCubic,
                    transitionBuilder: (child, a) => FadeTransition(
                      opacity: a,
                      child: SlideTransition(
                          position: Tween(begin: const Offset(0, 0.03), end: Offset.zero).animate(a), child: child),
                    ),
                    child: KeyedSubtree(key: ValueKey(_step), child: _body(t)),
                  ),
                ),
              ]),
            ),
          ),
        ),
      ),
    );
  }

  Widget _body(AppLocalizations t) => switch (_step) {
        _Step.intro => _Intro(onStart: s.library.index == null ? null : _next),
        _Step.follow => _Page(
            visual: FollowDemo(key: _follow, onHeard: (v) => setState(() => _heard = v)),
            title: t.demoFollowTitle,
            body: t.demoFollowBody,
            action: t.next,
            onAction: _heard ? _next : null,
            other: t.demoCantRecite,
            onOther: _next,
          ),
        _Step.hide => _Page(
            visual: const HideDemo(),
            title: t.demoHideTitle,
            body: t.demoHideBody,
            action: t.next,
            onAction: _next,
          ),
        _Step.mistakes => _Page(
            visual: const MistakeDemo(),
            title: t.demoMistakesTitle,
            body: t.demoMistakesBody,
            soon: true,
            note: t.demoTajweedSoon,
            action: t.next,
            onAction: _next,
          ),
        _Step.wird => _Page(
            visual: const WirdDemo(),
            caption: t.demoWirdNote,
            title: t.demoWirdTitle,
            body: kIsWeb ? t.demoWirdBodyWeb : t.demoWirdBody, // a browser cannot remind
            action: t.next,
            onAction: _next,
          ),
        _Step.account => _AccountStep(
            failed: _signInFailed,
            onSignIn: _signIn,
            onNext: _next,
            onWithoutAccount: _withoutAccount,
          ),
        _Step.aboutYou => _Page(
            top: true,
            visual: const SoftCard(padding: EdgeInsets.fromLTRB(16, 6, 12, 14), child: AboutYou()),
            title: t.aboutYouTitle,
            body: t.aboutYouHelp,
            action: t.next,
            onAction: _next,
          ),
        _Step.mushaf => _Page(
            top: true,
            visual: const MushafLook(),
            title: t.mushafTitle,
            body: t.mushafBody,
            action: t.mushafStart,
            onAction: _finishing ? null : _next,
            busy: _finishing,
          ),
      };
}

/// The back arrow and how far along the steps the reader is.
class _TopBar extends StatelessWidget {
  final int at, of;
  final VoidCallback onBack;
  const _TopBar({required this.at, required this.of, required this.onBack});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 6, 20, 0),
      child: Row(children: [
        IconButton(
          onPressed: onBack,
          tooltip: MaterialLocalizations.of(context).backButtonTooltip,
          icon: const BackButtonIcon(),
        ),
        const SizedBox(width: 4),
        for (var i = 1; i <= of; i++)
          Expanded(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              height: 5,
              margin: const EdgeInsets.symmetric(horizontal: 2.5),
              decoration: BoxDecoration(color: i <= at ? c.primary : c.line, borderRadius: BorderRadius.circular(99)),
            ),
          ),
      ]),
    );
  }
}

/// A step: what it shows (above, or at the top for a long one), a line, its title and text, a note, and its buttons.
class _Page extends StatelessWidget {
  final Widget visual;
  final String? caption;
  final String title, body;
  final String? note;
  final String action;
  final VoidCallback? onAction;
  final String? other;
  final VoidCallback? onOther;
  final bool top; // the visual first and the title above it (a step the reader works in)
  final bool busy; // the main button turns (waiting)
  final bool soon; // mistake detection: its badge (closed for now: coming soon) above the title

  const _Page({
    required this.visual,
    this.caption,
    required this.title,
    required this.body,
    this.note,
    required this.action,
    required this.onAction,
    this.other,
    this.onOther,
    this.top = false,
    this.busy = false,
    this.soon = false,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final words = [
      if (soon) ...[const Center(child: SoonBadge()), const SizedBox(height: 8)],
      Text(title, textAlign: TextAlign.center, style: TextStyle(fontSize: 23, fontWeight: FontWeight.w700, color: c.text, height: 1.4)),
      const SizedBox(height: 8),
      Text(body, textAlign: TextAlign.center, style: TextStyle(fontSize: 15, color: c.soft, height: 1.7)),
      if (note != null) ...[
        const SizedBox(height: 10),
        Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(Icons.info_outline_rounded, size: 16, color: c.soft),
          const SizedBox(width: 6),
          Flexible(child: Text(note!, style: TextStyle(fontSize: 12.5, color: c.soft, height: 1.5))),
        ]),
      ],
    ];
    final shown = [
      FadeIn(child: visual),
      if (caption != null) ...[
        const SizedBox(height: 10),
        Text(caption!, textAlign: TextAlign.center, style: TextStyle(fontSize: 12.5, color: c.soft, height: 1.5)),
      ],
    ];
    return Column(children: [
      Expanded(
        // more below (a small phone, large text): a fade and a round arrow that scrolls on, as on the dashboard
        child: MoreBelow(
          builder: (scroll) => ListView(
            controller: scroll,
            padding: const EdgeInsets.fromLTRB(22, 18, 22, 12),
            children: top
                ? [...words, const SizedBox(height: 18), ...shown]
                : [...shown, Divider(height: 36, color: c.line), ...words],
          ),
        ),
      ),
      _Buttons(action: action, onAction: onAction, other: other, onOther: onOther, busy: busy),
    ]);
  }
}

class _Buttons extends StatelessWidget {
  final String action;
  final VoidCallback? onAction;
  final String? other;
  final VoidCallback? onOther;
  final bool busy;
  const _Buttons({required this.action, required this.onAction, this.other, this.onOther, this.busy = false});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Padding(
      padding: const EdgeInsets.fromLTRB(22, 4, 22, 14),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        SizedBox(
          height: 52,
          child: FilledButton(
            onPressed: onAction,
            child: busy
                ? SizedBox.square(dimension: 22, child: CircularProgressIndicator(strokeWidth: 2.4, color: c.soft))
                : Text(action),
          ),
        ),
        if (other != null)
          TextButton(onPressed: onOther, style: TextButton.styleFrom(foregroundColor: c.soft), child: Text(other!)),
      ]),
    );
  }
}

/// Welcome: the name, what Talqin does, the language and the theme.
class _Intro extends StatelessWidget {
  final VoidCallback? onStart; // null until the Mushaf text is ready
  const _Intro({required this.onStart});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    final settings = context.talqin.settings;
    final arabic = settings.locale.languageCode == 'ar';
    var n = 0;
    Duration d() => Duration(milliseconds: 90 * n++);
    return Stack(children: [
      // the mark, large and faint, behind everything
      PositionedDirectional(
        top: 100,
        end: -70,
        child: IgnorePointer(child: TalqinMark(size: 250, color: c.primary.withValues(alpha: 0.06))),
      ),
      // all of it on the screen, the room shared between the gaps; scrolled when it does not fit (large text)
      LayoutBuilder(
        builder: (context, box) => SingleChildScrollView(
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: box.maxHeight),
            child: IntrinsicHeight(
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
                  child: Row(children: [
                    const LogoMark(size: 30),
                    const SizedBox(width: 8),
                    Text(t.appShortName, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: c.text)),
                  ]),
                ),
                // the language (each named in its own) and the theme, chosen here before anything else
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
                  child: Wrap(alignment: WrapAlignment.center, spacing: 10, runSpacing: 10, children: [
                    _Segments(
                      icon: Icons.language_rounded,
                      items: [
                        (arabic, const Text('العربية'), () => settings.locale = const Locale('ar'), null),
                        (!arabic, const Text('English'), () => settings.locale = const Locale('en'), null),
                      ],
                    ),
                    _Segments(
                      items: [
                        for (final (mode, icon, name) in [
                          (ThemeMode.system, Icons.brightness_auto_rounded, t.themeSystem),
                          (ThemeMode.light, Icons.light_mode_rounded, t.themeLight),
                          (ThemeMode.dark, Icons.dark_mode_rounded, t.themeDark),
                        ])
                          (settings.themeMode == mode, Icon(icon, size: 19), () => settings.themeMode = mode, name),
                      ],
                    ),
                  ]),
                ),
                const Spacer(flex: 3),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    FadeIn(delay: d(), child: const LogoTile(size: 72)),
                    const SizedBox(height: 22),
                    FadeIn(
                      delay: d(),
                      child: Text(t.homeHeadline,
                          style: TextStyle(fontSize: 31, fontWeight: FontWeight.w700, color: c.text, height: 1.45)),
                    ),
                    const SizedBox(height: 12),
                    FadeIn(
                      delay: d(),
                      child: Text(t.introBody, style: TextStyle(fontSize: 16, color: c.soft, height: 1.75)),
                    ),
                    const SizedBox(height: 18),
                    FadeIn(
                      delay: d(),
                      child: Wrap(spacing: 8, runSpacing: 8, children: [
                        _Chip(Icons.graphic_eq_rounded, t.introFollow),
                        _Chip(Icons.auto_stories_rounded, t.introWird),
                        // last, its badge right after it (mistake detection: closed for now)
                        _Chip(Icons.spellcheck_rounded, t.introMistakes),
                        const SoonBadge(),
                      ]),
                    ),
                  ]),
                ),
                const Spacer(flex: 2),
                Padding(
                  padding: const EdgeInsets.fromLTRB(22, 0, 22, 18),
                  child: SizedBox(
                    height: 54,
                    child: FilledButton.icon(
                      onPressed: onStart,
                      icon: const Icon(Icons.arrow_forward_rounded),
                      label: Text(t.setupStart),
                    ),
                  ),
                ),
              ]),
            ),
          ),
        ),
      ),
    ]);
  }
}

/// A choice of a few, side by side in one rounded frame (the language, the theme): the one chosen filled, a tap on
/// another chooses it; [icon] before them; each item's name said (an icon's: its tooltip).
class _Segments extends StatelessWidget {
  final IconData? icon;
  final List<(bool on, Widget child, VoidCallback onTap, String? name)> items;
  const _Segments({this.icon, required this.items});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(color: c.card, borderRadius: BorderRadius.circular(99), border: Border.all(color: c.line)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        if (icon != null)
          Padding(padding: const EdgeInsetsDirectional.only(start: 8, end: 4), child: Icon(icon, size: 18, color: c.soft)),
        for (final (on, child, onTap, name) in items)
          _tip(
            name,
            Material(
              color: on ? c.primary : Colors.transparent,
              shape: const StadiumBorder(),
              child: InkWell(
                customBorder: const StadiumBorder(),
                onTap: on ? null : onTap,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 7),
                  child: IconTheme.merge(
                    data: IconThemeData(color: on ? Colors.white : c.soft),
                    child: DefaultTextStyle.merge(
                      style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, color: on ? Colors.white : c.text),
                      child: child,
                    ),
                  ),
                ),
              ),
            ),
          ),
      ]),
    );
  }

  /// An icon's name: held, shown (and read aloud); a word says its own.
  static Widget _tip(String? name, Widget child) => name == null ? child : Tooltip(message: name, child: child);
}

class _Chip extends StatelessWidget {
  final IconData icon;
  final String label;
  const _Chip(this.icon, this.label);

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Pill(
      background: c.primarySoft,
      foreground: c.primaryText,
      leading: Icon(icon),
      child: Text(label, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
    );
  }
}

/// The account: Google or an email (its email confirmed first), the terms, and that
/// recitations are shared (it can be turned off).
class _AccountStep extends StatelessWidget {
  final bool failed;
  final void Function(SignInWith by) onSignIn;
  final VoidCallback onNext, onWithoutAccount;
  const _AccountStep({required this.failed, required this.onSignIn, required this.onNext, required this.onWithoutAccount});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    final a = context.talqin.account;
    final name = a.name?.trim() ?? '';
    return MoreBelow(
      builder: (scroll) => ListView(
        controller: scroll,
        padding: const EdgeInsets.fromLTRB(24, 28, 24, 20),
        children: [
          const Center(child: LogoTile(size: 84)),
          const SizedBox(height: 22),
          Text(t.signUpTitle,
              textAlign: TextAlign.center, style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700, color: c.text, height: 1.4)),
          const SizedBox(height: 8),
          Text(t.signUpBody, textAlign: TextAlign.center, style: TextStyle(fontSize: 15, color: c.soft, height: 1.7)),
          const SizedBox(height: 28),
          if (a.signedIn) ...[
            // signed in already (back from a later step): who, and on
            SoftCard(
              child: Row(children: [
                const AccountAvatar(size: 40),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(name.isNotEmpty ? name : (a.email ?? ''),
                        style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: c.text)),
                    if (a.email != null) Text(a.email!, style: TextStyle(fontSize: 12.5, color: c.soft)),
                  ]),
                ),
                Icon(Icons.check_circle_rounded, color: c.primary),
              ]),
            ),
            const SizedBox(height: 16),
            SizedBox(height: 52, child: FilledButton(onPressed: onNext, child: Text(t.next))),
          ] else if (a.needsConfirming)
            // an email account made, its email to confirm (the app opened again): on once it is (the screen's own)
            const ConfirmEmail()
          else if (a.available)
            SignInButtons(busy: a.busy, onSignIn: onSignIn)
          else
            Note(kind: NoteKind.info, child: Text(t.signInUnavailable)),
          // Google could not sign in on this phone (or there is no sign-in here): on without an account
          if (!a.signedIn && (failed || !a.available)) ...[
            const SizedBox(height: 8),
            TextButton(
              onPressed: onWithoutAccount,
              style: TextButton.styleFrom(foregroundColor: c.soft),
              child: Text(t.signUpWithout),
            ),
          ],
          const SizedBox(height: 26),
          // the terms, a tap away, in the same sentence (sharing recitations is in them)
          Text.rich(
            TextSpan(children: [
              TextSpan(text: '${t.signUpTerms} '),
              WidgetSpan(
                alignment: PlaceholderAlignment.baseline,
                baseline: TextBaseline.alphabetic,
                child: GestureDetector(
                  onTap: () => openLink(context, privacyPage),
                  child: Text(t.signUpTermsLink,
                      style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: c.primaryText, height: 1.6)),
                ),
              ),
              const TextSpan(text: '.'),
            ]),
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12.5, color: c.soft, height: 1.6),
          ),
        ],
      ),
    );
  }
}
