// Asking the reader whether to share their recitations to train Talqin (recordings.dart): a guest after the first
// start, a reader when they sign in (unless they said yes as a guest), and a reader who said "not now" again later,
// a few times (nudge_sheet.dart). Only their tap on "Share" says yes; closing the sheet any other way is "not now"
// (they can turn it on in their account page). After a yes: what they say about themselves (each optional), then
// whether their recordings may be published in an open dataset.
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../data/countries.dart';
import '../data/library.dart';
import '../data/nudges.dart';
import '../l10n/app_localizations.dart';
import '../services.dart';
import 'nudge_sheet.dart' show askedOnce;
import 'theme.dart';
import 'widgets/sheet.dart';

bool _asking = false;

/// The questions; the answers are kept for the account (or for the guest). [again]: a reminder to a reader who said
/// "not now"; [noMore]: they can ask not to be asked again.
Future<void> askToShare(BuildContext context, {bool again = false, VoidCallback? noMore}) async {
  final s = context.talqin;
  final recordings = s.recordings;
  if (_asking || (again ? recordings.sharing == true : recordings.sharing != null)) return;
  _asking = true;
  try {
    // signed in: the answers kept with the account (given on another install) come first; asked only without them
    if (!recordings.choicesKnown) {
      await recordings.untilKnown(const Duration(seconds: 8));
      if (!context.mounted || (again ? recordings.sharing == true : recordings.sharing != null)) return;
    }
    askedOnce();
    // a question: answered with its buttons (yes, or not now), not closed by a tap beside it
    await showSheet<void>(context, mustAnswer: true, builder: (context) => _ShareSheet(noMore: noMore));
    if (recordings.sharing == null) await recordings.setSharing(false, notNow: true); // closed without a yes: not now
    final uid = s.account.uid;
    // a reader's first "not now": reminded later, a few times
    if (!again && uid != null && recordings.sharing == false) Nudges(s.settings).shown(NudgeKind.share, uid: uid, now: DateTime.now());
  } finally {
    _asking = false;
  }
}

class _ShareSheet extends StatefulWidget {
  final VoidCallback? noMore;
  const _ShareSheet({this.noMore});

  @override
  State<_ShareSheet> createState() => _ShareSheetState();
}

class _ShareSheetState extends State<_ShareSheet> {
  int _step = 0; // whether to share, about them, whether to publish

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    final s = context.talqin;
    final r = s.recordings;
    List<Widget> head(IconData icon, String title, String body) => [
          Center(
            child: Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(color: c.primarySoft, borderRadius: BorderRadius.circular(18)),
              child: Icon(icon, color: c.primary, size: 28),
            ),
          ),
          const SizedBox(height: 14),
          Text(title, textAlign: TextAlign.center, style: TextStyle(fontSize: 19, fontWeight: FontWeight.w700, color: c.text)),
          const SizedBox(height: 8),
          Text(body, textAlign: TextAlign.center, style: TextStyle(fontSize: 14.5, color: c.soft, height: 1.6)),
        ];
    Widget main(String label, IconData? icon, VoidCallback onPressed) => SizedBox(
          height: 50,
          child: icon == null
              ? FilledButton(onPressed: onPressed, child: Text(label))
              : FilledButton.icon(onPressed: onPressed, icon: Icon(icon, size: 19), label: Text(label)),
        );
    final children = switch (_step) {
      0 => [
          ...head(Icons.record_voice_over_rounded, t.shareTitle, s.account.signedIn ? t.shareBody : t.shareBodyGuest),
          const SizedBox(height: 10),
          if (!kIsWeb) // a browser sends right away
            Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              Icon(Icons.wifi_rounded, size: 17, color: c.primary),
              const SizedBox(width: 6),
              Flexible(child: Text(t.shareWifiNote, style: TextStyle(fontSize: 13, color: c.soft))),
            ]),
          const SizedBox(height: 8),
          Text(t.shareKeptNote, textAlign: TextAlign.center, style: TextStyle(fontSize: 12.5, color: c.soft, height: 1.5)),
          const SizedBox(height: 18),
          main(t.shareYes, Icons.handshake_rounded, () async {
            await r.setSharing(true);
            if (mounted) setState(() => _step = 1);
          }),
          const SizedBox(height: 6),
          TextButton(onPressed: () => Navigator.pop(context), child: Text(t.shareNo)),
          if (widget.noMore != null)
            TextButton(
              onPressed: () {
                widget.noMore!();
                Navigator.pop(context);
              },
              child: Text(t.shareNoMore, style: TextStyle(color: c.soft, fontSize: 13)),
            ),
        ],
      1 => [
          ...head(Icons.person_outline_rounded, t.aboutYouTitle, t.aboutYouHelp),
          const SizedBox(height: 6),
          const AboutYou(),
          const SizedBox(height: 18),
          main(t.aboutYouNext, null, () => setState(() => _step = 2)),
        ],
      _ => [
          ...head(Icons.public_rounded, t.publishTitle, t.publishBody),
          const SizedBox(height: 18),
          main(t.publishYes, Icons.check_rounded, () {
            r.setPublishing(true);
            Navigator.pop(context);
          }),
          const SizedBox(height: 6),
          TextButton(
            onPressed: () {
              r.setPublishing(false);
              Navigator.pop(context);
            },
            child: Text(t.publishNo),
          ),
        ],
    };
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
      child: AnimatedSize(
        duration: const Duration(milliseconds: 200),
        alignment: Alignment.topCenter,
        child: Column(
          key: ValueKey(_step),
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: children,
        ),
      ),
    );
  }
}

