// The notifications (inbox.dart), from the bell at the bottom of the dashboard: a badge earned or a level reached (a
// tap: the achievements), a newer version (its store), the reader's plan ending soon (the plans). The new ones stand
// out until each is opened (a tap); once the page is seen, the bell's number goes. Each can be hidden (a swipe or its ×), or
// all of them, with undo.
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../data/inbox.dart';
import '../../l10n/app_localizations.dart';
import '../../services.dart';
import '../badges.dart';
import '../links.dart';
import '../plan_ui.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/alert.dart';
import '../widgets/stats_charts.dart' show longDay;

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  /// The new ones seen: the bell's number goes (each stands out here until it is opened).
  void _seen(Inbox inbox, List<Notice> ns) {
    if (ns.every((n) => n.read)) return;
    WidgetsBinding.instance.addPostFrameCallback((_) => inbox.markRead());
  }

  void _hidden(String text) {
    showAlert(text);
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final inbox = context.talqin.inbox;
    return Backdrop(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(title: Text(t.notificationsTitle), actions: [
          ListenableBuilder(
            listenable: inbox,
            builder: (context, _) => inbox.notices.isEmpty
                ? const SizedBox.shrink()
                : TextButton(
                    onPressed: () {
                      inbox.hideAll();
                      _hidden(t.noticesHidden);
                    },
                    child: Text(t.noticesHideAll),
                  ),
          ),
          const HomeButton(),
        ]),
        body: ListenableBuilder(
          listenable: inbox,
          builder: (context, _) {
            final ns = inbox.notices;
            _seen(inbox, ns);
            if (ns.isEmpty) return const _Empty();
            return MoreBelow.list(
              padding: EdgeInsets.fromLTRB(16, 4, 16, 28 + MediaQuery.paddingOf(context).bottom),
              children: [
                for (final n in ns)
                  Padding(
                    key: ValueKey('${n.uid}/${n.id}'),
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Dismissible(
                      key: ValueKey('swipe ${n.uid}/${n.id}'),
                      onDismissed: (_) {
                        inbox.hide(n);
                        _hidden(t.noticeHidden);
                      },
                      child: _Item(
                        notice: n,
                        fresh: !n.opened,
                        onHide: () {
                          inbox.hide(n);
                          _hidden(t.noticeHidden);
                        },
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _Item extends StatelessWidget {
  final Notice notice;
  final bool fresh; // not opened yet: it stands out
  final VoidCallback onHide;
  const _Item({required this.notice, required this.fresh, required this.onHide});

  void _open(BuildContext context) {
    final s = context.talqin;
    s.inbox.open(notice); // opened: back here, it no longer stands out
    switch (notice.kind) {
      case NoticeKind.badge || NoticeKind.level:
        context.push('/achievements');
      case NoticeKind.update:
        // its store (while that version is not this one, the update covers the app anyway)
        if (notice.link != null) openLink(context, notice.link!);
      case NoticeKind.planEnds:
        context.push('/plan');
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    final (leading, title, text) = _look(context);
    return SoftCard(
      onTap: () => _open(context),
      padding: const EdgeInsetsDirectional.fromSTEB(12, 12, 4, 12),
      color: fresh ? Color.alphaBlend(c.primary.withValues(alpha: 0.07), c.card) : null,
      borderColor: fresh ? c.primary.withValues(alpha: 0.35) : null,
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        SizedBox.square(dimension: 44, child: Center(child: leading)),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              if (fresh) ...[
                Container(width: 8, height: 8, decoration: BoxDecoration(color: c.primary, shape: BoxShape.circle)),
                const SizedBox(width: 6),
              ],
              Expanded(
                child: Text(title, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: c.text, height: 1.4)),
              ),
            ]),
            const SizedBox(height: 2),
            Text(text, style: TextStyle(fontSize: 12.5, color: c.soft, height: 1.5)),
            const SizedBox(height: 4),
            Text(_when(context, notice.at), style: TextStyle(fontSize: 11.5, color: c.faint)),
          ]),
        ),
        IconButton(
          tooltip: t.noticeHide,
          visualDensity: VisualDensity.compact,
          onPressed: onHide,
          icon: Icon(Icons.close_rounded, size: 19, color: c.faint),
        ),
      ]),
    );
  }

  /// Its icon, title and line under.
  (Widget, String, String) _look(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    switch (notice.kind) {
      case NoticeKind.badge:
        return (BadgeIcon(notice.value, size: 42), t.chBadgeEarned(badgeName(t, notice.value)), badgeWhy(t, notice.value));
      case NoticeKind.level:
        final n = int.tryParse(notice.value) ?? 1;
        return (
          Container(
            width: 42,
            height: 42,
            alignment: Alignment.center,
            decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: c.primary, width: 3)),
            child: Text('$n', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: c.text)),
          ),
          t.noticeLevel(n),
          t.noticeLevelHelp,
        );
      case NoticeKind.update:
        return (const TileIcon(Icons.system_update_rounded, size: 42), t.noticeUpdate(notice.value), t.noticeUpdateHelp);
      case NoticeKind.planEnds:
        final parts = notice.value.split('|');
        final plan = parts.first, day = parts.length > 1 ? parts[1] : '';
        // the launch's gift: told as the gift ending, not a plan
        if (plan == 'launch') {
          final (color, icon) = planLook('pro')!;
          return (
            TileIcon(icon, size: 42, background: color.withValues(alpha: 0.14), color: planTint(context, color)),
            t.noticeGiftEnds,
            day.isEmpty ? t.launchPlanName : t.noticeGiftEndsHelp(longDay(context, day)),
          );
        }
        final look = planLook(plan);
        return (
          TileIcon(look?.$2 ?? Icons.workspace_premium_rounded,
              size: 42,
              background: look?.$1.withValues(alpha: 0.14),
              color: look == null ? null : planTint(context, look.$1)),
          t.noticePlanEnds,
          day.isEmpty ? planName(t, plan) : t.noticePlanEndsHelp(planName(t, plan), longDay(context, day)),
        );
    }
  }

  /// When it came: just now, minutes or hours ago, yesterday, else its date.
  static String _when(BuildContext context, int at) {
    final t = AppLocalizations.of(context);
    final then = DateTime.fromMillisecondsSinceEpoch(at), now = DateTime.now();
    final ago = now.difference(then);
    if (ago.inMinutes < 1) return t.noticeNow;
    if (ago.inHours < 1) return t.noticeMinutes(ago.inMinutes);
    final today = DateTime(now.year, now.month, now.day);
    if (!then.isBefore(today)) return t.noticeHours(ago.inHours);
    if (!then.isBefore(today.subtract(const Duration(days: 1)))) return t.noticeYesterday;
    return DateFormat.MMMd(Localizations.localeOf(context).toString()).format(then);
  }
}

class _Empty extends StatelessWidget {
  const _Empty();

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Icon(Icons.notifications_none_rounded, size: 56, color: c.faint),
          const SizedBox(height: 14),
          Text(t.noticesEmpty, style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: c.text)),
          const SizedBox(height: 6),
          Text(t.noticesEmptyHelp, textAlign: TextAlign.center, style: TextStyle(fontSize: 13.5, color: c.soft, height: 1.6)),
        ]),
      ),
    );
  }
}
