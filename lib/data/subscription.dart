// The reader's plan (GET /v1/me/plan, talqin-api plans.py): Free, the trial, Basic, Medium or Pro; what it opens
// (memorization plans, streaks, statistics, mistake checking, the reader's own voice, the saved mistakes), how much
// checking is left (words today, or hours this week) and when it comes back. The server decides; the app shows and
// locks what it says. Asked at sign-in, at each start, back in the app, after a checking recitation and on "refresh";
// the last answer is kept for the next start (with no internet). Not signed in: Free, without the trial.
// The launch (until 2027): Pro is free for the readers who ask for it on talqin.app/free; payments start in 2027.
// Once it is over (the staff ended it on the dashboard, or its date passed), the readers who had it are told once
// (launch_ended.dart), in the staff's words.
import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../platform/store.dart';
import 'account.dart';
import 'api.dart';

/// What a plan can open (the server's names).
abstract final class Feature {
  static const wird = 'wird'; // the daily wird: every plan, Free too
  static const memorization = 'memorization';
  static const streaks = 'streaks'; // the day streaks (with the statistics)
  static const statistics = 'statistics';
  static const checking = 'checking';
  static const voiceSession = 'voice_session'; // the reader's own voice for a tapped word, this recitation
  static const mistakeStats = 'mistake_stats'; // the saved mistakes (as text, no audio) and their statistics
  static const challenges = 'challenges'; // تحدّيات الحفظ, the memorization games (from Basic)
}

/// A plan on offer (GET /v1/plans).
class PlanOffer {
  final String plan; // basic, medium, pro
  final int? price; // dinars a month
  final int? wordsDay;
  final double? hoursWeek;
  final List<String> features;
  const PlanOffer(this.plan, this.price, this.wordsDay, this.hoursWeek, this.features);

  factory PlanOffer.fromJson(Map<String, dynamic> j) => PlanOffer(j['plan'] as String, (j['price'] as num?)?.toInt(),
      (j['words_day'] as num?)?.toInt(), (j['hours_week'] as num?)?.toDouble(), (j['features'] as List).cast<String>());
}

/// What paying for a plan now costs the reader and gives (GET /v1/billing/quotes): [kind] new (from now), extend (the
/// same plan: 30 days more after), upgrade (a higher plan: from now, [credit] dinars of the unused days off the price),
/// later (a lower plan: after the higher one).
class Quote {
  final String plan, kind;
  final int price, credit;
  final DateTime? starts, ends;
  const Quote(this.plan, this.kind, this.price, this.credit, this.starts, this.ends);

  factory Quote.fromJson(Map<String, dynamic> j) => Quote(
      j['plan'] as String,
      j['kind'] as String? ?? 'new',
      (j['price'] as num?)?.toInt() ?? 0,
      (j['credit'] as num?)?.toInt() ?? 0,
      DateTime.tryParse(j['starts'] as String? ?? '')?.toLocal(),
      DateTime.tryParse(j['ends'] as String? ?? '')?.toLocal());
}

/// The launch's end, and the page where readers ask for its free Pro, when the server cannot be asked yet.
final launchEnds = DateTime(2027);

/// What the plans are when the server cannot be asked yet (the same as its settings).
const defaultOffers = [
  PlanOffer('basic', 350, 100, null, [
    Feature.wird, Feature.memorization, Feature.streaks, Feature.statistics, Feature.checking, Feature.challenges, //
  ]),
  PlanOffer('medium', 750, null, 5, [
    Feature.wird, Feature.memorization, Feature.streaks, Feature.statistics, Feature.checking, Feature.challenges,
    Feature.voiceSession, //
  ]),
  PlanOffer('pro', 900, null, 12, [
    Feature.wird, Feature.memorization, Feature.streaks, Feature.statistics, Feature.checking, Feature.challenges,
    Feature.voiceSession, Feature.mistakeStats, //
  ]),
];

class Subscription extends ChangeNotifier {
  final Account account;
  final Api Function() api; // the API's address can change in the settings
  final Store _store;
  final bool enabled; // false: never asked (the screen tests)

