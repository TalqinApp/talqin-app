// An account with an email and a password: signing in, making one (a name, a known provider's email, a password not
// too easy), the forgotten password (a link by email), and confirming the email (the link Firebase sends: the account
// counts only then). Opened from the account step and the profile (Continue with email); closes with true once signed
// in with the email confirmed. Also an email account's own questions: its password before it is deleted, a new one.
import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart' show FirebaseAuthException;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show TextInput;

import '../../data/account.dart';
import '../../data/email_rules.dart';
import '../../l10n/app_localizations.dart';
import '../../services.dart';
import '../links.dart';
import '../theme.dart';
import '../widgets/common.dart';

enum EmailStep { signIn, signUp, forgot }

/// What went wrong, for the reader (Firebase's codes; a wrong email and a wrong password say the same).
String emailError(AppLocalizations t, Object e) => switch (e is FirebaseAuthException ? e.code : '') {
      'invalid-email' => t.emailBadFormat,
      'email-already-in-use' => t.emailInUse,
      'weak-password' || 'password-does-not-meet-requirements' => t.passwordWeak,
      'invalid-credential' || 'wrong-password' || 'user-not-found' || 'invalid-login-credentials' => t.emailWrongPassword,
      'user-disabled' => t.emailDisabled,
      'too-many-requests' => t.emailTooMany,
      'network-request-failed' => t.emailOffline,
      'operation-not-allowed' => t.emailNotOpen,
      'requires-recent-login' || 'user-token-expired' => t.emailSignInAgain,
      _ => '${t.signInFailed} (${Account.reason(e)})',
    };

/// Whether the server takes this email account now (its email confirmed, at a known provider, its mailbox not another
/// account's: talqin-api core/email_rules.py): null when it does, or cannot be asked now; else what to tell the reader,
/// and the account is signed out.
Future<String?> emailRefusal(Services s, AppLocalizations t) async {
  final token = await s.account.token();
  if (token == null) return null;
  try {
    final (status, body) = await s.library.api.send('GET', '/v1/me', token: token);
    final text = switch (status == 403 && body is Map ? body['detail'] : null) {
      'email-taken' => t.emailTaken,
      'email-provider' => t.emailBadProvider,
      _ => null,
    };
    if (text != null) await s.account.signOut();
    return text;
  } on Object catch (e) {
    debugPrint('email: the server not asked: $e');
    return null;
  }
}

/// An address kept whole in a sentence of the other direction (an email in Arabic text).
String _ltr(String s) => '\u2066$s\u2069';

class EmailScreen extends StatefulWidget {
  final EmailStep start;
  const EmailScreen({super.key, this.start = EmailStep.signIn});

  /// Opens it over the screen; true once signed in with the email confirmed.
  static Future<bool> open(BuildContext context, {EmailStep start = EmailStep.signIn}) async =>
      await Navigator.of(context).push<bool>(MaterialPageRoute(builder: (_) => EmailScreen(start: start))) ?? false;

  @override
  State<EmailScreen> createState() => _EmailScreenState();
}

