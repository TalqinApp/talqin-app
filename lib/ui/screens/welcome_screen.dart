// The first time the app opens: one page to choose the language and the look, then the dashboard.
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../data/library.dart';
import '../../l10n/app_localizations.dart';
import '../../services.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/fade_in.dart';

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  late final Services s = context.talqin;
  void _start() {
    if (s.library.index == null) return;
    s.settings.setupDone = true;
    s.settings.checkMistakes = false; // following: checking mistakes needs the judging server
    context.go('/'); // the dashboard: where the reader chooses what to do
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
                        // the same places in both languages (Arabic on the right): nothing moves under the finger
                        child: Row(textDirection: TextDirection.rtl, children: [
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
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: ready ? _start : null,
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
    final current = s.settings.locale.languageCode;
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
