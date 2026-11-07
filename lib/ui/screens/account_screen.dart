// The reader's account: signing in with Google so their progress is kept (memorization plans, the daily wird,
// statistics and streaks), sharing their recitations to train Talqin (with an account or as a guest), signing out,
// and deleting the account. Everything else works without one.
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:path_drawing/path_drawing.dart';

import '../../data/account.dart';
import '../../l10n/app_localizations.dart';
import '../../services.dart';
import '../links.dart';
import '../share_sheet.dart';
import '../theme.dart';
import '../widgets/common.dart';

class AccountScreen extends StatelessWidget {
  const AccountScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final a = context.talqin.account;
    return ShareAsk(
        child: Backdrop(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(title: Text(t.accountTitle)),
        body: ListenableBuilder(
          listenable: a,
          builder: (context, _) => ListView(
            padding: EdgeInsets.fromLTRB(20, 8, 20, 28 + MediaQuery.paddingOf(context).bottom),
            children: [
              const SizedBox(height: 8),
              const Center(child: AccountAvatar(size: 88)),
              const SizedBox(height: 16),
              ...a.signedIn ? _signedIn(context, a) : _signedOut(context, a),
              const SizedBox(height: 10),
              Center(
                child: TextButton.icon(
                  onPressed: () => openLink(context, privacyPage),
                  icon: const Icon(Icons.privacy_tip_outlined, size: 18),
                  label: Text(t.privacyPolicy),
                ),
              ),
            ],
          ),
        ),
      ),
    ));
  }

  List<Widget> _signedOut(BuildContext context, Account a) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    return [
      Text(t.accountKeepTitle,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontSize: 22, color: c.text)),
      const SizedBox(height: 6),
      Text(t.accountWhy, textAlign: TextAlign.center, style: TextStyle(fontSize: 14.5, color: c.soft, height: 1.7)),
      const SizedBox(height: 22),
      if (a.available)
        _GoogleButton(busy: a.busy, onPressed: () => _signIn(context))
      else
        Note(kind: NoteKind.info, child: Text(t.signInUnavailable)),
      const SizedBox(height: 22),
      const _Keeps(),
      const SizedBox(height: 16),
      const _Recitations(),
    ];
  }

  List<Widget> _signedIn(BuildContext context, Account a) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    final name = a.name?.trim() ?? '';
    return [
      if (name.isNotEmpty)
        Text(name, textAlign: TextAlign.center, style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: c.text)),
      if (a.email != null)
        Text(a.email!, textAlign: TextAlign.center, textDirection: TextDirection.ltr, style: TextStyle(fontSize: 13.5, color: c.soft)),
      const SizedBox(height: 10),
      Center(
        child: Pill(
          background: c.primarySoft,
          foreground: c.primaryText,
          leading: const Icon(Icons.verified_user_rounded),
          child: Text(t.accountSignedInWith, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12.5)),
        ),
      ),
      const SizedBox(height: 22),
      const _Keeps(),
      const SizedBox(height: 16),
      const _Recitations(),
      const SizedBox(height: 16),
      SizedBox(
        height: 48,
        child: OutlinedButton.icon(
          onPressed: a.busy ? null : a.signOut,
          icon: const Icon(Icons.logout_rounded, size: 19),
          label: Text(t.signOut),
        ),
      ),
      const SizedBox(height: 16),
      SoftCard(
        onTap: a.busy ? null : () => _delete(context),
        padding: const EdgeInsets.all(14),
        child: Row(children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(color: c.dangerBg, borderRadius: BorderRadius.circular(11)),
            child: a.busy
                ? Padding(padding: const EdgeInsets.all(9), child: CircularProgressIndicator(strokeWidth: 2, color: c.danger))
                : Icon(Icons.delete_outline_rounded, size: 19, color: c.danger),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(t.deleteAccount, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: c.dangerText)),
              Text(t.deleteAccountHelp, style: TextStyle(fontSize: 12.5, color: c.soft, height: 1.5)),
            ]),
          ),
          Icon(Icons.chevron_right_rounded, color: c.faint),
        ]),
      ),
    ];
  }

  Future<void> _signIn(BuildContext context) async {
    final t = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    try {
      await context.talqin.account.signIn();
    } on Object catch (e) {
      debugPrint('account: sign-in failed: $e');
      messenger.showSnackBar(SnackBar(content: Text('${t.signInFailed} (${Account.reason(e)})')));
    }
  }

  Future<void> _delete(BuildContext context) async {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    final messenger = ScaffoldMessenger.of(context);
    final account = context.talqin.account;
    final recordings = context.talqin.recordings;
    final shared = recordings.sharedAny || recordings.sharing == true; // the choice for their recordings, if any
    var alsoShared = false;
    final yes = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          icon: Icon(Icons.delete_forever_rounded, color: c.danger),
          title: Text(t.deleteAccountTitle),
          content: SingleChildScrollView(
            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(t.deleteAccountBody),
              if (shared) ...[
                const SizedBox(height: 12),
                CheckboxListTile(
                  value: alsoShared,
                  onChanged: (v) => setState(() => alsoShared = v ?? false),
                  contentPadding: EdgeInsets.zero,
                  controlAffinity: ListTileControlAffinity.leading,
                  title: Text(t.deleteAlsoShared, style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700)),
                  subtitle: Text(t.deleteAlsoSharedHelp, style: TextStyle(fontSize: 12.5, color: c.soft, height: 1.5)),
                ),
              ],
            ]),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context, false), child: Text(t.cancel)),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: c.danger, foregroundColor: Colors.white),
              onPressed: () => Navigator.pop(context, true),
              child: Text(t.deleteAction),
            ),
          ],
        ),
      ),
    );
    if (yes != true) return;
    recordings.keepOnDelete = !alsoShared;
    try {
      if (await account.delete()) messenger.showSnackBar(SnackBar(content: Text(t.accountDeleted)));
    } on Object catch (e) {
      debugPrint('account: delete failed: $e');
      messenger.showSnackBar(
          SnackBar(content: Text(e is ServerKept ? t.deleteServerFailed : '${t.deleteFailed} (${Account.reason(e)})')));
    }
  }
}

