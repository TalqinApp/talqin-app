// The settings: the account, language, look and text size, vibration, the server, and contacting the team, about the
// app and the privacy policy.
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../data/api.dart';
import '../../data/settings.dart' show devBuild;
import '../../l10n/app_localizations.dart';
import '../../recite/haptics.dart';
import '../../services.dart';
import '../links.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'account_screen.dart';
import 'contact_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final s = context.talqin;
    return Backdrop(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(title: Text(t.settingsTitle)),
        body: ListenableBuilder(
          listenable: Listenable.merge([s.settings, s.library, s.account]),
          builder: (context, _) => ListView(
            padding: EdgeInsets.fromLTRB(16, 0, 16, 28 + MediaQuery.paddingOf(context).bottom),
            // not const: each section reads the settings, so it must be built again when one changes
            children: [
              _Account(), // ignore: prefer_const_constructors
              _Appearance(), // ignore: prefer_const_constructors
              _Reciting(), // ignore: prefer_const_constructors
              if (devBuild) const _Server(), // the API's address: builds for trying only
              const _About(),
            ],
          ),
        ),
      ),
    );
  }
}

class _Group extends StatelessWidget {
  final String title;
  final List<Widget> children;
  const _Group(this.title, this.children);

  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        SectionLabel(title),
        SoftCard(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children),
        ),
      ]);
}

class _Row extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final Widget? below;
  const _Row({required this.icon, required this.title, this.subtitle, this.trailing, this.below});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(color: c.primarySoft, borderRadius: BorderRadius.circular(11)),
            child: Icon(icon, size: 19, color: c.primary),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15, color: c.text)),
              if (subtitle != null) Text(subtitle!, style: TextStyle(fontSize: 12.5, color: c.soft, height: 1.5)),
            ]),
          ),
          ?trailing,
        ]),
        if (below != null) ...[const SizedBox(height: 10), below!],
      ]),
    );
  }
}

/// Who is signed in (or a way to sign in), to the account's page.
class _Account extends StatelessWidget {
  const _Account();

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    final a = context.talqin.account;
    final name = a.name?.trim() ?? '';
    return _Group(t.sectionAccount, [
      InkWell(
        onTap: () => context.push('/account'),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: Row(children: [
            const AccountAvatar(size: 36),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Flexible(
                    child: Text(a.signedIn ? (name.isNotEmpty ? name : a.email ?? '') : t.signIn,
                        style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15, color: c.text)),
                  ),
                  if (!a.signedIn) ...[
                    // an account costs nothing
                    const SizedBox(width: 8),
                    Pill(
                      background: c.primarySoft,
                      foreground: c.primaryText,
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      leading: const Icon(Icons.verified_rounded),
                      child: Text(t.accountFree, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12)),
                    ),
                  ],
                ]),
                Text(a.signedIn ? a.email ?? t.accountSignedInWith : t.signInHelp,
                    style: TextStyle(fontSize: 12.5, color: c.soft, height: 1.5)),
              ]),
            ),
            Icon(Icons.chevron_right_rounded, color: c.faint),
          ]),
        ),
      ),
    ]);
  }
}

class _Appearance extends StatelessWidget {
  const _Appearance();

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final s = context.talqin.settings;
    final c = context.colors;
    return _Group(t.sectionAppearance, [
      _Row(
        icon: Icons.translate_rounded,
        title: t.language,
        // the same places in both languages (Arabic on the right): nothing moves under the finger
        below: Directionality(
          textDirection: TextDirection.rtl,
          child: SegmentedButton<String>(
            showSelectedIcon: false,
            segments: const [
              ButtonSegment(value: 'ar', label: Text('العربية')),
              ButtonSegment(value: 'en', label: Text('English')),
            ],
            selected: {s.locale.languageCode},
            onSelectionChanged: (v) => s.locale = Locale(v.first),
          ),
        ),
      ),
      Divider(indent: 62, color: c.line),
      _Row(
        icon: Icons.dark_mode_rounded,
        title: t.theme,
        below: SegmentedButton<ThemeMode>(
          showSelectedIcon: false,
          segments: [
            ButtonSegment(value: ThemeMode.system, label: Text(t.themeSystem)),
            ButtonSegment(value: ThemeMode.light, label: Text(t.themeLight)),
            ButtonSegment(value: ThemeMode.dark, label: Text(t.themeDark)),
          ],
          selected: {s.themeMode},
          onSelectionChanged: (v) => s.themeMode = v.first,
        ),
      ),
      Divider(indent: 62, color: c.line),
      _Row(
        icon: Icons.format_size_rounded,
        title: t.quranTextSize,
        below: Column(children: [
          Text('بِسْمِ اِ۬للَّهِ اِ۬لرَّحْمَٰنِ اِ۬لرَّحِيمِ',
              textDirection: TextDirection.rtl,
              textAlign: TextAlign.center,
              style: TextStyle(fontFamily: quranFont, fontSize: s.quranSize, height: 2, color: c.quranText)),
          Slider(
            value: s.quranSize,
            min: 18,
            max: 44,
            divisions: 13,
            onChanged: (v) => s.quranSize = v,
          ),
        ]),
      ),
    ]);
  }
}

