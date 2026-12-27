// The settings, in groups: reciting, listening, the Quran's look, the app's look, notifications, Talqin
// (about it, and contacting the team: on the profile too), its social media, and at the bottom privacy (sharing
// recitations, on from the start, on its own page: turned off there, and what was shared deleted). The account and the
// app's other pages are on the profile (account_screen.dart).
import 'package:app_settings/app_settings.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../platform/desk.dart';
import '../../data/mushafs.dart';
import '../../data/reciters.dart';
import '../../l10n/app_localizations.dart';
import '../../recite/haptics.dart';
import '../../recite/listen.dart' show reciterSpeeds;
import '../../recite/sounds.dart';
import '../../services.dart';
import '../mushaf_look.dart';
import '../share_sheet.dart' show AboutYou;
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/sheet.dart';
import '../widgets/social.dart';
import 'contact_screen.dart';
import '../widgets/alert.dart';
import 'reciter_download_screen.dart' show ReciterDownloads;

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final s = context.talqin;
    return Backdrop(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(title: Text(t.settingsTitle), actions: const [HomeButton()]),
        body: ListenableBuilder(
          listenable: Listenable.merge([s.settings, s.library, s.account, s.recordings]),
          builder: (context, _) => MoreBelow.list(
            padding: EdgeInsets.fromLTRB(16, 4, 16, 28 + MediaQuery.paddingOf(context).bottom),
            // not const: each group reads the settings, so it must be built again when one changes
            children: [
              _Reciting(), // ignore: prefer_const_constructors
              _QuranLook(), // ignore: prefer_const_constructors
              _AppLook(), // ignore: prefer_const_constructors
              _Tours(), // ignore: prefer_const_constructors
              if (canRemind) _Notifications(), // ignore: prefer_const_constructors
              const _Talqin(),
              const _FollowUs(),
              _Privacy(), // ignore: prefer_const_constructors
            ],
          ),
        ),
      ),
    );
  }
}

/// A group: a card with its title at the top and its rows under a line.
class Group extends StatelessWidget {
  final String title;
  final List<Widget> children;
  const Group(this.title, this.children, {super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final rows = <Widget>[];
    for (final r in children) {
      if (rows.isNotEmpty) rows.add(Divider(height: 1, indent: 62, color: c.line));
      rows.add(r);
    }
    return Padding(
      padding: const EdgeInsets.only(top: 14),
      child: SoftCard(
        padding: EdgeInsets.zero,
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
            child: Text(title, style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700, color: c.text)),
          ),
          Divider(height: 1, color: c.line),
          ...rows,
          const SizedBox(height: 4),
        ]),
      ),
    );
  }
}

/// A row: its icon, its name (and a line under it), then a switch, a value or an arrow; a tap does [onTap].
class SettingRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool danger;
  const SettingRow(
      {super.key, required this.icon, required this.title, this.subtitle, this.trailing, this.onTap, this.danger = false});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
        child: Row(children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(color: danger ? c.dangerBg : c.primarySoft, borderRadius: BorderRadius.circular(11)),
            child: Icon(icon, size: 19, color: danger ? c.danger : c.primary),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15, color: danger ? c.dangerText : c.text)),
              if (subtitle != null) Text(subtitle!, style: TextStyle(fontSize: 12.5, color: c.soft, height: 1.5)),
            ]),
          ),
          if (trailing != null) trailing! else if (onTap != null) Icon(Icons.chevron_right_rounded, color: c.faint),
        ]),
      ),
    );
  }
}

/// A row with a switch (the whole row turns it).
class SwitchRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;
  const SwitchRow(
      {super.key, required this.icon, required this.title, this.subtitle, required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) => SettingRow(
        icon: icon,
        title: title,
        subtitle: subtitle,
        onTap: () => onChanged(!value),
        trailing: Switch(value: value, onChanged: onChanged),
      );
}