class _EmailScreenState extends State<EmailScreen> {
  late final Services s = context.talqin;
  late EmailStep _step = widget.start;
  var _form = GlobalKey<FormState>(); // a new one at each step: no error left from the last
  final _name = TextEditingController(), _email = TextEditingController(), _password = TextEditingController();
  Set<String> _domains = builtInEmailDomains;
  bool _hidden = true;
  String? _error;
  String? _sentTo; // the forgotten password: the link asked for this email
  bool _leaving = false; // signed in, its email confirmed: the server asked, then closed

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (identical(_domains, builtInEmailDomains)) {
      emailDomains(s.library.api).then((d) {
        if (mounted) setState(() => _domains = d);
      });
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  String get _language => s.settings.locale.languageCode;

  void _go(EmailStep step) => setState(() {
        _step = step;
        _form = GlobalKey<FormState>();
        _error = null;
        _sentTo = null;
      });

  Future<void> _submit() async {
    if (s.account.busy || !_form.currentState!.validate()) return;
    final t = AppLocalizations.of(context);
    final a = s.account;
    final email = _email.text.trim();
    setState(() => _error = null);
    try {
      switch (_step) {
        case EmailStep.signUp:
          await a.signUpWithEmail(name: _name.text.trim(), email: email, password: _password.text, language: _language);
        case EmailStep.signIn:
          await a.signInWithEmail(email: email, password: _password.text);
        case EmailStep.forgot:
          await a.sendPasswordReset(email: email, language: _language);
          if (mounted) setState(() => _sentTo = email);
          return;
      }
      TextInput.finishAutofillContext(); // the phone's password manager offers to keep it
      // signed in: closed once the server takes it ([_done]); its email not confirmed yet: the confirmation shows
    } on Object catch (e) {
      debugPrint('email: ${_step.name} failed: $e');
      if (mounted) setState(() => _error = emailError(t, e));
    }
  }

  /// Signed in with the email confirmed (here, or as the app came back from the mail, whoever asked Firebase first):
  /// closed with true once the server takes the account; else signed out again, and told why.
  Future<void> _done() async {
    final no = await emailRefusal(s, AppLocalizations.of(context));
    if (!mounted) return;
    if (no == null) return Navigator.pop(context, true);
    setState(() {
      _leaving = false;
      _error = no;
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final a = s.account;
    return Backdrop(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: ListenableBuilder(
            listenable: a,
            builder: (context, _) => Text(a.needsConfirming
                ? t.emailConfirmTitle
                : switch (_step) {
                    EmailStep.signIn => t.emailSignInTitle,
                    EmailStep.signUp => t.emailSignUpTitle,
                    EmailStep.forgot => t.emailForgotTitle,
                  }),
          ),
        ),
        body: ListenableBuilder(
          listenable: a,
          builder: (context, _) {
            if (a.signedIn) {
              if (!_leaving) {
                _leaving = true;
                WidgetsBinding.instance.addPostFrameCallback((_) => _done());
              }
              return const Center(child: CircularProgressIndicator());
            }
            return a.needsConfirming
                ? MoreBelow.list(
                    padding: EdgeInsets.fromLTRB(18, 8, 18, 28 + MediaQuery.paddingOf(context).bottom),
                    children: [ConfirmEmail(onOther: () => _go(EmailStep.signUp))],
                  )
                : _formView(t);
          },
        ),
      ),
    );
  }

  Widget _formView(AppLocalizations t) {
    final c = context.colors;
    final busy = s.account.busy;
    final signUp = _step == EmailStep.signUp, forgot = _step == EmailStep.forgot;
    InputDecoration field(String label, IconData icon, {String? helper, Widget? suffix}) => InputDecoration(
          labelText: label,
          helperText: helper,
          helperMaxLines: 3,
          errorMaxLines: 3,
          prefixIcon: Icon(icon, color: c.primary),
          suffixIcon: suffix,
          counterText: '',
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
        );
    return Form(
      key: _form,
      autovalidateMode: AutovalidateMode.onUserInteractionIfError, // a field's error goes as it is put right
      child: AutofillGroup(
        child: MoreBelow.list(
          padding: EdgeInsets.fromLTRB(18, 8, 18, 28 + MediaQuery.paddingOf(context).bottom),
          children: [
            Text(
              switch (_step) {
                EmailStep.signIn => t.emailSignInHelp,
                EmailStep.signUp => t.emailSignUpHelp,
                EmailStep.forgot => t.emailResetHelp,
              },
              style: TextStyle(fontSize: 14, color: c.soft, height: 1.6),
            ),
            const SizedBox(height: 18),
            if (forgot && _sentTo != null) ...[
              Note(kind: NoteKind.success, icon: Icons.mark_email_read_outlined, child: Text(t.emailResetSent(_ltr(_sentTo!)))),
              const SizedBox(height: 16),
              SizedBox(height: 50, child: FilledButton(onPressed: () => _go(EmailStep.signIn), child: Text(t.emailBackToSignIn))),
            ] else ...[
              if (signUp) ...[
                TextFormField(
                  controller: _name,
                  maxLength: 60,
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.next,
                  autofillHints: const [AutofillHints.name],
                  decoration: field(t.emailName, Icons.person_outline_rounded),
                  validator: (v) => (v ?? '').trim().isEmpty ? t.emailNameRequired : null,
                ),
                const SizedBox(height: 12),
              ],
              TextFormField(
                controller: _email,
                maxLength: 254,
                keyboardType: TextInputType.emailAddress,
                textDirection: TextDirection.ltr,
                autocorrect: false,
                enableSuggestions: false,
                textInputAction: forgot ? TextInputAction.done : TextInputAction.next,
                onFieldSubmitted: forgot ? (_) => _submit() : null,
                autofillHints: const [AutofillHints.email],
                decoration: field(t.emailAddress, Icons.alternate_email_rounded, helper: signUp ? t.emailProviders : null),
                validator: (v) => switch (emailProblem(v ?? '', _domains)) {
                  'format' => t.emailBadFormat,
                  'provider' when signUp => t.emailBadProvider, // signing in: the server says
                  _ => null,
                },
              ),
              if (!forgot) ...[
                const SizedBox(height: 12),
                TextFormField(
                  controller: _password,
                  maxLength: 128,
                  obscureText: _hidden,
                  autocorrect: false,
                  enableSuggestions: false,
                  textDirection: TextDirection.ltr,
                  textInputAction: TextInputAction.done,
                  onFieldSubmitted: (_) => _submit(),
                  autofillHints: [signUp ? AutofillHints.newPassword : AutofillHints.password],
                  decoration: field(
                    t.emailPassword,
                    Icons.lock_outline_rounded,
                    helper: signUp ? t.passwordHint(minPassword) : null,
                    suffix: IconButton(
                      tooltip: _hidden ? t.emailShowPassword : t.emailHidePassword,
                      onPressed: () => setState(() => _hidden = !_hidden),
                      icon: Icon(_hidden ? Icons.visibility_outlined : Icons.visibility_off_outlined),
                    ),
                  ),
                  validator: (v) {
                    final p = v ?? '';
                    if (p.isEmpty) return t.passwordRequired;
                    if (!signUp) return null;
                    return switch (passwordProblem(p)) {
                      'short' => t.passwordShort(minPassword),
                      'simple' => t.passwordSimple,
                      _ => null,
                    };
                  },
                ),
              ],
              if (_step == EmailStep.signIn)
                Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: TextButton(onPressed: busy ? null : () => _go(EmailStep.forgot), child: Text(t.emailForgotTitle)),
                ),
              if (_error != null) ...[
                const SizedBox(height: 8),
                Note(kind: NoteKind.danger, child: Text(_error!)),
              ],
              const SizedBox(height: 16),
              SizedBox(
                height: 52,
                child: FilledButton(
                  onPressed: busy ? null : _submit,
                  child: busy
                      ? SizedBox.square(dimension: 22, child: CircularProgressIndicator(strokeWidth: 2.4, color: c.soft))
                      : Text(switch (_step) {
                          EmailStep.signIn => t.signIn,
                          EmailStep.signUp => t.emailSignUpAction,
                          EmailStep.forgot => t.emailResetSend,
                        }),
                ),
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: busy ? null : () => _go(signUp || forgot ? EmailStep.signIn : EmailStep.signUp),
                child: Text(signUp ? t.emailToSignIn : (forgot ? t.emailBackToSignIn : t.emailToSignUp)),
              ),
              if (signUp) ...[
                const SizedBox(height: 14),
                // the terms, a tap away, in the same sentence (as on the account step)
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
            ],
          ],
        ),
      ),
    );
  }
}

/// An email account whose email is not confirmed yet: where the link went, and whether it was opened (asked again every
/// few seconds, and as the app comes back from the mail); the link sent again (once a minute); or another account.
/// Confirmed, the account is signed in: the screen around it goes on by itself (the account changed, and this card
/// is gone before it could say so).
class ConfirmEmail extends StatefulWidget {
  final VoidCallback? onOther; // signed out, for another account: what then
  const ConfirmEmail({super.key, this.onOther});

