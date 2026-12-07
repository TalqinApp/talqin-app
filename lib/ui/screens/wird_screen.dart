// The daily wird: today's progress toward the goal (or marked done by the reader, read without the app listening), the
// statistics locked for Free (to the plans), the goal (minutes, pages or ayahs a day: a few to choose from, or their
// own number) and the reminder. For a signed-in reader (a guest is asked to sign in). On the dashboard, WirdCard shows
// today's progress.
import 'package:app_settings/app_settings.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show FilteringTextInputFormatter;
import 'package:go_router/go_router.dart';

import '../../app.dart' show quranAddress;
import '../../data/stats.dart';
import '../../data/wird.dart';
import '../../l10n/app_localizations.dart';
import '../../services.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/stats_charts.dart';
import '../../data/subscription.dart';
import '../../data/salah.dart' show SalahRemind;
import '../plan_ui.dart';
import '../salah_remind.dart';
import '../widgets/alert.dart';
import 'stats_screen.dart' show SignInFirst, StatsSummary;

/// A time of day (minutes since midnight) as the phone shows it, in Latin digits as the rest of the app: 8:00 PM.
String timeText(BuildContext context, int minute) {
  final s = MaterialLocalizations.of(context).formatTimeOfDay(TimeOfDay(hour: minute ~/ 60, minute: minute % 60));
  return s.replaceAllMapped(RegExp('[٠-٩]'), (m) => '${m[0]!.codeUnitAt(0) - 0x0660}');
}

class WirdScreen extends StatefulWidget {
  final bool toReminder; // opened for the wird's reminder (from the settings): scrolled to it
  const WirdScreen({super.key, this.toReminder = false});

  @override
  State<WirdScreen> createState() => _WirdScreenState();
}

class _WirdScreenState extends State<WirdScreen> {
  final _reminder = GlobalKey();
  final _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    if (widget.toReminder) WidgetsBinding.instance.addPostFrameCallback((_) => _toReminder());
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  /// To the reminder (near the page's end): built only once near, so the list goes to its end first.
  Future<void> _toReminder() async {
    if (!mounted || !_scroll.hasClients) return;
    if (_reminder.currentContext == null) {
      await _scroll.animateTo(_scroll.position.maxScrollExtent,
          duration: const Duration(milliseconds: 400), curve: Curves.easeInOutCubic);
      await Future<void>.delayed(const Duration(milliseconds: 50));
    }
    final at = _reminder.currentContext;
    if (at != null && at.mounted) {
      await Scrollable.ensureVisible(at,
          alignment: 1, duration: const Duration(milliseconds: 350), curve: Curves.easeInOutCubic);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final s = context.talqin;
    return Backdrop(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(title: Text(t.wirdTitle), actions: const [HomeButton()]),
        body: ListenableBuilder(
          listenable: Listenable.merge([s.account, s.wird, s.activity, s.library, s.subscription]),
          builder: (context, _) {
            if (!s.account.signedIn) {
              return SignInFirst(icon: Icons.flag_rounded, title: t.wirdTitle, text: t.homeSignInHelp);
            }
            if (isLocked(s, Feature.wird)) {
              return LockedPage(icon: Icons.flag_rounded, title: t.wirdTitle, text: t.lockedMemorization);
            }
            final st = s.wird.stats;
            if (st == null) return const SizedBox.shrink();
            final ready = s.activity.statsReady; // a long history being added up: a dot for today's part meanwhile
            final g = s.wird.goal;
            return MoreBelow.list(
              controller: _scroll,
              padding: EdgeInsets.fromLTRB(16, 4, 16, 28 + MediaQuery.paddingOf(context).bottom),
              children: [
                if (g != null && !ready)
                  const Padding(
                      padding: EdgeInsets.symmetric(vertical: 40), child: Center(child: LoadingDot(size: 12))),
                if (g != null && ready) ...[
                  _Today(goal: g, stats: st),
                  // Free: the statistics there to have (locked, a tap shows the plans); with them, nothing here (the
                  // wird is today's goal and its reminder)
                  if (isLocked(s, Feature.statistics)) ...[
                    const SizedBox(height: 12),
                    const StatsSummary(),
                  ],
                ],
                SectionLabel(g == null ? t.wirdPick : t.wirdGoal),
                const _Goal(),
                if (g != null) ...[
                  if (!kIsWeb) ...[
                    // a browser cannot remind
                    SectionLabel(t.wirdRemind),
                    RemindCard(
                      key: _reminder,
                      kind: 'wird',
                      onSalah: t.wirdRemindSalah,
                      listenable: s.wird,
                      at: () => s.wird.remindAt,
                      defaultAt: Wird.defaultRemindAt,
                      off: t.wirdRemind,
                      on: t.wirdRemindHelp,
                      set: (at) => s.wird.remindAt = at,
                    ),
                  ],
                  const SizedBox(height: 12),
                  Center(
                    child: TextButton.icon(
                      style: TextButton.styleFrom(foregroundColor: context.colors.danger),
                      onPressed: () => s.wird.goal = null,
                      icon: const Icon(Icons.flag_outlined, size: 19),
                      label: Text(t.wirdStop),
                    ),
                  ),
                ],
              ],
            );
          },
        ),
      ),
    );
  }
}

