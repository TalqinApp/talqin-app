// The reader's profile: who they are (Google, GitHub or an email account; its email to confirm first), since when,
// their plan and the plans, signing out; Talqin's pages (about, contact, sharing the app, rating it, the terms and
// privacy), an email account's password, deleting the account, then its social media. Sharing recitations is in the
// settings (privacy).
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:path_drawing/path_drawing.dart';
import 'package:share_plus/share_plus.dart';

import '../../data/account.dart';
import '../../l10n/app_localizations.dart';
import '../../services.dart';
import '../links.dart';
import '../plan_ui.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/social.dart';
import 'contact_screen.dart';
import 'email_screen.dart';
import 'settings_screen.dart' show SettingRow;

class AccountScreen extends StatelessWidget {
  const AccountScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final s = context.talqin;
    final a = s.account;
    return Backdrop(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(title: Text(t.profileTitle), actions: const [HomeButton()]),
        body: ListenableBuilder(
          listenable: Listenable.merge([a, s.subscription]),
          // more below (the social media at the end): a fade and a round arrow that scrolls on, as on the dashboard
          builder: (context, _) => MoreBelow(
            builder: (scroll) => ListView(
              controller: scroll,
              padding: EdgeInsets.fromLTRB(18, 8, 18, 28 + MediaQuery.paddingOf(context).bottom),
              children: [
                _Who(onSignIn: (by) => _signIn(context, by)),
                const SizedBox(height: 18),
                const _Plan(),
                if (a.signedIn) ...[
                  const SizedBox(height: 14),
                  Center(
                    child: SizedBox(
                      height: 46,
                      child: OutlinedButton.icon(
                        onPressed: a.busy ? null : a.signOut,
                        style: OutlinedButton.styleFrom(
                            shape: const StadiumBorder(), padding: const EdgeInsets.symmetric(horizontal: 26)),
                        icon: const Icon(Icons.logout_rounded, size: 19),
                        label: Text(t.signOut),
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 24),
                SoftCard(
                  padding: EdgeInsets.zero,
                  child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: _pages(context)),
                ),
                const SizedBox(height: 14),
                const FollowUs(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _pages(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    final a = context.talqin.account;
    final rows = [
      SettingRow(icon: Icons.info_outline_rounded, title: t.aboutTalqin, onTap: () => context.push('/settings/about')),
      SettingRow(
        icon: Icons.mail_outline_rounded,
        title: t.contactTitle,
        subtitle: t.contactSubtitle,
        onTap: () => openContact(context),
      ),
      SettingRow(
        icon: Icons.share_rounded,
        title: t.shareApp,
        onTap: () => SharePlus.instance.share(ShareParams(text: t.shareAppText(storePage), subject: t.appName)),
      ),
      SettingRow(
        icon: Icons.star_outline_rounded,
        title: t.rateApp,
        subtitle: t.rateAppHelp,
        onTap: () => openLink(context, storePage),
      ),
      SettingRow(
        icon: Icons.privacy_tip_outlined,
        title: t.termsAndPrivacy,
        onTap: () => openLink(context, privacyPage),
        trailing: Icon(Icons.open_in_new_rounded, size: 19, color: c.faint),
      ),
      if (a.signedIn && a.withPassword)
        SettingRow(
          icon: Icons.password_rounded,
          title: t.changePassword,
          onTap: a.busy ? null : () => showChangePassword(context),
        ),
      if (a.signedIn)
        SettingRow(
          icon: a.busy ? Icons.hourglass_top_rounded : Icons.delete_outline_rounded,
          title: t.deleteAccount,
          subtitle: t.deleteAccountHelp,
          danger: true,
          onTap: a.busy ? null : () => _delete(context),
        ),
    ];
    return [
      for (var i = 0; i < rows.length; i++) ...[if (i > 0) Divider(height: 1, indent: 62, color: c.line), rows[i]],
    ];
  }

  Future<void> _signIn(BuildContext context, SignInWith by) async {
    if (by == SignInWith.email) {
      await EmailScreen.open(context);
      return;
    }
    final t = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    try {
      await context.talqin.account.signIn(by);
    } on Object catch (e) {
      debugPrint('account: sign-in failed: $e');
      messenger.showSnackBar(SnackBar(
          content: Text(Account.otherWay(e) ? t.signInOtherWay : '${t.signInFailed} (${Account.reason(e)})')));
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
      // an email account: its password asked (Firebase wants a recent sign-in)
      if (await account.delete(password: () => askPassword(context))) {
        messenger.showSnackBar(SnackBar(content: Text(t.accountDeleted)));
      }
    } on Object catch (e) {
      debugPrint('account: delete failed: $e');
      messenger.showSnackBar(
          SnackBar(content: Text(e is ServerKept ? t.deleteServerFailed : '${t.deleteFailed} (${Account.reason(e)})')));
    }
  }
}

/// Who: their picture, name and email, and since when (signed out: the ways to sign in; an email account not confirmed
/// yet: its confirmation).
class _Who extends StatelessWidget {
  final void Function(SignInWith by) onSignIn;
  const _Who({required this.onSignIn});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    final a = context.talqin.account;
    if (a.needsConfirming) return ConfirmEmail(onConfirmed: () {});
    if (!a.signedIn) {
      return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        const Center(child: AccountAvatar(size: 84)),
        const SizedBox(height: 14),
        Text(t.signUpBody, textAlign: TextAlign.center, style: TextStyle(fontSize: 14.5, color: c.soft, height: 1.7)),
        const SizedBox(height: 16),
        if (a.available)
          SignInButtons(busy: a.busy, onSignIn: onSignIn)
        else
          Note(kind: NoteKind.info, child: Text(t.signInUnavailable)),
      ]);
    }
    final name = a.name?.trim() ?? '';
    final joined = a.joined;
    return Row(children: [
      const AccountAvatar(size: 76),
      const SizedBox(width: 16),
      Expanded(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          if (name.isNotEmpty) Text(name, style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: c.text)),
          if (a.email != null)
            Text(a.email!, textDirection: TextDirection.ltr, style: TextStyle(fontSize: 13.5, color: c.soft)),
          if (joined != null) ...[
            const SizedBox(height: 4),
            Text(t.joinedOn(dayText(context, joined, year: true)),
                style: TextStyle(fontSize: 12.5, color: c.faint)),
          ],
        ]),
      ),
    ]);
  }
}

/// Their plan, and the plans.
class _Plan extends StatelessWidget {
  const _Plan();

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    final plan = context.talqin.subscription.plan;
    final look = planLook(plan);
    return SoftCard(
      onTap: () => context.push('/plan'),
      padding: const EdgeInsets.fromLTRB(16, 14, 12, 14),
      child: Row(children: [
        Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: look == null ? c.primarySoft : look.$1.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(13),
          ),
          child: Icon(look?.$2 ?? Icons.workspace_premium_outlined,
              color: look == null ? c.primary : planTint(context, look.$1), size: 23),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(t.subTitle, style: TextStyle(fontSize: 12.5, color: c.soft)),
            Text(planName(t, plan), style: TextStyle(fontSize: 16.5, fontWeight: FontWeight.w700, color: c.text)),
          ]),
        ),
        FilledButton.tonal(
          onPressed: () => context.push('/plan'),
          style: FilledButton.styleFrom(shape: const StadiumBorder(), padding: const EdgeInsets.symmetric(horizontal: 16)),
          child: Text(t.subPlans),
        ),
      ]),
    );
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