/// What an account keeps: the plans, the wird, the statistics.
class _Keeps extends StatelessWidget {
  const _Keeps();

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    Widget line(IconData icon, String text) => Padding(
          padding: const EdgeInsets.only(top: 10),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Icon(icon, size: 19, color: c.primary),
            const SizedBox(width: 10),
            Expanded(child: Text(text, style: TextStyle(fontSize: 13.5, color: c.text, height: 1.5))),
          ]),
        );
    return SoftCard(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(t.accountKeeps, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: c.primaryText)),
        line(Icons.insights_rounded, t.keepStats),
        line(Icons.headphones_rounded, t.keepPlans),
        line(Icons.notifications_active_outlined, t.keepWird),
      ]),
    );
  }
}

/// Sharing their recitations to train Talqin (a guest's, or the reader's): on or off, on Wi-Fi only, what they say
/// about themselves (optional), and deleting what they shared.
class _Recitations extends StatelessWidget {
  const _Recitations();

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    final s = context.talqin;
    final r = s.recordings;
    return ListenableBuilder(
      listenable: Listenable.merge([r, s.settings, s.account]),
      builder: (context, _) {
        final on = r.sharing == true;
        final details = r.details;
        Widget choice(String label, String key, List<(String, String)> options) => Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Row(children: [
                Expanded(child: Text(label, style: TextStyle(fontSize: 14, color: c.text))),
                DropdownButton<String?>(
                  value: options.any((o) => o.$1 == details[key]) ? details[key] : null,
                  underline: const SizedBox.shrink(),
                  borderRadius: BorderRadius.circular(14),
                  style: TextStyle(fontFamily: uiFont, fontSize: 14, color: c.primaryText, fontWeight: FontWeight.w700),
                  items: [
                    DropdownMenuItem(value: null, child: Text(t.notSaid)),
                    for (final (v, text) in options) DropdownMenuItem(value: v, child: Text(text)),
                  ],
                  onChanged: (v) => r.setDetail(key, v),
                ),
              ]),
            );
        return SoftCard(
          padding: const EdgeInsets.fromLTRB(16, 14, 12, 12),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Icon(Icons.record_voice_over_rounded, size: 20, color: c.primary),
              const SizedBox(width: 8),
              Expanded(
                child: Text(t.recitationsTitle,
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: c.primaryText)),
              ),
            ]),
            SwitchListTile(
              value: on,
              onChanged: (v) => r.setSharing(v),
              contentPadding: EdgeInsets.zero,
              title: Text(t.shareSwitch, style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700, color: c.text)),
              subtitle: Text(s.account.signedIn ? t.shareSwitchHelp : t.shareSwitchHelpGuest,
                  style: TextStyle(fontSize: 12.5, color: c.soft, height: 1.5)),
            ),
            if (on) ...[
              if (!kIsWeb) // a browser sends right away (it cannot tell Wi-Fi from mobile data)
              SwitchListTile(
                value: s.settings.wifiOnly,
                onChanged: (v) => s.settings.wifiOnly = v,
                contentPadding: EdgeInsets.zero,
                title: Text(t.wifiOnly, style: TextStyle(fontSize: 14.5, color: c.text)),
              ),
              if (r.waiting > 0 || r.sending)
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Row(children: [
                    Icon(r.sending ? Icons.cloud_upload_outlined : Icons.schedule_rounded, size: 17, color: c.soft),
                    const SizedBox(width: 6),
                    Text(r.sending ? t.shareSending : t.shareWaiting(r.waiting),
                        style: TextStyle(fontSize: 13, color: c.soft)),
                  ]),
                ),
              Divider(color: c.line, height: 20),
              Text(t.aboutYouTitle, style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700, color: c.text)),
              Text(t.aboutYouHelp, style: TextStyle(fontSize: 12.5, color: c.soft, height: 1.5)),
              choice(t.sexLabel, 'sex', [('M', t.sexMale), ('F', t.sexFemale)]),
              choice(t.ageLabel, 'age', [
                ('under_18', t.ageUnder18),
                ('18_25', '18–25'),
                ('26_35', '26–35'),
                ('36_50', '36–50'),
                ('over_50', t.ageOver50),
              ]),
              choice(t.tajweedLabel, 'tajweed', [('knows', t.tajweedKnows), ('unknown', t.tajweedUnknown)]),
            ],
            if (r.sharedAny) ...[
              const SizedBox(height: 6),
              TextButton.icon(
                onPressed: () => _deleteShared(context),
                style: TextButton.styleFrom(foregroundColor: c.dangerText),
                icon: const Icon(Icons.delete_outline_rounded, size: 19),
                label: Text(t.deleteShared),
              ),
            ],
          ]),
        );
      },
    );
  }

  Future<void> _deleteShared(BuildContext context) async {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    final messenger = ScaffoldMessenger.of(context);
    final recordings = context.talqin.recordings;
    final yes = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        icon: Icon(Icons.delete_outline_rounded, color: c.danger),
        title: Text(t.deleteSharedTitle),
        content: Text(t.deleteSharedBody),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(t.cancel)),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: c.danger, foregroundColor: Colors.white),
            onPressed: () => Navigator.pop(context, true),
            child: Text(t.deleteAction),
          ),
        ],
      ),
    );
    if (yes != true) return;
    try {
      await recordings.deleteShared();
      messenger.showSnackBar(SnackBar(content: Text(t.sharedDeleted)));
    } on Object catch (e) {
      debugPrint('recordings: delete failed: $e');
      messenger.showSnackBar(SnackBar(content: Text(t.deleteSharedFailed)));
    }
  }
}