class _Reciting extends StatelessWidget {
  const _Reciting();

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final s = context.talqin.settings;
    final lang = Localizations.localeOf(context).languageCode;
    return Group(t.sectionReciting, [
      if (!kIsWeb && !onDesk) // no vibration in a browser or on a computer
        SwitchRow(
          icon: Icons.vibration_rounded,
          title: t.haptics,
          subtitle: t.hapticsHelp,
          value: s.haptics,
          onChanged: (v) {
            s.haptics = v;
            if (v) buzz(Buzz.medium); // to feel it is on
          },
        ),
      SwitchRow(
        icon: Icons.volume_up_rounded,
        title: t.sounds,
        subtitle: t.soundsHelp,
        value: s.sounds,
        onChanged: (v) {
          s.sounds = v;
          if (v) chime(); // to hear it is on
        },
      ),
      if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) // elsewhere the system chooses the microphone
        SettingRow(
          icon: Icons.headset_mic_rounded,
          title: t.micSetting,
          subtitle: switch (s.headsetMic) { null => t.micAsk, false => t.micDevice, true => t.micHeadset },
          onTap: () => _headsetMic(context),
        ),
      SettingRow(
        icon: Icons.headphones_rounded,
        title: t.settingListening,
        subtitle: '${reciterOf(s.reciter).name(lang)} · ×${_speed(s.reciterSpeed)}',
        onTap: () => context.push('/settings/listening'),
      ),
    ]);
  }
}

/// With Bluetooth earbuds connected: ask at the microphone (once each time the app opens), or always the device's, or
/// always theirs (mic_choice.dart).
Future<void> _headsetMic(BuildContext context) async {
  final s = context.talqin.settings;
  final t = AppLocalizations.of(context);
  final c = context.colors;
  Widget option(bool? v, String label) => SimpleDialogOption(
        key: ValueKey('headsetMic:$v'),
        onPressed: () {
          s.headsetMic = v;
          Navigator.pop(context);
        },
        child: Row(children: [
          Icon(s.headsetMic == v ? Icons.radio_button_checked_rounded : Icons.radio_button_off_rounded,
              color: s.headsetMic == v ? c.primary : c.faint),
          const SizedBox(width: 12),
          Expanded(child: Text(label)),
        ]),
      );
  await showDialog<void>(
    context: context,
    builder: (context) => SimpleDialog(title: Text(t.micSetting), children: [
      option(null, t.micAsk),
      option(false, t.micDevice),
      option(true, t.micHeadset),
    ]),
  );
}

String _speed(double v) => v == v.roundToDouble() ? v.toStringAsFixed(0) : '$v';

class _QuranLook extends StatelessWidget {
  const _QuranLook();

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final s = context.talqin;
    return Group(t.sectionQuranLook, [
      SettingRow(
        icon: Icons.menu_book_rounded,
        title: t.settingMushaf,
        subtitle: switch (s.mushafs.chosen) {
          MushafKind.maarifah => t.mushafMaarifah,
          MushafKind.shathili => t.mushafShathili,
          MushafKind.warsh6236 => t.mushafWarsh6236,
          MushafKind.kfqc => t.mushafKfqc,
          MushafKind.font => t.mushafMaghribi,
        },
        onTap: () => context.push('/settings/mushaf'),
      ),
    ]);
  }
}

class _AppLook extends StatelessWidget {
  const _AppLook();

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final s = context.talqin.settings;
    final themeName = switch (s.themeMode) {
      ThemeMode.light => t.themeLight,
      ThemeMode.dark => t.themeDark,
      ThemeMode.system => t.themeSystem,
    };
    return Group(t.sectionAppearance, [
      SettingRow(
        icon: Icons.language_rounded,
        title: t.language,
        subtitle: s.locale.languageCode == 'ar' ? 'العربية' : 'English',
        onTap: () => _choose<String>(context, t.language, s.locale.languageCode, const [('ar', 'العربية'), ('en', 'English')],
            (v) => s.locale = Locale(v)),
      ),
      SettingRow(
        icon: Icons.contrast_rounded,
        title: t.theme,
        subtitle: themeName,
        onTap: () => _choose<ThemeMode>(
            context,
            t.theme,
            s.themeMode,
            [(ThemeMode.system, t.themeSystem), (ThemeMode.light, t.themeLight), (ThemeMode.dark, t.themeDark)],
            (v) => s.themeMode = v),
      ),
    ]);
  }
}

/// The short walks through the pages (tour.dart): all of them again from the dashboard's, or none.
class _Tours extends StatelessWidget {
  const _Tours();

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final s = context.talqin.settings;
    return Group(t.tourSection, [
      SettingRow(
        key: const ValueKey('toursAgain'),
        icon: Icons.tour_outlined,
        title: t.tourAgain,
        subtitle: t.tourAgainHelp,
        onTap: () {
          s.resetTours();
          context.go('/'); // the dashboard's walk first, each page's when it opens
        },
      ),
    ]);
  }
}

