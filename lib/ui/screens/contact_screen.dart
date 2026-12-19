// Contact us: a question, a problem or an idea, to the Talqin team (contact.dart), who answer by email. The name and
// email are the account's when signed in, and Talqin's social media are under the form. A page of the app's own, in
// the browser build too.
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../data/contact.dart';
import '../../l10n/app_localizations.dart';
import '../../services.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/social.dart';
import '../links.dart';

/// Opens the contact page.
void openContact(BuildContext context) => context.push('/settings/contact');

class ContactScreen extends StatefulWidget {
  final bool deleteShared; // asking to delete the recitations they shared: the message written for them
  const ContactScreen({super.key, this.deleteShared = false});

  @override
  State<ContactScreen> createState() => _ContactScreenState();
}

class _ContactScreenState extends State<ContactScreen> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: context.talqin.account.name ?? '');
  late final _email = TextEditingController(text: context.talqin.account.email ?? '');
  // asking to delete what they shared: with the install's random id (a guest's recordings are found by it)
  late final _message = TextEditingController(
      text: widget.deleteShared ? AppLocalizations.of(context).contactDeleteShared(context.talqin.settings.deviceId) : '');
  late ContactKind _kind = widget.deleteShared ? ContactKind.problem : ContactKind.question;
  bool _busy = false, _sent = false;
  String? _error;
  bool _away = false; // Talqin's server could not be reached: GitHub offered instead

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
    setState(() {
      _busy = true;
      _error = null;
    });
    final failed = await sendContact(
      kind: _kind,
      name: _name.text,
      email: _email.text,
      message: _message.text,
      lang: Localizations.localeOf(context).languageCode,
    );
    if (!mounted) return;
    setState(() {
      _busy = false;
      _sent = failed == null;
      _error = failed == null ? null : (failed.isEmpty ? t.contactNoConnection : failed);
      _away = failed != null && failed.isEmpty;
    });
  }

  /// A new GitHub issue with the message (cut to fit an address).
  String _issue() {
    final text = _message.text.trim();
    final title = text.split('\n').first.trim();
    return Uri.https('github.com', '/TalqinApp/talqin-app/issues/new', {
      'title': '[${_kind.tag}] ${title.length > 80 ? '${title.substring(0, 80)}…' : title}',
      'body': text.length > 3000 ? '${text.substring(0, 3000)}…' : text,
    }).toString();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    return Backdrop(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(title: Text(t.contactTitle), actions: const [HomeButton()]),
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
    InputDecoration field(String label, IconData icon) => InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon, color: c.primary),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
        );
    return Form(
      key: _form,
      child: MoreBelow.list(
        padding: EdgeInsets.fromLTRB(16, 4, 16, 28 + MediaQuery.paddingOf(context).bottom),
        children: [
          Text(t.contactHelp, style: TextStyle(fontSize: 14, color: c.soft, height: 1.6)),
          const SizedBox(height: 14),
          SegmentedButton<ContactKind>(
            showSelectedIcon: false,
            style: SegmentedButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 6)),
            segments: [
              // each on one line: a narrow phone makes the word a little smaller, never cuts it in two
              for (final (kind, icon, text) in [
                (ContactKind.question, Icons.help_outline_rounded, t.contactQuestion),
                (ContactKind.problem, Icons.bug_report_outlined, t.contactProblem),
                (ContactKind.idea, Icons.lightbulb_outline_rounded, t.contactIdea),
              ])
                ButtonSegment(
                  value: kind,
                  icon: Icon(icon, size: 18),
                  label: FittedBox(fit: BoxFit.scaleDown, child: Text(text, maxLines: 1, softWrap: false)),
                ),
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
          if (_error != null) ...[
            const SizedBox(height: 10),
            Note(kind: NoteKind.danger, child: Text(_error!)),
            if (_away) ...[
              // the server away for good, or this device offline: the same message as a public GitHub issue (no name,
              // no email in it)
              const SizedBox(height: 8),
              Text(t.contactGithubHelp, style: TextStyle(fontSize: 12.5, color: c.soft, height: 1.6)),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: TextButton.icon(
                  onPressed: () => openLink(context, _issue()),
                  icon: const Icon(Icons.open_in_new_rounded, size: 18),
                  label: Text(t.contactOnGithub),
                ),
              ),
            ],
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
          const SizedBox(height: 22),
          const FollowUs(),
        ],
      ),
    );
  }
}
