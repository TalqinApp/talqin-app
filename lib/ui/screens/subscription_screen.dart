// The reader's plan: which one, until when (or the trial), how much mistake checking is left and when it comes back;
// then the plans and what each opens, with their prices and Subscribe (not in the Google Play build: there the app
// sells nothing, and the website where plans are chosen is named as plain text, never a link: Google Play's Payments
// policy allows that only for an app that sells nothing itself). Subscribe opens Chargily's payment page (talqin-api billing.py);
// back in the app, the plan is asked again. Pro: the way to the saved mistakes. During the launch (until 2027): Pro
// free for those who ask on talqin.app/free, and no payment yet (Subscribe hidden; what payments will be for).
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../data/subscription.dart';
import '../../l10n/app_localizations.dart';
import '../../services.dart';
import '../links.dart';
import '../mistakes_soon.dart';
import '../plan_ui.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/alert.dart';
import 'gift_screen.dart' show LaunchGiftButton;

class SubscriptionScreen extends StatefulWidget {
  const SubscriptionScreen({super.key});

  @override
  State<SubscriptionScreen> createState() => _SubscriptionScreenState();
}

class _SubscriptionScreenState extends State<SubscriptionScreen> {
  bool _asking = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _refresh());
  }

  Future<void> _refresh() async {
    if (!mounted) return;
    setState(() => _asking = true);
    await context.talqin.subscription.refresh();
    if (mounted) setState(() => _asking = false);
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final s = context.talqin;
    return Backdrop(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(title: Text(t.subTitle), actions: [
          if (s.account.signedIn)
            IconButton(
              tooltip: t.subRefresh,
              onPressed: _asking ? null : _refresh,
              icon: _asking ? const LoadingDot(size: 10) : const Icon(Icons.refresh_rounded),
            ),
          const HomeButton(),
        ]),
        body: ListenableBuilder(
          listenable: Listenable.merge([s.account, s.subscription]),
          builder: (context, _) {
            final sub = s.subscription;
            return MoreBelow.list(
              padding: EdgeInsets.fromLTRB(16, 4, 16, 28 + MediaQuery.paddingOf(context).bottom),
              children: [
                // first, so it is seen: payments start later, what they are for; the Google Play build: where plans
                // are chosen too
                if (playBuild || !sub.payOpen) ...[
                  Note(
                    kind: NoteKind.info,
                    child: playBuild
                        ? _OnWebsite(lead: sub.payOpen ? t.subOnWebsite : '${t.subPayFrom}\n${t.subOnWebsiteLater}')
                        : Text(t.subPayFrom),
                  ),
                  const SizedBox(height: 12),
                ],
                if (sub.launchOn && !sub.onLaunch && !sub.launchGiven) ...[
                  const _Launch(),
                  const SizedBox(height: 12),
                ],
                if (!s.account.signedIn)
                  StartCard(
                      icon: Icons.person_rounded,
                      title: t.signIn,
                      subtitle: t.subSignIn,
                      onTap: () => context.push('/account'))
                else if (_Now.shows(sub))
                  _Now(sub: sub),
                SectionLabel(t.subPlans),
                for (final o in sub.offers) ...[
                  // the launch's gift is not a plan to the reader: no plan said to be theirs
                  _Offer(offer: o, mine: o.plan == sub.plan && !sub.onLaunch, quote: sub.quotes[o.plan], pay: sub.payOpen),
                  const SizedBox(height: 10),
                ],
              ],
            );
          },
        ),
      ),
    );
  }
}

/// [lead], then the website on its own line, left to right: plain text, never a link (the Google Play build).
class _OnWebsite extends StatelessWidget {
  final String lead;
  const _OnWebsite({required this.lead});

  static const site = 'www.talqin.app';

  @override
  Widget build(BuildContext context) => Text.rich(TextSpan(children: [
        TextSpan(text: '$lead\n'),
        // isolated left to right: the address never breaks up inside Arabic text
        const TextSpan(text: '\u2066$site\u2069', style: TextStyle(fontWeight: FontWeight.w700)),
      ]));
}

/// The launch: Pro free until it ends for the readers who ask for it, got here in the app; what it gives said as what
/// works today (nothing closed is offered).
class _Launch extends StatelessWidget {
  const _Launch();

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    final (color, icon) = planLook('pro')!;
    final tint = planTint(context, color);
    return SoftCard(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
      borderColor: tint.withValues(alpha: 0.7),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Icon(icon, color: tint, size: 26),
          const SizedBox(width: 8),
          Expanded(child: Text(t.launchCardTitle, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: tint))),
        ]),
        const SizedBox(height: 8),
        Text(t.launchBody, style: TextStyle(fontSize: 13.5, color: c.text, height: 1.6)),
        const SizedBox(height: 8),
        Text(t.launchCardBody, style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, color: c.text, height: 1.6)),
        // got here in the app (nothing paid: the Google Play build too); then this card goes
        const SizedBox(height: 12),
        LaunchGiftButton(color: color),
      ]),
    );
  }
}

