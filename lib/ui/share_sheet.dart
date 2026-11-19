// Sharing recitations to train Talqin (recordings.dart) is on from the start: the first-run steps say so (the account
// step), and the settings turn it off (and ask for what was shared to be deleted). A reader who turned it off, or
// answered "not now" before, keeps their choice. After the first run, what they may say about themselves.
import 'package:flutter/material.dart';

import '../data/countries.dart';
import '../l10n/app_localizations.dart';
import '../services.dart';
import 'theme.dart';
import 'widgets/sheet.dart';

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

/// Around the dashboard: sharing set on for the reader (or the guest) who never chose, once the choices kept with
/// their account were read (another install's choice comes first).
class ShareOn extends StatefulWidget {
  final Widget child;
  const ShareOn({super.key, required this.child});

  @override
  State<ShareOn> createState() => _ShareOnState();
}

class _ShareOnState extends State<ShareOn> {
  Services? _s;
  bool _setting = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_s != null) return;
    _s = context.talqin;
    _s!.account.addListener(_check);
    WidgetsBinding.instance.addPostFrameCallback((_) => _check());
  }

  Future<void> _check() async {
    final s = _s;
    if (!mounted || s == null || _setting || s.account.busy || s.recordings.sharing != null) return;
    _setting = true;
    try {
      await s.recordings.untilKnown(const Duration(seconds: 8));
      if (mounted && s.recordings.sharing == null) await s.recordings.setSharing(true);
    } finally {
      _setting = false;
    }
  }

  @override
  void dispose() {
    _s?.account.removeListener(_check);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