  @override
  State<ConfirmEmail> createState() => _ConfirmEmailState();
}

class _ConfirmEmailState extends State<ConfirmEmail> with WidgetsBindingObserver {
  static const _every = Duration(seconds: 5), _askFor = Duration(minutes: 15), _sendEvery = 60;
  late final Account _account = context.talqin.account;
  final _until = DateTime.now().add(_askFor);
  Timer? _poll, _tick;
  int _wait = 0; // seconds before the link can be sent again
  bool _checking = false;
  String? _note;
  bool _noteBad = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _poll = Timer.periodic(_every, (_) {
      if (DateTime.now().isAfter(_until)) return _poll?.cancel();
      _check(quiet: true);
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _poll?.cancel();
    _tick?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _check(quiet: true); // back from the mail
  }

  Future<void> _check({bool quiet = false}) async {
    if (_checking || !mounted) return;
    final t = AppLocalizations.of(context);
    _checking = true;
    if (!quiet) setState(() => _note = null);
    try {
      if (await _account.checkConfirmed()) return; // signed in now: the screen around goes on
      if (!quiet && mounted) _say(t.emailNotYet, bad: true);
    } on Object catch (e) {
      debugPrint('email: check failed: $e');
      if (!quiet && mounted) _say(emailError(t, e), bad: true);
    } finally {
      _checking = false;
      if (mounted) setState(() {});
    }
  }

  Future<void> _sendAgain() async {
    final t = AppLocalizations.of(context);
    setState(() => _wait = _sendEvery);
    _tick?.cancel();
    _tick = Timer.periodic(const Duration(seconds: 1), (tick) {
      if (!mounted) return tick.cancel();
      setState(() => _wait--);
      if (_wait <= 0) tick.cancel();
    });
    try {
      await _account.sendConfirmation(context.talqin.settings.locale.languageCode);
      if (mounted) _say(t.emailSentAgain);
    } on Object catch (e) {
      debugPrint('email: send again failed: $e');
      if (mounted) _say(emailError(t, e), bad: true);
    }
  }

  void _say(String note, {bool bad = false}) => setState(() {
        _note = note;
        _noteBad = bad;
      });

  Future<void> _other() async {
    await _account.signOut();
    widget.onOther?.call();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    return SoftCard(
      padding: const EdgeInsets.fromLTRB(18, 22, 18, 12),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        const Center(child: TileIcon(Icons.mark_email_unread_outlined, size: 58)),
        const SizedBox(height: 14),
        Text(t.emailConfirmTitle,
            textAlign: TextAlign.center, style: TextStyle(fontSize: 19, fontWeight: FontWeight.w700, color: c.text)),
        const SizedBox(height: 8),
        Text(t.emailConfirmBody(_ltr(_account.email ?? '')),
            textAlign: TextAlign.center, style: TextStyle(fontSize: 14.5, color: c.soft, height: 1.7)),
        const SizedBox(height: 4),
        Text(t.emailConfirmSpam,
            textAlign: TextAlign.center, style: TextStyle(fontSize: 12.5, color: c.faint, height: 1.6)),
        if (_note != null) ...[
          const SizedBox(height: 12),
          Note(kind: _noteBad ? NoteKind.warn : NoteKind.success, child: Text(_note!)),
        ],
        const SizedBox(height: 16),
        SizedBox(
          height: 50,
          child: FilledButton.icon(
            onPressed: _checking ? null : _check,
            icon: _checking
                ? SizedBox.square(dimension: 18, child: CircularProgressIndicator(strokeWidth: 2.2, color: c.soft))
                : const Icon(Icons.check_rounded),
            label: Text(t.emailConfirmed),
          ),
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 46,
          child: OutlinedButton.icon(
            onPressed: _wait > 0 ? null : _sendAgain,
            icon: const Icon(Icons.refresh_rounded, size: 19),
            label: Text(_wait > 0 ? t.emailSendAgainIn(_wait) : t.emailSendAgain),
          ),
        ),
        TextButton(
          onPressed: _other,
          style: TextButton.styleFrom(foregroundColor: c.soft),
          child: Text(t.emailOtherAccount),
        ),
      ]),
    );
  }
}