/// One of a few choices, in a sheet; the sheet closes on a choice.
Future<void> _choose<T>(BuildContext context, String title, T now, List<(T, String)> all, ValueChanged<T> set) =>
    showSheet<void>(context, scrollControlled: false, builder: (sheet) {
      final c = sheet.colors;
      return Padding(
        padding: EdgeInsets.fromLTRB(12, 0, 12, 16 + MediaQuery.paddingOf(sheet).bottom),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 4, 12, 8),
            child: Text(title, style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: c.text)),
          ),
          for (final (v, label) in all)
            ListTile(
              title: Text(label, style: TextStyle(fontWeight: FontWeight.w700, color: c.text)),
              trailing: v == now ? Icon(Icons.check_circle_rounded, color: c.primary) : null,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              selected: v == now,
              selectedTileColor: c.primarySoft,
              onTap: () {
                set(v);
                Navigator.pop(sheet);
              },
            ),
        ]),
      );
    });

class _Notifications extends StatelessWidget {
  const _Notifications();

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return Group(t.sectionNotifications, [
      SettingRow(
        icon: Icons.notifications_active_outlined,
        title: t.wirdRemind,
        subtitle: t.settingRemindHelp,
        onTap: () => context.push('/wird?remind=1'), // the wird, at its reminder
      ),
      // the plans, at their reminder
      SettingRow(
        icon: Icons.school_outlined,
        title: t.lessonRemind,
        subtitle: t.settingLessonRemindHelp,
        onTap: () => context.push('/plans?remind=1'),
      ),
      // shown there unless the phone hides them: its own settings for Talqin's notifications
      if (!onDesk)
        SettingRow(
          icon: Icons.screen_lock_portrait_outlined,
          title: t.lockScreenTitle,
          subtitle: t.lockScreenHelp,
          onTap: () => AppSettings.openAppSettings(type: AppSettingsType.notification),
          trailing: Icon(Icons.open_in_new_rounded, size: 19, color: context.colors.faint),
        ),
    ]);
  }
}

/// Talqin: about it, and writing to the team.
class _Talqin extends StatelessWidget {
  const _Talqin();

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return Group(t.sectionTalqin, [
      SettingRow(
        icon: Icons.info_outline_rounded,
        title: t.aboutTalqin,
        subtitle: t.aboutTalqinHelp,
        onTap: () => context.push('/settings/about'),
      ),
      SettingRow(
        icon: Icons.mail_outline_rounded,
        title: t.contactTitle,
        subtitle: t.contactSubtitle,
        onTap: () => openContact(context),
      ),
    ]);
  }
}

/// Talqin's social media.
class _FollowUs extends StatelessWidget {
  const _FollowUs();

  @override
  Widget build(BuildContext context) => Group(AppLocalizations.of(context).followUs, const [
        Padding(padding: EdgeInsets.fromLTRB(14, 14, 14, 10), child: SocialLinks()),
      ]);
}

/// Privacy: sharing their recitations, on its own page (on or off, at a glance).
class _Privacy extends StatelessWidget {
  const _Privacy();

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final on = context.talqin.recordings.on; // by their own yes
    return Group(t.sectionPrivacy, [
      SettingRow(
        icon: Icons.record_voice_over_rounded,
        title: t.shareSwitch,
        subtitle: on ? t.shareIsOn : t.shareIsOff,
        onTap: () => context.push('/settings/sharing'),
      ),
    ]);
  }
}

/// Sharing their recitations (by their yes, for the reader or the guest): why it helps, on or off (off asked
/// once more), publishing in an open dataset, what they say about themselves (optional), and deleting what they shared.
class SharingScreen extends StatelessWidget {
  const SharingScreen({super.key});