  String plan = 'free'; // free, trial, basic, medium, pro
  String? source; // a paid or given plan's: chargily, staff, launch (the launch's free Pro, nothing else giving it)
  DateTime? ends; // a paid or given plan's end; the trial's end on the trial
  bool trialAvailable = false; // never tried: the trial starts with the first checking recitation
  int trialDaysLeft = 0;
  Set<String> features = {};
  int? wordsDay; // the limits; null: not counted (or no checking)
  double? hoursWeek;
  int wordsToday = 0;
  double hoursUsed = 0;
  int? wordsLeft; // what is left; null: not counted
  double? hoursLeft;
  DateTime? resets; // when what is used comes back
  bool checkingNow = false; // the judge answers now
  bool known = false; // an answer came (now, or kept from before)
  List<PlanOffer> offers = defaultOffers;
  Map<String, Quote> quotes = {}; // each plan's price for this reader now (signed in)
  int trialDays = 0; // 0: no trial now (it comes with payments: the server says)
  int? trialWords = 100;
  DateTime launchUntil = launchEnds; // the launch: Pro free for those who ask, until then (GET /v1/plans)
  bool launchOpen = true; // still given to those who ask
  bool launchGiven = false; // this reader asked for it (and has it until launchUntil, or until the staff end it)
  String? launchEnded; // the launch is over: when, as the server says it (the same each time: told once)
  Map<String, String> launchTitle = {}, launchMessage = {}; // what to tell those who had its gift then, by language
  bool live = false; // the reader's plan as the server said it since the app opened (not the one kept from before)
  bool payOpen = false; // payments taken now (from 2027)

  String? _uid;
  Future<void>? _asking;

  Subscription(this.account, this.api, {Store? store, this.enabled = true}) : _store = store ?? Store.app('plan') {
    account.addListener(_follow);
    _follow();
  }

  bool has(String feature) => features.contains(feature);
  bool get checks => has(Feature.checking);

  /// The launch now: Pro free for those who ask (and the line full more often: it is free).
  bool get launchOn => launchOpen && DateTime.now().isBefore(launchUntil);

  /// The reader's plan is the launch's free Pro.
  bool get onLaunch => source == 'launch' && plan != 'free';

  /// The launch is over and this reader had its gift: to be told (once), as the server says it now.
  bool get launchEndToTell => live && launchGiven && launchEnded != null;

  /// Checking used up until [resets] (words today, or hours this week).
  bool get usedUp => (wordsLeft != null && wordsLeft! <= 0) || (hoursLeft != null && hoursLeft! <= 0.001);

  void _follow() {
    final uid = account.uid;
    if (uid == _uid) return;
    _uid = uid;
    _clear();
    notifyListeners();
    if (uid != null) {
      _read(uid).then((_) => refresh());
    } else {
      _offers();
    }
  }

  void _clear() {
    quotes = {};
    plan = 'free';
    source = null;
    launchGiven = false;
    live = false;
    ends = null;
    trialAvailable = false;
    trialDaysLeft = 0;
    features = {};
    wordsDay = hoursWeek = null;
    wordsToday = 0;
    hoursUsed = 0;
    wordsLeft = hoursLeft = null;
    resets = null;
    checkingNow = false;
    known = false;
  }

  /// Asks the server again (one at a time).
  Future<void> refresh() => _asking ??= _ask().whenComplete(() => _asking = null);

  Future<void> _ask() async {
    if (!enabled) return;
    unawaited(_offers());
    final uid = _uid;
    final token = await account.token();
    if (uid == null || token == null) return;
    try {
      final (status, json) = await api().send('GET', '/v1/me/plan', token: token);
      if (status != 200 || json is! Map<String, dynamic> || _uid != uid) return;
      live = true;
      apply(json);
      await _store.write(_name(uid), jsonEncode(json));
      final (qs, qj) = await api().send('GET', '/v1/billing/quotes', token: token);
      if (qs == 200 && qj is Map<String, dynamic> && _uid == uid) {
        quotes = {
          for (final q in (qj['quotes'] as List? ?? const []).cast<Map<String, dynamic>>()) q['plan'] as String: Quote.fromJson(q),
        };
        notifyListeners();
      }
    } on Object catch (e) {
      debugPrint('plan: not asked now ($e)');
    }
  }

  Future<void> _offers() async {
    if (!enabled) return;
    try {
      final j = await api().getJson('/v1/plans') as Map<String, dynamic>;
      offers = [for (final p in j['plans'] as List) PlanOffer.fromJson(p as Map<String, dynamic>)];
      final trial = j['trial'] as Map<String, dynamic>?;
      trialDays = (trial?['days'] as num?)?.toInt() ?? trialDays;
      trialWords = (trial?['words_day'] as num?)?.toInt() ?? trialWords;
      _launch(j['launch']);
      payOpen = (j['payments'] as Map?)?['open'] == true;
      notifyListeners();
    } on Object catch (e) {
      debugPrint('plans: not asked now ($e)');
    }
  }