/// The reader's picture from Google (or their name's first letter); a person when signed out.
class AccountAvatar extends StatelessWidget {
  final double size;
  const AccountAvatar({super.key, this.size = 40});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final a = context.talqin.account;
    return ListenableBuilder(
      listenable: a,
      builder: (context, _) {
        final letter = (a.name ?? a.email ?? '').trim().characters.firstOrNull?.toUpperCase();
        final photo = a.signedIn ? a.photo : null;
        return CircleAvatar(
          radius: size / 2,
          backgroundColor: c.primarySoft,
          foregroundColor: c.primary,
          foregroundImage: photo != null ? NetworkImage(photo) : null,
          onForegroundImageError: photo != null ? (_, _) {} : null, // no internet: the letter
          child: a.signedIn && letter != null
              ? Text(letter, style: TextStyle(fontSize: size * 0.42, fontWeight: FontWeight.w700))
              : Icon(Icons.person_rounded, size: size * 0.56),
        );
      },
    );
  }
}

/// Google's button: their "G" and "Continue with Google", in their colours for a light or a dark screen.
class _GoogleButton extends StatelessWidget {
  final bool busy;
  final VoidCallback onPressed;
  const _GoogleButton({required this.busy, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final dark = Theme.of(context).brightness == Brightness.dark;
    final (bg, line, fg) = dark
        ? (const Color(0xFF131314), const Color(0xFF8E918F), const Color(0xFFE3E3E3))
        : (Colors.white, const Color(0xFF747775), const Color(0xFF1F1F1F));
    return SizedBox(
      height: 52,
      child: OutlinedButton(
        onPressed: busy ? null : onPressed,
        style: OutlinedButton.styleFrom(
          backgroundColor: bg,
          foregroundColor: fg,
          disabledBackgroundColor: bg,
          disabledForegroundColor: fg.withValues(alpha: 0.7),
          side: BorderSide(color: line),
          shape: const StadiumBorder(),
          textStyle: const TextStyle(fontFamily: uiFont, fontSize: 15, fontWeight: FontWeight.w700),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          SizedBox.square(
            dimension: 20,
            child: busy ? CircularProgressIndicator(strokeWidth: 2.2, color: fg) : const CustomPaint(painter: _GoogleG()),
          ),
          const SizedBox(width: 12),
          Flexible(child: Text(busy ? t.signingIn : t.signInGoogle, overflow: TextOverflow.ellipsis)),
        ]),
      ),
    );
  }
}