/// An email account's password, asked before the account is deleted (Firebase wants a recent sign-in); null: closed.
Future<String?> askPassword(BuildContext context) =>
    showDialog<String>(context: context, builder: (_) => const _PasswordDialog());

class _PasswordDialog extends StatefulWidget {
  const _PasswordDialog();

  @override
  State<_PasswordDialog> createState() => _PasswordDialogState();
}

class _PasswordDialogState extends State<_PasswordDialog> {
  final _field = TextEditingController();

  @override
  void dispose() {
    _field.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return AlertDialog(
      icon: const Icon(Icons.lock_outline_rounded),
      title: Text(t.deletePasswordTitle),
      content: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text(t.deletePasswordBody),
        const SizedBox(height: 14),
        TextField(
          controller: _field,
          autofocus: true,
          obscureText: true,
          textDirection: TextDirection.ltr,
          autofillHints: const [AutofillHints.password],
          decoration: InputDecoration(
            labelText: t.emailPassword,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
          ),
          onSubmitted: (v) => Navigator.pop(context, v),
        ),
      ]),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(t.cancel)),
        FilledButton(onPressed: () => Navigator.pop(context, _field.text), child: Text(t.emailConfirmAction)),
      ],
    );
  }
}

/// A new password for an email account, after the one in use; or, forgotten, a link to choose one.
Future<void> showChangePassword(BuildContext context) async {
  final t = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.of(context);
  final email = context.talqin.account.email ?? '';
  final done = await showDialog<String>(context: context, builder: (_) => const _ChangePasswordDialog());
  if (done == 'changed') messenger.showSnackBar(SnackBar(content: Text(t.changePasswordDone)));
  if (done == 'link') messenger.showSnackBar(SnackBar(content: Text(t.emailResetSent(_ltr(email)))));
}

