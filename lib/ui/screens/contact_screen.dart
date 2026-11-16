// Contact us: a question, a problem or an idea, to the Talqin team (contact.dart), who answer by email. The name and
// email are the account's when signed in. Cloudflare's check that a person sends it shows under the message, in a
// small web view (as on the website's contact page); the browser build sends from the website's own page instead.
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:webview_flutter_android/webview_flutter_android.dart';

import '../../data/contact.dart';
import '../../l10n/app_localizations.dart';
import '../../services.dart';
import '../links.dart';
import '../theme.dart';
import '../widgets/common.dart';

/// Opens the contact page (in a browser: the website's).
void openContact(BuildContext context) => kIsWeb ? openLink(context, contactPage) : context.push('/settings/contact');

class ContactScreen extends StatefulWidget {
  const ContactScreen({super.key});

  @override
  State<ContactScreen> createState() => _ContactScreenState();
}

class _ContactScreenState extends State<ContactScreen> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: context.talqin.account.name ?? '');
  late final _email = TextEditingController(text: context.talqin.account.email ?? '');
  final _message = TextEditingController();
  final _captcha = GlobalKey<_CaptchaState>();
  ContactKind _kind = ContactKind.question;
  String? _token; // the check passed: good for one message
  bool _busy = false, _sent = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _message.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final t = AppLocalizations.of(context);
    if (!(_form.currentState?.validate() ?? false)) return;
    final token = _token;
    if (token == null) return setState(() => _error = t.contactCheckFirst);
    setState(() {
      _busy = true;
      _error = null;
    });
    final failed = await sendContact(
      kind: _kind,
      name: _name.text,
      email: _email.text,
      message: _message.text,
      captcha: token,
      lang: Localizations.localeOf(context).languageCode,
    );
    if (!mounted) return;
    setState(() {
      _busy = false;
      _sent = failed == null;
      _error = failed == null ? null : (failed.isEmpty ? t.contactNoConnection : failed);
      _token = null; // a check is good once
    });
    if (failed != null) _captcha.currentState?.again();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    return Backdrop(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(title: Text(t.contactTitle)),
        body: _sent ? _done(t, c) : _formView(t, c),
      ),
    );
  }

  Widget _done(AppLocalizations t, TalqinColors c) => Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(28),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(color: c.primarySoft, shape: BoxShape.circle),
              child: Icon(Icons.mark_email_read_rounded, color: c.primary, size: 32),
            ),
            const SizedBox(height: 18),
            Text(t.contactSent,
                textAlign: TextAlign.center, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: c.text)),
            const SizedBox(height: 6),
            Text(t.contactSentHelp, textAlign: TextAlign.center, style: TextStyle(fontSize: 14, color: c.soft, height: 1.6)),
            const SizedBox(height: 22),
            FilledButton(onPressed: () => Navigator.maybePop(context), child: Text(t.contactBack)),
            TextButton(
              onPressed: () => setState(() {
                _sent = false;
                _message.clear();
              }),
              child: Text(t.contactAnother),
            ),
          ]),
        ),
      );

  Widget _formView(AppLocalizations t, TalqinColors c) {
    if (kIsWeb) {
      // the backend takes messages from the website: the browser build sends from there
      return ListView(padding: const EdgeInsets.all(16), children: [
        Note(kind: NoteKind.info, child: Text(t.contactHelp)),
        const SizedBox(height: 14),
        FilledButton.icon(
          onPressed: () => openLink(context, contactPage),
          icon: const Icon(Icons.open_in_new_rounded, size: 19),
          label: Text(t.contactOnWebsite),
        ),
      ]);
    }
    InputDecoration field(String label, IconData icon) => InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon, color: c.primary),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
        );
    return Form(
      key: _form,
      child: ListView(
        padding: EdgeInsets.fromLTRB(16, 4, 16, 28 + MediaQuery.paddingOf(context).bottom),
        children: [
          Text(t.contactHelp, style: TextStyle(fontSize: 14, color: c.soft, height: 1.6)),
          const SizedBox(height: 14),
          SegmentedButton<ContactKind>(
            showSelectedIcon: false,
            segments: [
              ButtonSegment(value: ContactKind.question, icon: const Icon(Icons.help_outline_rounded), label: Text(t.contactQuestion)),
              ButtonSegment(value: ContactKind.problem, icon: const Icon(Icons.bug_report_outlined), label: Text(t.contactProblem)),
              ButtonSegment(value: ContactKind.idea, icon: const Icon(Icons.lightbulb_outline_rounded), label: Text(t.contactIdea)),
            ],
            selected: {_kind},
            onSelectionChanged: (v) => setState(() => _kind = v.first),
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _name,
            maxLength: 200,
            textInputAction: TextInputAction.next,
            decoration: field(t.contactName, Icons.person_outline_rounded).copyWith(counterText: ''),
            validator: (v) => (v ?? '').trim().isEmpty ? t.contactRequired : null,
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _email,
            maxLength: 254,
            keyboardType: TextInputType.emailAddress,
            textDirection: TextDirection.ltr,
            textInputAction: TextInputAction.next,
            decoration: field(t.contactEmail, Icons.alternate_email_rounded).copyWith(counterText: ''),
            validator: (v) => RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch((v ?? '').trim()) ? null : t.contactBadEmail,
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _message,
            minLines: 5,
            maxLines: 12,
            maxLength: 4900, // the backend's 5000, less the app's line at the end
            decoration: InputDecoration(
              labelText: switch (_kind) {
                ContactKind.question => t.contactMessageQuestion,
                ContactKind.problem => t.contactMessageProblem,
                ContactKind.idea => t.contactMessageIdea,
              },
              alignLabelWithHint: true,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
            ),
            validator: (v) => (v ?? '').trim().isEmpty ? t.contactRequired : null,
          ),
          const SizedBox(height: 8),
          _Captcha(key: _captcha, onToken: (tok) => setState(() => _token = tok)),
          if (_error != null) ...[
            const SizedBox(height: 10),
            Note(kind: NoteKind.danger, child: Text(_error!)),
          ],
          const SizedBox(height: 14),
          SizedBox(
            height: 50,
            child: FilledButton.icon(
              onPressed: _busy ? null : _send,
              icon: _busy
                  ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                  : const Icon(Icons.send_rounded, size: 19),
              label: Text(_busy ? t.contactSending : t.contactSend),
            ),
          ),
        ],
      ),
    );
  }
}