/// Today's progress: a ring, how much of the goal, and a way back to reciting.
class _Today extends StatelessWidget {
  final WirdGoal goal;
  final Stats stats;
  const _Today({required this.goal, required this.stats});

  @override
  Widget build(BuildContext context) {
    final s = context.talqin;
    return ListenableBuilder(
        listenable: Listenable.merge([s.settings, s.activity, s.library, s.wird]),
        builder: (context, _) => _build(context));
  }

  Widget _build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    final s = context.talqin;
    final today = stats.today, day = stats.day(today);
    final done = s.wird.met(today, day);
    final byHand = done && !goal.met(day); // done only as the reader marked it
    return SoftCard(
      padding: const EdgeInsets.fromLTRB(18, 22, 18, 18),
      child: Column(children: [
        ProgressRing(
          share: s.wird.share(today, day),
          size: 150,
          stroke: 12,
          child: done
              ? Icon(Icons.check_rounded, size: 64, color: c.primary)
              : Column(mainAxisSize: MainAxisSize.min, children: [
                  Text(doneNumber(goal, day),
                      style: TextStyle(fontSize: 40, fontWeight: FontWeight.w700, color: c.text, height: 1.1)),
                  Text('/ ${goal.amount}', textDirection: TextDirection.ltr, style: TextStyle(fontSize: 14, color: c.soft)),
                ]),
        ),
        const SizedBox(height: 14),
        Text(byHand ? t.wirdMarkedToday : (done ? t.wirdDoneToday : progressText(t, goal, day)),
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: done ? c.primaryText : c.text)),
        const SizedBox(height: 16),
        FilledButton.icon(
          onPressed: () => context.go(quranAddress(word: s.settings.lastWord ?? s.library.index?.startWord(1, 1))),
          icon: const Icon(Icons.menu_book_rounded),
          label: Text(t.wirdContinue),
        ),
        // read without the app listening: marked done by the reader (and taken back)
        if (!done) ...[
          const SizedBox(height: 16),
          Text(t.wirdMarkHint, textAlign: TextAlign.center, style: TextStyle(fontSize: 13, color: c.soft)),
          const SizedBox(height: 6),
          OutlinedButton.icon(
            onPressed: () => s.wird.mark(today, true),
            icon: const Icon(Icons.task_alt_rounded),
            label: Text(t.wirdMark),
          ),
        ] else if (byHand) ...[
          const SizedBox(height: 6),
          TextButton(onPressed: () => s.wird.mark(today, false), child: Text(t.wirdUnmark)),
        ],
      ]),
    );
  }
}

/// The goal: minutes, pages, ayahs, hizbs or juz, and how many each day.
class _Goal extends StatefulWidget {
  const _Goal();

  @override
  State<_Goal> createState() => _GoalState();
}

class _GoalState extends State<_Goal> {
  late WirdKind _kind = context.talqin.wird.goal?.kind ?? WirdKind.minutes;

  /// The reader's own number of the kind shown ([now]: theirs already), asked for; the goal once given.
  Future<void> _own(int? now) async {
    final s = context.talqin;
    final index = s.library.index;
    final ayahs = index == null
        ? 6214 // Warsh's
        : [for (var i = 1; i <= index.surahCount; i++) index.ayahCount(i)].fold(0, (a, b) => a + b);
    final most = WirdGoal.most(_kind, pages: index?.pageCount ?? 604, ayahs: ayahs);
    final n = await showDialog<int>(context: context, builder: (_) => _OwnGoal(kind: _kind, most: most, now: now));
    if (n != null && mounted) s.wird.goal = WirdGoal(_kind, n);
  }

  @override
  Widget build(BuildContext context) {
    final s = context.talqin;
    // listened to here: this widget is const in its parent, so it is not built again with it
    return ListenableBuilder(listenable: Listenable.merge([s.wird, s.library]), builder: (context, _) => _build(context));
  }