  Future<void> _set(BuildContext context, bool on) async {
    final t = AppLocalizations.of(context);
    final r = context.talqin.recordings;
    if (!on) {
      final stop = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          icon: Icon(Icons.volunteer_activism_rounded, color: context.colors.primary, size: 34),
          title: Text(t.shareOffTitle, textAlign: TextAlign.center),
          content: Text(t.shareOffBody),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context, true), child: Text(t.shareStop)),
            FilledButton(onPressed: () => Navigator.pop(context, false), child: Text(t.shareKeep)),
          ],
        ),
      );
      if (stop != true) return;
    }
    await r.setSharing(on);
    if (on) {
      showAlert(t.shareThanks);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    final s = context.talqin;
    final r = s.recordings;
    return Backdrop(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(title: Text(t.shareSwitch), actions: const [HomeButton()]),
        body: ListenableBuilder(
          listenable: Listenable.merge([r, s.account]),
          builder: (context, _) {
            final on = r.on;
            return MoreBelow.list(
              padding: EdgeInsets.fromLTRB(16, 4, 16, 28 + MediaQuery.paddingOf(context).bottom),
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(6, 4, 6, 0),
                  child: Text(t.shareWhy, style: TextStyle(fontSize: 14, color: c.soft, height: 1.7)),
                ),
                Group(t.sectionPrivacy, [
                  SwitchRow(
                    icon: Icons.record_voice_over_rounded,
                    title: t.shareSwitch,
                    subtitle: s.account.signedIn ? t.shareSwitchHelp : t.shareSwitchHelpGuest,
                    value: on,
                    onChanged: (v) => _set(context, v),
                  ),
                  if (on || r.sharedAny) // what was shared stays until deleted: its publishing too can change
                    SwitchRow(
                      icon: Icons.public_rounded,
                      title: t.publishSwitch,
                      subtitle: t.publishSwitchHelp,
                      value: r.publishing,
                      onChanged: (v) => r.setPublishing(v),
                    ),
                ]),
                if (on)
                  Group(t.aboutYouTitle, [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 4, 12, 10),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                        Text(t.aboutYouHelp, style: TextStyle(fontSize: 12.5, color: c.soft, height: 1.5)),
                        const AboutYou(),
                      ]),
                    ),
                  ]),
                // deleting what was shared: asked for through the contact page (the team deletes it on the server)
                if (r.sharedAny)
                  Group(t.deleteShared, [
                    SettingRow(
                      icon: Icons.delete_outline_rounded,
                      title: t.deleteShared,
                      danger: true,
                      onTap: () => context.push('/settings/contact?about=delete-shared'),
                    ),
                  ]),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// The Mushaf's look and its text's size.
class MushafSettingsScreen extends StatefulWidget {
  final bool toDownload; // opened to download the whole Mushaf (from a page that could not be had): scrolled to it
  const MushafSettingsScreen({super.key, this.toDownload = false});

  @override
  State<MushafSettingsScreen> createState() => _MushafSettingsScreenState();
}

class _MushafSettingsScreenState extends State<MushafSettingsScreen> {
  final _download = GlobalKey();

  @override
  void initState() {
    super.initState();
    if (widget.toDownload) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final at = _download.currentContext;
        if (at != null) {
          Scrollable.ensureVisible(at,
              alignment: 1, duration: const Duration(milliseconds: 450), curve: Curves.easeInOutCubic);
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return Backdrop(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(title: Text(t.settingMushaf), actions: const [HomeButton()]),
        body: MoreBelow.list(
          padding: EdgeInsets.fromLTRB(18, 14, 18, 28 + MediaQuery.paddingOf(context).bottom),
          children: [MushafLook(downloads: true, downloadKey: _download)],
        ),
      ),
    );
  }
}

/// The reciter to listen to, and how fast; the reciters' audio on the phone (downloads; not in a browser).
class ListeningScreen extends StatelessWidget {
  const ListeningScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    final s = context.talqin;
    final lang = Localizations.localeOf(context).languageCode;
    return Backdrop(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(title: Text(t.settingListening), actions: const [HomeButton()]),
        body: ListenableBuilder(
          listenable: Listenable.merge([s.settings, s.player]),
          builder: (context, _) => MoreBelow.list(
            padding: EdgeInsets.fromLTRB(16, 4, 16, 28 + MediaQuery.paddingOf(context).bottom),
            children: [
              Group(t.planReciter, [
                for (final r in reciters)
                  SettingRow(
                    icon: Icons.record_voice_over_rounded,
                    title: r.name(lang),
                    onTap: () => s.settings.reciter = r.id,
                    trailing: Icon(
                        reciterOf(s.settings.reciter).id == r.id ? Icons.radio_button_checked_rounded : Icons.radio_button_off_rounded,
                        color: reciterOf(s.settings.reciter).id == r.id ? c.primary : c.faint),
                  ),
              ]),
              Group(t.settingSpeed, [
                Padding(
                  padding: const EdgeInsets.all(14),
                  child: SegmentedButton<double>(
                    showSelectedIcon: false,
                    segments: [for (final v in reciterSpeeds) ButtonSegment(value: v, label: Text('×${_speed(v)}'))],
                    selected: {s.player.speed},
                    onSelectionChanged: (v) => s.player.setSpeed(v.first),
                  ),
                ),
              ]),
              if (!kIsWeb) const ReciterDownloads(),
            ],
          ),
        ),
      ),
    );
  }
}