/// Google's "G", from their sign-in button.
class _GoogleG extends CustomPainter {
  const _GoogleG();

  static final _parts = [
    (0xFFEA4335, 'M24 9.5c3.54 0 6.71 1.22 9.21 3.6l6.85-6.85C35.9 2.38 30.47 0 24 0 14.62 0 6.51 5.38 2.56 13.22l7.98 6.19C12.43 13.72 17.74 9.5 24 9.5z'),
    (0xFF4285F4, 'M46.98 24.55c0-1.57-.15-3.09-.38-4.55H24v9.02h12.94c-.58 2.96-2.26 5.48-4.78 7.18l7.73 6c4.51-4.18 7.09-10.36 7.09-17.65z'),
    (0xFFFBBC05, 'M10.53 28.59c-.48-1.45-.76-2.99-.76-4.59s.27-3.14.76-4.59l-7.98-6.19C.92 16.46 0 20.12 0 24c0 3.88.92 7.54 2.56 10.78l7.97-6.19z'),
    (0xFF34A853, 'M24 48c6.48 0 11.93-2.13 15.89-5.81l-7.73-6c-2.15 1.45-4.92 2.3-8.16 2.3-6.26 0-11.57-4.22-13.47-9.91l-7.98 6.19C6.51 42.62 14.62 48 24 48z'),
  ].map((p) => (Color(p.$1), parseSvgPathData(p.$2))).toList();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 48, size.height / 48);
    for (final (color, path) in _parts) {
      canvas.drawPath(path, Paint()..color = color);
    }
  }

  @override
  bool shouldRepaint(_GoogleG old) => false;
}