  Widget _build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    final s = context.talqin;
    final goal = s.wird.goal;
    final pages = s.library.index?.pageCount ?? 604;
    final khatma = goal != null && goal.kind == _kind ? goal.khatmaDays(pages) : null;
    return SoftCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        SegmentedButton<WirdKind>(
          showSelectedIcon: false,
          style: SegmentedButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 2)),
          segments: [
            // each on one line: a narrow phone makes the word a little smaller, never cuts it in two
            for (final (k, label) in [
              (WirdKind.minutes, t.statsTime),
              (WirdKind.pages, t.statsPages),
              (WirdKind.ayahs, t.statsAyahs),
              (WirdKind.hizbs, t.statsByHizb),
              (WirdKind.juzs, t.statsByJuz),
            ])
              ButtonSegment(
                  value: k, label: FittedBox(fit: BoxFit.scaleDown, child: Text(label, maxLines: 1, softWrap: false))),
          ],
          selected: {_kind},
          onSelectionChanged: (v) => setState(() => _kind = v.first),
        ),
        const SizedBox(height: 14),
        Wrap(spacing: 8, runSpacing: 8, children: [
          for (final n in WirdGoal.choices[_kind]!) ...[
            ChoiceChip(
              label: Text(goalText(t, WirdGoal(_kind, n))),
              selected: goal == WirdGoal(_kind, n),
              showCheckmark: false,
              // chosen: the green of a choice, as the kinds above
              selectedColor: c.primarySoft,
              side: BorderSide(color: goal == WirdGoal(_kind, n) ? c.primary : c.line),
              labelStyle: TextStyle(
                  fontWeight: FontWeight.w700, color: goal == WirdGoal(_kind, n) ? c.primaryText : c.soft),
              onSelected: (_) => s.wird.goal = WirdGoal(_kind, n),
            ),
          ],
          // the reader's own number: chosen, it shows (a tap changes it)
          if (goal != null && goal.kind == _kind && !WirdGoal.choices[_kind]!.contains(goal.amount))
            ChoiceChip(
              avatar: Icon(Icons.edit_rounded, size: 16, color: c.primaryText),
              label: Text(goalText(t, goal)),
              selected: true,
              showCheckmark: false,
              selectedColor: c.primarySoft,
              side: BorderSide(color: c.primary),
              labelStyle: TextStyle(fontWeight: FontWeight.w700, color: c.primaryText),
              onSelected: (_) => _own(goal.amount),
            )
          else
            ActionChip(
              avatar: Icon(Icons.edit_rounded, size: 16, color: c.soft),
              label: Text(t.wirdCustom),
              side: BorderSide(color: c.line),
              labelStyle: TextStyle(fontWeight: FontWeight.w700, color: c.soft),
              onPressed: () => _own(null),
            ),
        ]),
        // pages, hizbs or juz: how often that makes a khatma
        if (khatma case final days?) ...[
          const SizedBox(height: 12),
          Row(children: [
            Icon(Icons.auto_stories_outlined, size: 17, color: c.primary),
            const SizedBox(width: 6),
            Expanded(
              child: Text(t.wirdKhatma(days), style: TextStyle(fontSize: 13, color: c.soft)),
            ),
          ]),
        ],
      ]),
    );
  }
}

/// A reminder each day (the wird's, the lessons'): a switch (on: the notifications asked for), at a time or by the
/// prayers (salah_remind.dart: the town, which prayers, how long from the adhan), and when they do not come: the
/// phone's own settings for the app's notifications, or for its work in the background.
class RemindCard extends StatefulWidget {
  final String kind; // 'wird', 'lessons' (its choice by the prayers: Settings.remindSalah)
  final Listenable listenable; // told when the time changes
  final int? Function() at; // minute of the day, or null: off
  final int defaultAt; // turned on: this time
  final String off; // the switch's line while off
  final String Function(String time) on; // ...and on, with its time
  final String Function(String when, String prayers) onSalah; // ...by the prayers
  final ValueChanged<int?> set;
  const RemindCard(
      {super.key,
      required this.kind,
      required this.listenable,
      required this.at,
      required this.defaultAt,
      required this.off,
      required this.on,
      required this.onSalah,
      required this.set});

  @override
  State<RemindCard> createState() => _RemindCardState();
}

class _RemindCardState extends State<RemindCard> {
  late Future<bool> _allowed = context.talqin.reminders.allowed();
  late final AppLifecycleListener _life;