/// The reader's plan now: its name, its end or the trial, what checking has left (the saved mistakes: the dashboard).
class _Now extends StatelessWidget {
  final Subscription sub;
  const _Now({required this.sub});

  /// Free with no trial to offer (none before payments start): nothing to say, the plans below say it.
  static bool shows(Subscription sub) => sub.plan != 'free' || sub.trialDays > 0;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    final String? line = switch (sub.plan) {
      'trial' => t.subTrialLeft(sub.trialDaysLeft),
      // no trial before payments start (the server's trial days 0): nothing said of one
      'free' => sub.trialDays == 0
          ? null
          : (sub.trialAvailable ? t.subTrialOffer(sub.trialDays, sub.trialWords ?? 100) : t.subTrialOver),
      _ when sub.onLaunch => t.launchNowLine, // the launch's gift (no date: it lasts the launch)
      _ => sub.ends != null ? t.subUntil(dayText(context, sub.ends!, year: true)) : null,
    };
    return SoftCard(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        if (planLook(sub.plan) case (final color, final icon)) ...[
          Text(t.subNow, style: TextStyle(fontSize: 13, color: c.soft)),
          const SizedBox(height: 2),
          Row(children: [
            Icon(icon, color: planTint(context, color), size: 26),
            const SizedBox(width: 8),
            // the launch's gift said as the gift, not as Pro (it gives what works today, not all of Pro)
            Flexible(
              child: Text(sub.onLaunch ? t.launchPlanName : planName(t, sub.plan),
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700, color: planTint(context, color))),
            ),
          ]),
        ] else
          Row(children: [
            Icon(Icons.spellcheck_rounded, color: c.primary, size: 24),
            const SizedBox(width: 8),
            Expanded(child: Text(t.modeMemorizeTitle, style: TextStyle(fontSize: 19, fontWeight: FontWeight.w700, color: c.text))),
          ]),
        if (line != null) ...[
          const SizedBox(height: 6),
          // the trial offered: a trial of mistake detection (closed for now: a badge says it is coming)
          sub.plan == 'free'
              ? WithSoonBadge(Text(line, style: TextStyle(fontSize: 14, color: c.soft, height: 1.6)))
              : Text(line, style: TextStyle(fontSize: 14, color: c.soft, height: 1.6)),
        ],
        // the launch's gift does not offer checking while it is closed: nothing said of it there
        if (sub.checks && !(sub.onLaunch && context.talqin.library.mistakesSoon)) ...[
          // closed for now on purpose (the models being improved): coming soon, nothing counted; else what is left
          // (not for Pro: unlimited, as its card below says) and whether the judge answers now
          if (context.talqin.library.mistakesSoon) ...[
            const SizedBox(height: 12),
            Note(kind: NoteKind.info, icon: Icons.spellcheck_rounded, child: Text(t.lessonCheckSoon)),
          ] else ...[
            if (sub.plan != 'pro') ...[
              const SizedBox(height: 14),
              _Left(sub: sub),
            ],
            if (!sub.checkingNow && sub.known) ...[
              const SizedBox(height: 10),
              Note(kind: NoteKind.warn, child: Text(t.subCheckingDown)),
            ],
          ],
        ],
      ]),
    );
  }
}

/// What checking has left: words today or hours this week, a bar, and when it comes back.
class _Left extends StatelessWidget {
  final Subscription sub;
  const _Left({required this.sub});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    final String text, total;
    final double share;
    if (sub.wordsLeft != null && sub.wordsDay != null) {
      text = t.subWordsLeft(sub.wordsLeft!);
      total = t.subOf('${sub.wordsDay}');
      share = sub.wordsDay! > 0 ? sub.wordsLeft! / sub.wordsDay! : 0;
    } else if (sub.hoursLeft != null && sub.hoursWeek != null) {
      text = t.subHoursLeft(hoursText(sub.hoursLeft!));
      total = t.subOf(hoursText(sub.hoursWeek!));
      share = sub.hoursWeek! > 0 ? sub.hoursLeft! / sub.hoursWeek! : 0;
    } else {
      return Text(t.subNoLimit, style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700, color: c.primaryText));
    }
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        Expanded(child: Text(text, style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700, color: c.text))),
        Text(total, style: TextStyle(fontSize: 12.5, color: c.soft)),
      ]),
      const SizedBox(height: 8),
      ClipRRect(
        borderRadius: BorderRadius.circular(99),
        child: LinearProgressIndicator(
            value: share.clamp(0.0, 1.0), minHeight: 8, backgroundColor: c.primarySoft, color: c.primary),
      ),
      const SizedBox(height: 6),
      Text(t.subResets(resetsText(context, sub.resets)), style: TextStyle(fontSize: 12.5, color: c.soft)),
    ]);
  }
}