  /// The launch's free Pro, asked for here in the app (POST /v1/me/launch): 'given' (the reader's plan as it is now),
  /// 'over' (the launch has ended), or null (not now: signed out, or no internet).
  Future<String?> askLaunch() async {
    final uid = _uid, token = await account.token();
    if (!enabled || uid == null || token == null) return null;
    try {
      final (status, json) = await api().send('POST', '/v1/me/launch', token: token);
      if (status == 410) {
        launchOpen = false;
        notifyListeners();
        return 'over';
      }
      if (status != 200 || json is! Map<String, dynamic> || _uid != uid) return null;
      live = true;
      apply(json);
      await _store.write(_name(uid), jsonEncode(json));
      return 'given';
    } on Object catch (e) {
      debugPrint('launch: not asked now ($e)');
      return null;
    }
  }

  /// GET /v1/me/plan's answer.
  @visibleForTesting
  void apply(Map<String, dynamic> j) {
    DateTime? time(Object? s) => s is String ? DateTime.tryParse(s)?.toLocal() : null;
    final trial = j['trial'] as Map<String, dynamic>? ?? const {};
    final limits = j['limits'] as Map<String, dynamic>?;
    final used = j['used'] as Map<String, dynamic>? ?? const {};
    final left = j['left'] as Map<String, dynamic>?;
    plan = j['plan'] as String? ?? 'free';
    source = j['source'] as String?;
    ends = time(j['ends']);
    _launch(j['launch']);
    launchGiven = (j['launch'] as Map?)?['given'] == true;
    trialAvailable = trial['available'] == true;
    trialDaysLeft = (trial['days_left'] as num?)?.toInt() ?? 0;
    features = {...(j['features'] as List? ?? const []).cast<String>()};
    wordsDay = (limits?['words_day'] as num?)?.toInt();
    hoursWeek = (limits?['hours_week'] as num?)?.toDouble();
    wordsToday = (used['words_today'] as num?)?.toInt() ?? 0;
    hoursUsed = (used['hours_week'] as num?)?.toDouble() ?? 0;
    wordsLeft = (left?['words'] as num?)?.toInt();
    hoursLeft = (left?['hours'] as num?)?.toDouble();
    resets = time(j['resets']);
    checkingNow = j['checking_now'] == true;
    known = true;
    notifyListeners();
  }

  /// The launch as the server says it: {plan, until, open, ended, notice: {title: {ar, en}, message: {ar, en}}}.
  void _launch(Object? l) {
    if (l is! Map) return;
    Map<String, String> texts(Object? m) =>
        m is Map ? {for (final e in m.entries) if (e.value is String) '${e.key}': e.value as String} : const {};
    launchUntil = DateTime.tryParse(l['until'] as String? ?? '')?.toLocal() ?? launchUntil;
    launchOpen = l['open'] != false;
    launchEnded = l['ended'] is String ? l['ended'] as String : null;
    final notice = l['notice'] is Map ? l['notice'] as Map : const {};
    launchTitle = texts(notice['title']);
    launchMessage = texts(notice['message']);
  }

  /// For the screen pictures: not known again (as before any answer).
  @visibleForTesting
  void debugUnknown() {
    _clear();
    notifyListeners();
  }

  /// A checking recitation used [words] and [seconds]: what is left goes down until the server's next answer.
  void spent(int words, double seconds) {
    if (words == 0 && seconds == 0) return;
    if (wordsLeft != null) wordsLeft = (wordsLeft! - words).clamp(0, 1 << 30);
    if (hoursLeft != null) hoursLeft = (hoursLeft! - seconds / 3600).clamp(0, double.infinity);
    wordsToday += words;
    hoursUsed += seconds / 3600;
    notifyListeners();
  }

  Future<void> _read(String uid) async {
    try {
      final text = await _store.read(_name(uid));
      if (text != null && _uid == uid && !known) {
        apply(jsonDecode(text) as Map<String, dynamic>);
        checkingNow = false; // not known now
        notifyListeners();
      }
    } on Object catch (e) {
      debugPrint('plan: could not read ($e)');
    }
  }

  /// The account [uid] was deleted.
  Future<void> forget(String uid) async {
    try {
      await _store.remove(_name(uid));
    } on Object catch (e) {
      debugPrint('plan: $e');
    }
  }

  String _name(String uid) => '${safeName(uid)}.json';

  @override
  void dispose() {
    account.removeListener(_follow);
    super.dispose();
  }
}
