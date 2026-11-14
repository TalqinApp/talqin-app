// The reader's plan: which one, until when (or the trial), how much mistake checking is left and when it comes back;
// then the plans and what each opens, with their prices and Subscribe (not in the Google Play build: there, the plans
// are chosen on talqin.app, said without a link). Subscribe opens Chargily's payment page (talqin-api billing.py);
// back in the app, the plan is asked again. Pro: the way to the saved mistakes.
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../data/subscription.dart';
import '../../l10n/app_localizations.dart';
import '../../services.dart';
import '../links.dart';
import '../plan_ui.dart';
import '../theme.dart';
import '../widgets/common.dart';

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
        ]),
        body: ListenableBuilder(
          listenable: Listenable.merge([s.account, s.subscription]),
          builder: (context, _) {
            final sub = s.subscription;
            return ListView(
              padding: EdgeInsets.fromLTRB(16, 4, 16, 28 + MediaQuery.paddingOf(context).bottom),
              children: [
                if (!s.account.signedIn)
                  StartCard(
                      icon: Icons.person_rounded,
                      title: t.signIn,
                      subtitle: t.subSignIn,
                      onTap: () => context.push('/account'))
                else
                  _Now(sub: sub),
                SectionLabel(t.subPlans),
                for (final o in sub.offers) ...[
                  _Offer(offer: o, mine: o.plan == sub.plan),
                  const SizedBox(height: 10),
                ],
                if (playBuild) Note(kind: NoteKind.info, child: Text(t.subOnWebsite)),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// The reader's plan now: its name, its end or the trial, what checking has left.
class _Now extends StatelessWidget {
  final Subscription sub;
  const _Now({required this.sub});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    final String? line = switch (sub.plan) {
      'trial' => t.subTrialLeft(sub.trialDaysLeft),
      'free' => sub.trialAvailable ? t.subTrialOffer(sub.trialDays, sub.trialWords ?? 100) : t.subTrialOver,
      _ => sub.ends != null ? t.subUntil(dayText(context, sub.ends!, year: true)) : null,
    };
    return SoftCard(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(t.subNow, style: TextStyle(fontSize: 13, color: c.soft)),
        const SizedBox(height: 2),
        Row(children: [
          Icon(Icons.workspace_premium_rounded, color: c.primary, size: 26),
          const SizedBox(width: 8),
          Text(planName(t, sub.plan), style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700, color: c.text)),
        ]),
        if (line != null) ...[
          const SizedBox(height: 6),
          Text(line, style: TextStyle(fontSize: 14, color: c.soft, height: 1.6)),
        ],
        if (sub.checks) ...[
          const SizedBox(height: 14),
          _Left(sub: sub),
          if (!sub.checkingNow && sub.known) ...[
            const SizedBox(height: 10),
            Note(kind: NoteKind.warn, child: Text(t.subCheckingDown)),
          ],
        ],
        if (sub.has(Feature.voiceHistory)) ...[
          const SizedBox(height: 14),
          OutlinedButton.icon(
            onPressed: () => context.push('/mistakes'),
            icon: const Icon(Icons.history_rounded),
            label: Text(t.mistakesTitle),
          ),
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
  const _Offer({required this.offer, required this.mine});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    final o = offer;
    final lines = [
      if (o.plan == 'basic') t.featMemorization,
      if (o.wordsDay != null) t.featWordsDay(o.wordsDay!),
      if (o.hoursWeek != null) t.featHoursWeek(hoursText(o.hoursWeek!)),
      if (o.features.contains(Feature.voiceSession)) t.featVoiceSession,
      if (o.features.contains(Feature.voiceHistory)) t.featVoiceHistory,
      if (o.features.contains(Feature.mistakeStats)) t.featMistakeStats,
      if (o.plan != 'basic') t.featFirst,
    ];
    return SoftCard(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      borderColor: mine ? c.primary.withValues(alpha: 0.6) : null,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(
            child: Text(planName(t, o.plan), style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: c.text)),
          ),
          if (mine)
            Pill(background: c.primarySoft, foreground: c.primaryText, child: Text(t.subYours))
          else if (!playBuild && o.price != null)
            Text(t.subPrice(o.price!), style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: c.primaryText)),
        ]),
        if (o.plan != 'basic')
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Text('+ ${planName(t, o.plan == 'pro' ? 'medium' : 'basic')}',
                style: TextStyle(fontSize: 12, color: c.soft)),
          ),
        const SizedBox(height: 8),
        for (final l in lines)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 3),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Icon(Icons.check_circle_rounded, size: 18, color: c.primary),
              const SizedBox(width: 8),
              Expanded(child: Text(l, style: TextStyle(fontSize: 13.5, color: c.text, height: 1.5))),
            ]),
          ),
        if (!playBuild && !mine) ...[
          const SizedBox(height: 10),
          FilledButton(onPressed: () => subscribe(context, o.plan), child: Text(t.subSubscribe)),
        ],
      ]),
    );
  }
}


/// Chargily's payment page for [plan] (signed in first); before payments open, says so.
Future<void> subscribe(BuildContext context, String plan) async {
  final t = AppLocalizations.of(context);
  final s = context.talqin;
  void say(String text) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text)));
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