/// A plan on offer: its name, price, what it opens; "yours", or Subscribe (not in the Google Play build).
class _Offer extends StatelessWidget {
  final PlanOffer offer;
  final bool mine;
  final Quote? quote; // what it costs this reader now (signed in; else the plan's price)
  final bool pay; // payments are taken now (from 2027): Subscribe shown
  const _Offer({required this.offer, required this.mine, this.quote, this.pay = false});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    final o = offer;
    // all it opens, each plan in full (not "+ Basic"): the plans compared at a glance
    // each with whether it is mistake detection (closed for now: a badge says it is coming)
    final lines = [
      if (o.features.contains(Feature.memorization)) (t.featMemorization, false),
      if (o.features.contains(Feature.challenges)) (t.featChallenges, false),
      if (o.wordsDay != null) (t.featWordsDay(o.wordsDay!), true),
      // Pro: said unlimited (the server still counts its hours: mistake detection is not open yet)
      if (o.plan == 'pro')
        (t.featUnlimited, true)
      else if (o.hoursWeek != null)
        (t.featHoursWeek(hoursText(o.hoursWeek!)), true),
      if (o.features.contains(Feature.voiceSession)) (t.featVoiceSession, true),
      if (o.features.contains(Feature.voiceHistory)) (t.featVoiceHistory, true),
      if (o.features.contains(Feature.mistakeStats)) (t.featMistakeStats, true),
      if (o.plan == 'pro') (t.featFuture, false),
    ];
    final look = planLook(o.plan);
    final tint = look == null ? c.text : planTint(context, look.$1);
    final q = quote;
    return SoftCard(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      borderColor: mine ? tint.withValues(alpha: 0.7) : null,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          if (look != null) ...[Icon(look.$2, color: tint, size: 22), const SizedBox(width: 6)],
          Expanded(
            child: Text(planName(t, o.plan), style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: tint)),
          ),
          if (mine)
            Pill(background: c.primarySoft, foreground: c.primaryText, child: Text(t.subYours))
          else if (!playBuild && o.price != null)
            Text(t.subPrice(o.price!), style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: c.primaryText)),
        ]),
        const SizedBox(height: 8),
        for (final (l, mistakes) in lines)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 3),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Icon(Icons.check_circle_rounded, size: 18, color: c.primary),
              const SizedBox(width: 8),
              Expanded(
                child: mistakes
                    ? WithSoonBadge(Text(l, style: TextStyle(fontSize: 13.5, color: c.text, height: 1.5)))
                    : Text(l, style: TextStyle(fontSize: 13.5, color: c.text, height: 1.5)),
              ),
            ]),
          ),
        if (!playBuild && pay) ...[
          // this reader's price now: an upgrade takes the unused days of their plan off it; their own plan, 30 days more
          if (q != null && q.kind != 'new') ...[
            const SizedBox(height: 8),
            Text(
                switch (q.kind) {
                  'upgrade' => q.credit > 0 ? t.subCredit(q.credit) : t.subUpgradeHelp,
                  'extend' => t.subExtendHelp,
                  _ => t.subLaterHelp,
                },
                style: TextStyle(fontSize: 12.5, color: c.soft, height: 1.5)),
          ],
          const SizedBox(height: 10),
          FilledButton(
            style: look == null ? null : FilledButton.styleFrom(backgroundColor: look.$1, foregroundColor: Colors.white),
            onPressed: () => subscribe(context, o.plan),
            child: Text([
              switch (q?.kind ?? (mine ? 'extend' : 'new')) {
                'upgrade' => t.subUpgrade,
                'extend' => t.subExtend,
                'later' => t.subLater,
                _ => t.subSubscribe,
              },
              if (q != null) t.subPay(q.price), // what is paid now, once (not a monthly price)
            ].join(' · ')),
          ),
        ],
      ]),
    );
  }
}


/// Chargily's payment page for [plan] (signed in first); before payments open, says so.
Future<void> subscribe(BuildContext context, String plan) async {
  final t = AppLocalizations.of(context);
  final s = context.talqin;
  void say(String text) => showAlert(text);
  if (!s.account.signedIn) {
    context.push('/account');
    return;
  }
  final token = await s.account.token();
  if (!context.mounted || token == null) return;
  try {
    final (status, json) = await s.library.api.send('POST', '/v1/billing/checkout',
        token: token,
        body: {'plan': plan, 'back': 'https://talqin.app/plans', 'locale': Localizations.localeOf(context).languageCode});
    if (!context.mounted) return;
    final url = json is Map ? json['url'] : null;
    if (status == 200 && url is String) {
      await openLink(context, url); // back in the app, its plan is asked again (services.dart)
    } else {
      say(t.subPaySoon);
    }
  } on Object {
    if (context.mounted) say(t.errorConnect);
  }
}