class _Reciting extends StatelessWidget {
  const _Reciting();

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final s = context.talqin.settings;
    if (kIsWeb) return const SizedBox.shrink(); // no vibration in a browser
    return _Group(t.sectionReciting, [
      _Row(
        icon: Icons.vibration_rounded,
        title: t.haptics,
        subtitle: t.hapticsHelp,
        trailing: Switch(
            value: s.haptics,
            onChanged: (v) {
              s.haptics = v;
              if (v) buzz(Buzz.medium); // to feel it is on
            }),
      ),
    ]);
  }
}

class _Server extends StatefulWidget {
  const _Server();

  @override
  State<_Server> createState() => _ServerState();
}

class _ServerState extends State<_Server> {
  late final TextEditingController _text = TextEditingController(text: context.talqin.settings.api);
  String? _result;
  bool _ok = false;
  bool _testing = false;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _test() async {
    final t = AppLocalizations.of(context);
    setState(() => _testing = true);
    final api = Api(_text.text.trim().replaceAll(RegExp(r'/+$'), ''));
    try {
      final list = await api.getJson('/v1/riwayat') as List;
      _ok = true;
      _result = t.connectionOk(list.map((r) => (r as Map)['short']).join('، '));
    } on Object {
      _ok = false;
      _result = t.connectionFailed;
    } finally {
      api.close();
    }
    if (mounted) setState(() => _testing = false);
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    final s = context.talqin.settings;
    final changed = _text.text.trim().replaceAll(RegExp(r'/+$'), '') != s.api;
    return _Group(t.sectionServer, [
      _Row(
        icon: Icons.dns_rounded,
        title: t.serverAddress,
        subtitle: t.serverAddressHelp,
        below: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          TextField(
            controller: _text,
            textDirection: TextDirection.ltr,
            keyboardType: TextInputType.url,
            autocorrect: false,
            onChanged: (_) => setState(() => _result = null),
            decoration: const InputDecoration(hintText: 'http://192.168.1.10:8000'),
          ),
          const SizedBox(height: 10),
          Row(children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: _testing ? null : _test,
                icon: _testing
                    ? const SizedBox.square(dimension: 16, child: CircularProgressIndicator(strokeWidth: 2))
                    : const Icon(Icons.wifi_tethering_rounded, size: 18),
                label: Text(t.testConnection),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: FilledButton(
                onPressed: changed ? () => setState(() => s.api = _text.text) : null,
                child: Text(t.save),
              ),
            ),
          ]),
          if (_result != null) ...[
            const SizedBox(height: 8),
            Text(_result!, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: _ok ? c.primaryText : c.dangerText)),
          ],
        ]),
      ),
    ]);
  }
}

class _About extends StatelessWidget {
  const _About();

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    return _Group(t.sectionAbout, [
      InkWell(
        onTap: () => openContact(context),
        child: _Row(
          icon: Icons.mail_outline_rounded,
          title: t.contactTitle,
          subtitle: t.contactSubtitle,
          trailing: Icon(kIsWeb ? Icons.open_in_new_rounded : Icons.chevron_right_rounded, size: kIsWeb ? 19 : null, color: c.faint),
        ),
      ),
      Divider(indent: 62, color: c.line),
      InkWell(
        onTap: () => context.push('/settings/about'),
        child: _Row(
          icon: Icons.info_outline_rounded,
          title: t.sectionAbout,
          subtitle: t.aboutSubtitle,
          trailing: Icon(Icons.chevron_right_rounded, color: c.faint),
        ),
      ),
      Divider(indent: 62, color: c.line),
      InkWell(
        onTap: () => openLink(context, privacyPage),
        child: _Row(
          icon: Icons.privacy_tip_outlined,
          title: t.privacyPolicy,
          subtitle: t.privacyHelp,
          trailing: Icon(Icons.open_in_new_rounded, size: 19, color: c.faint),
        ),
      ),
    ]);
  }
}