/// Cloudflare's check (the website's widget), in a web view shown as from talqin.app: its token comes back through
/// a JavaScript channel. [again] asks for a new one (a token is good for one message).
class _Captcha extends StatefulWidget {
  final ValueChanged<String?> onToken;
  const _Captcha({super.key, required this.onToken});

  @override
  State<_Captcha> createState() => _CaptchaState();
}

class _CaptchaState extends State<_Captcha> {
  WebViewController? _web;
  bool _failed = false;
  String? _look; // the theme and language it was made for
  Timer? _loading; // Cloudflare's script did not come (no internet): said after a while

  @override
  void dispose() {
    _loading?.cancel();
    super.dispose();
  }

  void _make(Brightness b, String lang) {
    final look = '${b.name}/$lang';
    if (_look == look) return;
    _look = look;
    _failed = false;
    final html = '''<!doctype html><html><head><meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1,maximum-scale=1">
<style>html,body{margin:0;padding:0;background:transparent;overflow:hidden}#w{display:flex;justify-content:center}</style>
</head><body><div id="w"></div><script>
function say(m) { try { Captcha.postMessage(m) } catch (e) {} }
function go() {
  say('ready')
  turnstile.render('#w', {
    sitekey: '$turnstileKey', theme: '${b == Brightness.dark ? 'dark' : 'light'}', language: '$lang', size: 'flexible',
    callback: function (t) { say('ok:' + t) },
    'expired-callback': function () { say('expired') },
    'timeout-callback': function () { say('expired') },
    'error-callback': function (e) { say('error:' + e) },
  })
}
</script><script src="https://challenges.cloudflare.com/turnstile/v0/api.js?onload=go&render=explicit" async defer></script>
</body></html>''';
    _loading?.cancel();
    _loading = Timer(const Duration(seconds: 15), () {
      if (mounted) setState(() => _failed = true);
    });
    final web = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(const Color(0x00000000))
      // only the check's own page lives in this small view: a link in it (Cloudflare's "Privacy", "Terms") would
      // replace the check with a web page 70 pixels high; it opens in the browser instead
      ..setNavigationDelegate(NavigationDelegate(onNavigationRequest: (r) {
        if (!r.isMainFrame || r.url == turnstileHost || r.url.startsWith('about:') || r.url.startsWith('data:')) {
          return NavigationDecision.navigate;
        }
        if (mounted) openLink(context, r.url);
        return NavigationDecision.prevent;
      }))
      ..addJavaScriptChannel('Captcha', onMessageReceived: _said);
    _web = web;
    _load(web, html);
  }

  Future<void> _load(WebViewController web, String html) async {
    // Cloudflare's check needs third-party cookies (its frame in a page from talqin.app): Android's web view refuses
    // them unless told
    final p = web.platform;
    if (p is AndroidWebViewController) {
      final cookies = WebViewCookieManager().platform;
      if (cookies is AndroidWebViewCookieManager) await cookies.setAcceptThirdPartyCookies(p, true);
    }
    await web.loadHtmlString(html, baseUrl: turnstileHost);
  }

  /// What the check said: ready, its token, expired, or an error (Cloudflare's code, to the log).
  void _said(JavaScriptMessage m) {
    final s = m.message;
    if (!mounted) return;
    if (s == 'ready') {
      _loading?.cancel();
    } else if (s.startsWith('ok:')) {
      setState(() => _failed = false);
      widget.onToken(s.substring(3));
    } else {
      widget.onToken(null);
      if (s.startsWith('error')) {
        debugPrint('contact: check failed ($s)');
        setState(() => _failed = true);
      }
    }
  }

  /// A new check (after a message was sent, or failed).
  void again() {
    widget.onToken(null);
    _web?.runJavaScript('turnstile.reset()');
  }

  /// From the start (it could not load).
  void _reload() {
    widget.onToken(null);
    setState(() => _look = null);
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    if (WebViewPlatform.instance == null) {
      // no web view here (the screen tests): its place only
      return Container(
        height: 70,
        decoration: BoxDecoration(border: Border.all(color: c.line), borderRadius: BorderRadius.circular(8)),
        child: Icon(Icons.verified_user_outlined, color: c.faint),
      );
    }
    _make(Theme.of(context).brightness, Localizations.localeOf(context).languageCode);
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      SizedBox(height: 70, child: WebViewWidget(key: ValueKey(_look), controller: _web!)),
      if (_failed) ...[
        // it may not load at all here: the website's form is always there
        Row(children: [
          Expanded(child: Text(t.contactCheckFailed, style: TextStyle(fontSize: 12.5, color: c.dangerText, height: 1.5))),
          TextButton.icon(onPressed: _reload, icon: const Icon(Icons.refresh_rounded, size: 18), label: Text(t.retry)),
        ]),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: TextButton.icon(
            onPressed: () => openLink(context, contactPage),
            icon: const Icon(Icons.open_in_new_rounded, size: 18),
            label: Text(t.contactOnWebsite),
          ),
        ),
      ],
    ]);
  }
}