  @override
  void initState() {
    super.initState();
    // back from the phone's settings: allowed now?
    _life = AppLifecycleListener(onResume: () {
      if (mounted) setState(() => _allowed = context.talqin.reminders.allowed());
    });
  }

  @override
  void dispose() {
    _life.dispose();
    super.dispose();
  }

  Future<void> _turn(bool on) async {
    final s = context.talqin;
    final t = AppLocalizations.of(context);
    if (!on) {
      widget.set(null);
      return;
    }
    final ok = await s.reminders.allow();
    if (!mounted) return;
    setState(() => _allowed = Future.value(ok));
    if (!ok) {
      showAlert(t.wirdRemindDenied);
      return;
    }
    widget.set(widget.at() ?? widget.defaultAt);
  }

  /// At a time, or by the prayers (their town asked first, if not known yet).
  Future<void> _way(bool salah) async {
    final s = context.talqin.settings;
    if (!salah) {
      s.setRemindSalah(widget.kind, null);
      return;
    }
    if (s.prayerPlace == null) {
      final p = await showPlaceSheet(context);
      if (p == null || !mounted) return;
      s.prayerPlace = p;
    }
    s.setRemindSalah(widget.kind, SalahRemind.all);
  }

  Future<void> _pickTime() async {
    final at = widget.at() ?? widget.defaultAt;
    final picked = await showTimePicker(context: context, initialTime: TimeOfDay(hour: at ~/ 60, minute: at % 60));
    if (picked != null) widget.set(picked.hour * 60 + picked.minute);
  }

  @override
  Widget build(BuildContext context) =>
      ListenableBuilder(
          listenable: Listenable.merge([widget.listenable, context.talqin.settings]),
          builder: (context, _) => _build(context));

  Widget _build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    final at = widget.at();
    final salah = at == null ? null : context.talqin.settings.remindSalah(widget.kind);
    return SoftCard(
      padding: const EdgeInsets.fromLTRB(14, 12, 10, 12),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(color: c.primarySoft, borderRadius: BorderRadius.circular(11)),
            child: Icon(Icons.notifications_active_outlined, size: 19, color: c.primary),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
                at == null
                    ? widget.off
                    : salah != null
                        ? widget.onSalah(offsetText(t, salah.offset), prayersText(t, salah.prayers))
                        : widget.on(timeText(context, at)),
                style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700, color: c.text, height: 1.4)),
          ),
          Switch(value: at != null, onChanged: _turn),
        ]),
        if (at != null) ...[
          Divider(height: 22, color: c.line),
          // at a time, or by the prayers
          SegmentedButton<bool>(
            segments: [
              ButtonSegment(value: false, icon: const Icon(Icons.schedule_rounded, size: 18), label: Text(t.remindByTime)),
              ButtonSegment(value: true, icon: const Icon(Icons.mosque_outlined, size: 18), label: Text(t.remindBySalah)),
            ],
            selected: {salah != null},
            showSelectedIcon: false,
            onSelectionChanged: (v) => _way(v.first),
          ),
          const SizedBox(height: 12),
          if (salah != null)
            SalahRemindPart(kind: widget.kind, remind: salah)
          else
            Row(children: [
              const SizedBox(width: 4),
              Expanded(child: Text(t.wirdRemindTime, style: TextStyle(fontSize: 14, color: c.text))),
              OutlinedButton.icon(
                onPressed: _pickTime,
                icon: const Icon(Icons.schedule_rounded, size: 18),
                label: Text(timeText(context, at)),
              ),
            ]),
          const SizedBox(height: 10),
          // not allowed: the app's notification settings; else, if they do not come: its work in the background
          FutureBuilder<bool>(
            future: _allowed,
            builder: (context, allowed) => allowed.data == false
                ? Note(
                    kind: NoteKind.danger,
                    action: TextButton.icon(
                      onPressed: () => AppSettings.openAppSettings(type: AppSettingsType.notification),
                      icon: const Icon(Icons.notifications_rounded, size: 18),
                      label: Text(t.openNotificationSettings),
                    ),
                    child: Text(t.wirdRemindDenied))
                : Note(
                    kind: NoteKind.info,
                    action: TextButton.icon(
                      onPressed: () => AppSettings.openAppSettings(type: AppSettingsType.batteryOptimization),
                      icon: const Icon(Icons.battery_saver_rounded, size: 18),
                      label: Text(t.openBatterySettings),
                    ),
                    child: Text(t.wirdBattery, style: const TextStyle(fontSize: 13))),
          ),
        ],
      ]),
    );
  }
}