/// What the reader says about themselves for their shared recitations (sex, age range, tajweed), each optional.
class AboutYou extends StatelessWidget {
  const AboutYou({super.key});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    final r = context.talqin.recordings;
    return ListenableBuilder(
      listenable: r,
      builder: (context, _) {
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
        return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          choice(t.sexLabel, 'sex', [('M', t.sexMale), ('F', t.sexFemale)]),
          choice(t.ageLabel, 'age', [
            ('under_18', t.ageUnder18),
            ('18_25', '18–25'),
            ('26_35', '26–35'),
            ('36_50', '36–50'),
            ('over_50', t.ageOver50),
          ]),
          choice(t.tajweedLabel, 'tajweed', [('knows', t.tajweedKnows), ('unknown', t.tajweedUnknown)]),
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: InkWell(
              onTap: () => _pickCountry(context, details['country']),
              borderRadius: BorderRadius.circular(14),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Row(children: [
                  Expanded(child: Text(t.countryLabel, style: TextStyle(fontSize: 14, color: c.text))),
                  Text(_countryText(t, Localizations.localeOf(context).languageCode, details['country']),
                      style: TextStyle(fontSize: 14, color: c.primaryText, fontWeight: FontWeight.w700)),
                  const SizedBox(width: 4),
                  Icon(Icons.arrow_drop_down_rounded, color: c.soft),
                ]),
              ),
            ),
          ),
        ]);
      },
    );
  }
}

/// The country as shown: its flag and name, or "not said".
String _countryText(AppLocalizations t, String lang, String? code) {
  final name = code == null ? null : countryName(code, lang);
  return name == null ? t.notSaid : '${flagOf(code!)}  $name';
}

/// Every country (Algeria first, not chosen for them), to search and pick one, or "not said".
Future<void> _pickCountry(BuildContext context, String? current) =>
    showSheet<void>(context, builder: (context) => _CountryPicker(current: current));

class _CountryPicker extends StatefulWidget {
  final String? current;
  const _CountryPicker({required this.current});

  @override
  State<_CountryPicker> createState() => _CountryPickerState();
}

class _CountryPickerState extends State<_CountryPicker> {
  String _q = '';

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    final r = context.talqin.recordings;
    final lang = Localizations.localeOf(context).languageCode;
    final q = _q.trim().toLowerCase();
    bool matches(String code, String ar, String en) =>
        q.isEmpty || ar.contains(q) || en.toLowerCase().contains(q) || code.toLowerCase() == q;
    final shown = [
      for (final (code, ar, en) in countries)
        if (matches(code, ar, en)) (code, lang == 'ar' ? ar : en),
    ];
    void pick(String? code) {
      r.setDetail('country', code);
      Navigator.pop(context);
    }

    return SizedBox(
      height: MediaQuery.sizeOf(context).height * 0.8,
      child: Column(children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
          child: TextField(
            autofocus: false,
            onChanged: (v) => setState(() => _q = v),
            decoration: InputDecoration(
              hintText: t.countrySearch,
              prefixIcon: const Icon(Icons.search_rounded),
              isDense: true,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
            ),
          ),
        ),
        Expanded(
          child: ListView(padding: EdgeInsets.only(bottom: 16 + MediaQuery.paddingOf(context).bottom), children: [
            if (q.isEmpty)
              ListTile(
                leading: Icon(Icons.public_off_rounded, color: c.soft),
                title: Text(t.notSaid, style: TextStyle(color: c.text)),
                trailing: widget.current == null ? Icon(Icons.check_rounded, color: c.primary) : null,
                onTap: () => pick(null),
              ),
            for (final (code, name) in shown)
              ListTile(
                leading: Text(flagOf(code), style: const TextStyle(fontSize: 24)),
                title: Text(name, style: TextStyle(color: c.text)),
                trailing: code == widget.current ? Icon(Icons.check_rounded, color: c.primary) : null,
                onTap: () => pick(code),
              ),
          ]),
        ),
      ]),
    );
  }
}

/// Around a screen: asks when the reader (or the guest) was not asked yet, once the texts are ready and while this
/// screen is the one shown: a guest at the first start, a reader right after signing in.
class ShareAsk extends StatefulWidget {
  final Widget child;
  const ShareAsk({super.key, required this.child});

  @override
  State<ShareAsk> createState() => _ShareAskState();
}

class _ShareAskState extends State<ShareAsk> {
  Services? _s;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_s != null) return;
    _s = context.talqin;
    _s!.account.addListener(_check);
    _s!.library.addListener(_check);
    WidgetsBinding.instance.addPostFrameCallback((_) => _check());
  }

  void _check() {
    final s = _s;
    if (!mounted || s == null || s.account.busy || s.recordings.sharing != null) return;
    if (s.library.state != LibraryState.ready || ModalRoute.of(context)?.isCurrent == false) return;
    askToShare(context);
  }

  @override
  void dispose() {
    _s?.account.removeListener(_check);
    _s?.library.removeListener(_check);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