/// The ways to sign in: Google's button, GitHub's under it in a build that has it ([githubOn]), then an email.
class SignInButtons extends StatelessWidget {
  final bool busy;
  final void Function(SignInWith by) onSignIn;
  const SignInButtons({super.key, required this.busy, required this.onSignIn});

  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        GoogleButton(busy: busy, onPressed: () => onSignIn(SignInWith.google)),
        if (githubOn) ...[
          const SizedBox(height: 10),
          GithubButton(busy: busy, onPressed: () => onSignIn(SignInWith.github)),
        ],
        const SizedBox(height: 10),
        EmailButton(busy: busy, onPressed: () => onSignIn(SignInWith.email)),
      ]);
}

/// "Continue with email": an envelope in the app's colour, on the card's colour.
class EmailButton extends StatelessWidget {
  final bool busy;
  final VoidCallback onPressed;
  const EmailButton({super.key, required this.busy, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    return SizedBox(
      height: 52,
      child: OutlinedButton(
        onPressed: busy ? null : onPressed,
        style: OutlinedButton.styleFrom(
          backgroundColor: c.card,
          foregroundColor: c.text,
          side: BorderSide(color: c.line),
          shape: const StadiumBorder(),
          textStyle: const TextStyle(fontFamily: uiFont, fontSize: 15, fontWeight: FontWeight.w700),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(Icons.mail_outline_rounded, size: 21, color: c.primary),
          const SizedBox(width: 12),
          Flexible(child: Text(t.signInEmail, overflow: TextOverflow.ellipsis)),
        ]),
      ),
    );
  }
}

