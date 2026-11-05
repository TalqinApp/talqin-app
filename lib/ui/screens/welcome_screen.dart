// The first time the app opens: one page to choose the language and the look, and (only when the server cannot be
// reached) its address. Then straight into Al-Fatihah: reciting from memory when the server answers (it judges the
// words), else following.
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../data/api.dart';
import '../../data/library.dart';
import '../../data/settings.dart';
import '../../l10n/app_localizations.dart';
import '../../services.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/fade_in.dart';

enum _Server { checking, ok, failed }

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  late final Services s = context.talqin;
  late final TextEditingController _address = TextEditingController(text: s.settings.api);
  _Server _server = _Server.checking;
  bool _testing = false;
  String? _result; // what the last test said
  bool _resultOk = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _check());
  }

  @override
  void dispose() {
    _address.dispose();
    super.dispose();
  }

  String get _typed => _address.text.trim().replaceAll(RegExp(r'/+$'), '');

  /// Does the server at [address] answer?
  Future<bool> _reaches(String address) async {
    final api = Api(address);
    try {
      await api.getJson('/v1/riwayat');
      return true;
    } on Object {
      return false;
    } finally {
      api.close();
    }
  }

  Future<void> _check() async {
    setState(() => _server = _Server.checking);
    final ok = await _reaches(s.settings.api);
    if (mounted) setState(() => _server = ok ? _Server.ok : _Server.failed);
  }

  Future<void> _test() async {
    final t = AppLocalizations.of(context);
    setState(() => _testing = true);
    final ok = await _reaches(_typed);
    if (!mounted) return;
    setState(() {
      _testing = false;
      _resultOk = ok;
      _result = ok ? t.setupServerOk : t.connectionFailed;
    });
  }

  Future<void> _save() async {
    s.settings.api = _typed; // the library reloads from the new address (services.dart)
    setState(() => _result = null);
    await _check();
  }

  void _start() {
    final index = s.library.index;
    if (index == null) return;
    s.settings.setupDone = true;
    final mode = _server == _Server.ok ? Mode.memorize : Mode.follow;
    context.go('/recite/${mode.name}?word=${index.startWord(1, 1)}');
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    var n = 0;
    Duration d() => Duration(milliseconds: 70 * n++);
    return Backdrop(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: ListenableBuilder(
            listenable: Listenable.merge([s.settings, s.library]),
            builder: (context, _) {
              final ready = s.library.state == LibraryState.ready;
              return Column(children: [
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(20, 28, 20, 12),
                    children: [
                      FadeIn(delay: d(), child: const Center(child: LogoTile(size: 76))),
                      const SizedBox(height: 18),
                      FadeIn(
                        delay: d(),
                        child: Text(t.welcomeTitle,
                            textAlign: TextAlign.center,
                            style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700, color: c.text, height: 1.4)),
                      ),
                      const SizedBox(height: 6),
                      FadeIn(
                        delay: d(),
                        child: Text(t.homeHeadline,
                            textAlign: TextAlign.center, style: TextStyle(fontSize: 14.5, color: c.soft, height: 1.6)),
                      ),
                      const SizedBox(height: 26),
                      FadeIn(delay: d(), child: SectionLabel(t.language)),
                      FadeIn(
                        delay: d(),
                        child: Row(children: [
                          Expanded(child: _languageTile('ar', 'العربية')),
                          const SizedBox(width: 10),
                          Expanded(child: _languageTile('en', 'English')),
                        ]),
                      ),
                      FadeIn(delay: d(), child: SectionLabel(t.theme)),
                      FadeIn(
                        delay: d(),
                        child: Row(children: [
                          Expanded(child: _themeTile(ThemeMode.system, Icons.brightness_auto_rounded, t.themeSystem)),
                          const SizedBox(width: 10),
                          Expanded(child: _themeTile(ThemeMode.light, Icons.light_mode_rounded, t.themeLight)),
                          const SizedBox(width: 10),
                          Expanded(child: _themeTile(ThemeMode.dark, Icons.dark_mode_rounded, t.themeDark)),
                        ]),
                      ),
                      const SizedBox(height: 18),
                      AnimatedSize(
                        duration: const Duration(milliseconds: 280),
                        curve: Curves.easeOutCubic,
                        alignment: Alignment.topCenter,
                        child: _serverPart(t, c, ready),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                    if (ready && _server != _Server.checking)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Text(_server == _Server.ok ? t.setupStartsMemorize : t.setupStartsFollow,
                            textAlign: TextAlign.center, style: TextStyle(fontSize: 13, color: c.soft, height: 1.5)),
                      ),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: ready && _server != _Server.checking ? _start : null,
                        icon: const Icon(Icons.arrow_forward_rounded),
                        label: Text(t.setupStart),
                      ),
                    ),
                  ]),
                ),
              ]);
            },
          ),
        ),
      ),
    );
  }

  Widget _languageTile(String code, String label) {
    final current = s.settings.locale?.languageCode ?? Localizations.localeOf(context).languageCode;
    return _Choice(
      selected: current == code,
      onTap: () => s.settings.locale = Locale(code),
      child: Text(label, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
    );
  }

  Widget _themeTile(ThemeMode mode, IconData icon, String label) => _Choice(
        selected: s.settings.themeMode == mode,
        onTap: () => s.settings.themeMode = mode,
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Icon(icon, size: 22),
          const SizedBox(height: 4),
          Text(label, style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700)),
        ]),
      );

  /// The server: a small line while it is checked or once it answers; its address to fix when it does not.
  Widget _serverPart(AppLocalizations t, TalqinColors c, bool ready) {
    switch (_server) {
      case _Server.checking:
        return Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          SizedBox.square(dimension: 14, child: CircularProgressIndicator(strokeWidth: 2, color: c.soft)),
          const SizedBox(width: 10),
          Text(t.setupChecking, style: TextStyle(color: c.soft, fontSize: 13.5)),
        ]);
      case _Server.ok:
        return Center(
          child: Pill(
            background: c.primarySoft,
            foreground: c.primaryText,
            leading: const Icon(Icons.check_circle_rounded),
            child: Text(t.setupServerOk, style: const TextStyle(fontWeight: FontWeight.w700)),
          ),
        );
      case _Server.failed:
        return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          SectionLabel(t.serverAddress),
          SoftCard(
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Note(kind: NoteKind.danger, child: Text(ready ? t.setupServerFailed : '${t.setupServerFailed} ${t.setupNeedsText}')),
              const SizedBox(height: 12),
              TextField(
                controller: _address,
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
                  child: FilledButton(onPressed: _save, child: Text(t.save)),
                ),
              ]),
              if (_result != null) ...[
                const SizedBox(height: 8),
                Text(_result!,
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: _resultOk ? c.primaryText : c.dangerText)),
              ],
            ]),
          ),
        ]);
    }
  }
}

/// A choice in a row of choices: the selected one is tinted emerald, with a border.
class _Choice extends StatelessWidget {
  final bool selected;
  final VoidCallback onTap;
  final Widget child;
  const _Choice({required this.selected, required this.onTap, required this.child});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      decoration: BoxDecoration(
        color: selected ? c.primarySoft : c.card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: selected ? c.primary : c.line, width: selected ? 1.6 : 1),
      ),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
            child: DefaultTextStyle.merge(
              style: TextStyle(color: selected ? c.primaryText : c.text),
              child: IconTheme.merge(
                data: IconThemeData(color: selected ? c.primary : c.soft),
                child: Center(child: child),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