/// On the dashboard: today's wird (or a way to choose one), for a signed-in reader; nothing for a guest.
class WirdCard extends StatelessWidget {
  final bool compact; // a small tile (DashTile.compact)
  const WirdCard({super.key, this.compact = false});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    final s = context.talqin;
    return ListenableBuilder(
      listenable: Listenable.merge([s.account, s.wird, s.activity, s.subscription]),
      builder: (context, _) {
        final g = s.wird.goal, st = s.wird.stats;
        if (!s.account.signedIn) {
          // a guest: what a wird is, and the account page (a wird needs one)
          return DashTile(
              compact: compact,
              leading: TileIcon(Icons.flag_rounded, size: compact ? 36 : 46),
              title: compact ? t.wirdShort : t.wirdPick,
              subtitle: Text(compact ? t.wirdPickShort : t.wirdPickHelp),
              onTap: () => context.push('/account'));
        }
        if (isLocked(s, Feature.wird)) {
          return LockedCard(
              icon: Icons.flag_rounded,
              title: compact ? t.wirdShort : t.wirdTitle,
              help: compact ? t.wirdPickShort : t.wirdPickHelp,
              compact: compact);
        }
        final ready = st != null && s.activity.statsReady; // a long history being added up: a dot meanwhile
        final day = st?.day(st.today);
        final done = ready && g != null && s.wird.met(st.today, day!);
        return DashTile(
          compact: compact,
          onTap: () => context.push('/wird'),
          leading: g == null
              ? TileIcon(Icons.flag_rounded, size: compact ? 36 : 46)
              : ProgressRing(
                  share: ready ? s.wird.share(st.today, day!) : 0,
                  size: compact ? 38 : 46,
                  stroke: compact ? 4 : 5,
                  child: !ready
                      ? const LoadingDot()
                      : done
                          ? Icon(Icons.check_rounded, size: compact ? 19 : 22, color: c.primary)
                          : Text(doneNumber(g, day!),
                              style: TextStyle(fontSize: compact ? 11.5 : 13, fontWeight: FontWeight.w700, color: c.text)),
                ),
          title: compact ? t.wirdShort : (g == null ? t.wirdPick : t.wirdTitle),
          subtitle: Pending(
            ready: ready || g == null,
            dot: false,
            child: Text(
                g == null
                    ? (compact ? t.wirdPickShort : t.wirdPickHelp)
                    : done
                        ? t.wirdDoneToday
                        : ready
                            ? progressText(t, g, day!)
                            : '',
                style: TextStyle(color: done ? c.primaryText : c.soft)),
          ),
        );
      },
    );
  }
}

/// The reader's own goal: how many minutes, pages, ayahs, hizbs or juz a day, from 1 to [most].
class _OwnGoal extends StatefulWidget {
  final WirdKind kind;
  final int most;
  final int? now;
  const _OwnGoal({required this.kind, required this.most, this.now});

  @override
  State<_OwnGoal> createState() => _OwnGoalState();
}

class _OwnGoalState extends State<_OwnGoal> {
  late final _field = TextEditingController(text: widget.now?.toString() ?? '');

  @override
  void dispose() {
    _field.dispose();
    super.dispose();
  }

  int? get _n {
    final n = int.tryParse(_field.text.trim());
    return n != null && n >= 1 && n <= widget.most ? n : null;
  }

  void _done() {
    final n = _n;
    if (n != null) Navigator.pop(context, n);
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final typed = _field.text.trim().isNotEmpty;
    return AlertDialog(
      title: Text(t.wirdCustomTitle),
      content: TextField(
        controller: _field,
        autofocus: true,
        keyboardType: TextInputType.number,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        textInputAction: TextInputAction.done,
        onChanged: (_) => setState(() {}),
        onSubmitted: (_) => _done(),
        decoration: InputDecoration(
          labelText: switch (widget.kind) {
            WirdKind.minutes => t.wirdCustomMinutes,
            WirdKind.pages => t.wirdCustomPages,
            WirdKind.ayahs => t.wirdCustomAyahs,
            WirdKind.hizbs => t.wirdCustomHizbs,
            WirdKind.juzs => t.wirdCustomJuzs,
          },
          helperText: t.wirdCustomRange(widget.most),
          errorText: typed && _n == null ? t.wirdCustomRange(widget.most) : null,
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(t.cancel)),
        FilledButton(onPressed: _n == null ? null : _done, child: Text(t.save)),
      ],
    );
  }
}