/// GitHub's button: their mark and "Continue with GitHub", dark on a light screen, light on a dark one.
class GithubButton extends StatelessWidget {
  final bool busy;
  final VoidCallback onPressed;
  const GithubButton({super.key, required this.busy, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final dark = Theme.of(context).brightness == Brightness.dark;
    final (bg, fg) = dark ? (const Color(0xFFF0F6FC), const Color(0xFF1F2328)) : (const Color(0xFF24292F), Colors.white);
    return SizedBox(
      height: 52,
      child: FilledButton(
        onPressed: busy ? null : onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: bg,
          foregroundColor: fg,
          disabledBackgroundColor: bg.withValues(alpha: 0.7),
          disabledForegroundColor: fg.withValues(alpha: 0.7),
          shape: const StadiumBorder(),
          textStyle: const TextStyle(fontFamily: uiFont, fontSize: 15, fontWeight: FontWeight.w700),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          SizedBox.square(dimension: 20, child: CustomPaint(painter: _GithubMark(fg))),
          const SizedBox(width: 12),
          Flexible(child: Text(t.signInGithub, overflow: TextOverflow.ellipsis)),
        ]),
      ),
    );
  }
}

/// GitHub's mark (their octicon).
class _GithubMark extends CustomPainter {
  final Color color;
  const _GithubMark(this.color);

  static final _path = parseSvgPathData(
      'M8 0c4.42 0 8 3.58 8 8a8.013 8.013 0 0 1-5.45 7.59c-.4.08-.55-.17-.55-.38 0-.27.01-1.13.01-2.2 0-.75-.25-1.23-.54-1.48 '
      '1.78-.2 3.65-.88 3.65-3.95 0-.88-.31-1.59-.82-2.15.08-.2.36-1.02-.08-2.12 0 0-.67-.22-2.2.82-.64-.18-1.32-.27-2-.27'
      '-.68 0-1.36.09-2 .27-1.53-1.03-2.2-.82-2.2-.82-.44 1.1-.16 1.92-.08 2.12-.51.56-.82 1.28-.82 2.15 0 3.06 1.86 3.75 '
      '3.64 3.95-.23.2-.44.55-.51 1.07-.46.21-1.61.55-2.33-.66-.15-.24-.6-.83-1.23-.82-.67.01-.27.38.01.53.34.19.73.9.82 '
      '1.13.16.45.68 1.31 2.69.94 0 .67.01 1.3.01 1.49 0 .21-.15.45-.55.38A7.995 7.995 0 0 1 0 8c0-4.42 3.58-8 8-8Z');

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 16, size.height / 16);
    canvas.drawPath(_path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_GithubMark old) => old.color != color;
}

/// Google's button: their "G" and "Continue with Google", in their colours for a light or a dark screen.
class GoogleButton extends StatelessWidget {
  final bool busy;
  final VoidCallback onPressed;
  const GoogleButton({super.key, required this.busy, required this.onPressed});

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