class _ChangePasswordDialog extends StatefulWidget {
  const _ChangePasswordDialog();

  @override
  State<_ChangePasswordDialog> createState() => _ChangePasswordDialogState();
}

class _ChangePasswordDialogState extends State<_ChangePasswordDialog> {
  final _form = GlobalKey<FormState>();
  final _current = TextEditingController(), _next = TextEditingController();
  bool _hidden = true;
  String? _error;

  @override
  void dispose() {
    _current.dispose();
    _next.dispose();
    super.dispose();
  }

  Future<void> _change() async {
    if (!_form.currentState!.validate()) return;
    final t = AppLocalizations.of(context);
    setState(() => _error = null);
    try {
      await context.talqin.account.changePassword(current: _current.text, next: _next.text);
      TextInput.finishAutofillContext();
      if (mounted) Navigator.pop(context, 'changed');
    } on Object catch (e) {
      debugPrint('email: change password failed: $e');
      if (mounted) setState(() => _error = emailError(t, e));
    }
  }

  Future<void> _forgot() async {
    final t = AppLocalizations.of(context);
    final s = context.talqin;
    try {
      await s.account.sendPasswordReset(email: s.account.email ?? '', language: s.settings.locale.languageCode);
      if (mounted) Navigator.pop(context, 'link');
    } on Object catch (e) {
      debugPrint('email: reset link failed: $e');
      if (mounted) setState(() => _error = emailError(t, e));
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final a = context.talqin.account;
    InputDecoration field(String label) => InputDecoration(
          labelText: label,
          counterText: '',
          errorMaxLines: 3,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
        );
    return ListenableBuilder(
      listenable: a,
      builder: (context, _) => AlertDialog(
        icon: const Icon(Icons.password_rounded),
        title: Text(t.changePassword),
        content: Form(
          key: _form,
          autovalidateMode: AutovalidateMode.onUserInteractionIfError,
          child: AutofillGroup(
            child: SingleChildScrollView(
              child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                TextFormField(
                  controller: _current,
                  maxLength: 128,
                  obscureText: _hidden,
                  textDirection: TextDirection.ltr,
                  autofillHints: const [AutofillHints.password],
                  textInputAction: TextInputAction.next,
                  decoration: field(t.emailCurrentPassword),
                  validator: (v) => (v ?? '').isEmpty ? t.passwordRequired : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _next,
                  maxLength: 128,
                  obscureText: _hidden,
                  textDirection: TextDirection.ltr,
                  autofillHints: const [AutofillHints.newPassword],
                  onFieldSubmitted: (_) => _change(),
                  decoration: field(t.emailNewPassword).copyWith(
                    helperText: t.passwordHint(minPassword),
                    helperMaxLines: 2,
                    suffixIcon: IconButton(
                      tooltip: _hidden ? t.emailShowPassword : t.emailHidePassword,
                      onPressed: () => setState(() => _hidden = !_hidden),
                      icon: Icon(_hidden ? Icons.visibility_outlined : Icons.visibility_off_outlined),
                    ),
                  ),
                  validator: (v) => switch (passwordProblem(v ?? '')) {
                    'short' => t.passwordShort(minPassword),
                    'simple' => t.passwordSimple,
                    _ => null,
                  },
                ),
                if (_error != null) ...[
                  const SizedBox(height: 10),
                  Note(kind: NoteKind.danger, child: Text(_error!)),
                ],
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: TextButton(onPressed: a.busy ? null : _forgot, child: Text(t.changePasswordForgot)),
                ),
              ]),
            ),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text(t.cancel)),
          FilledButton(onPressed: a.busy ? null : _change, child: Text(t.save)),
        ],
      ),
    );
  }
}
