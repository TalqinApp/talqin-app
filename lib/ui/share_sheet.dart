// Sharing recitations to train Talqin (recordings.dart): asked over the dashboard, with what is sent, where, and why,
// before anything is kept (Google Play's User Data policy: told in the app as it is used, not only in the terms, and a
// tap to agree, with a way to say no). OK is the big button; then, optionally, what they say about themselves. After a
// "no thanks", reminded twice at most (a day later, then three days after: Recordings.remindAfter), the first reminder
// with "don't ask me again". The settings turn it on or off later (and ask for what was shared to be deleted); a reader
// who turned it off there is never asked.
import 'package:flutter/material.dart';

import '../data/countries.dart';
import '../l10n/app_localizations.dart';
import '../services.dart';
import 'theme.dart';
import 'widgets/common.dart';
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

/// Around the dashboard: the question about sharing, for the reader (or the guest) who never answered it, or said no
/// thanks long enough ago (Recordings.asks), once the choices kept with their account were read (another install's
/// answer comes first). Looked at when the dashboard shows and when the app comes back to the front (a phone keeps it
/// in memory for days), shown at most once in 12 hours. Closed without an answer (back, a tap beside it): nothing
/// shared, asked again later.
class ShareAsk extends StatefulWidget {
  final Widget child;
  const ShareAsk({super.key, required this.child});

  /// Tests: asked again in this same run of the app.
  @visibleForTesting
  static void debugAskAgain() => _ShareAskState._shownAt = null;

  @override
  State<ShareAsk> createState() => _ShareAskState();
}

class _ShareAskState extends State<ShareAsk> with WidgetsBindingObserver {
  static DateTime? _shownAt; // the last time it was shown, while the app stays in memory
  static const _gap = Duration(hours: 12);
  Services? _s;
  bool _waiting = false;

  bool get _shownLately => _shownAt != null && DateTime.now().difference(_shownAt!) < _gap;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _later(); // back to the front: as if opened again
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_s == null) {
      _s = context.talqin;
      _s!.account.addListener(_later);
      _s!.recordings.addListener(_later);
    }
    ModalRoute.isCurrentOf(context); // told again when a page or sheet over the dashboard closes
    _later();
  }

  void _later() {
    WidgetsBinding.instance.addPostFrameCallback((_) => _check());
    WidgetsBinding.instance.ensureVisualUpdate();
  }

  Future<void> _check() async {
    final s = _s;
    if (_shownLately || _waiting || !mounted || s == null || s.account.busy) return;
    _waiting = true;
    try {
      await s.recordings.untilKnown(const Duration(seconds: 8));
    } finally {
      _waiting = false;
    }
    if (_shownLately || !mounted || !s.recordings.asks || ModalRoute.of(context)?.isCurrent == false) return;
    _shownAt = DateTime.now();
    final r = s.recordings;
    // closed only by its own buttons or its X (not a tap beside it, a drag down, or the phone's back): never by chance
    await showSheet<void>(context,
        mustAnswer: true,
        builder: (_) => PopScope(canPop: false, child: _AskSheet(reminder: r.reminding, last: r.lastReminder)));
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _s?.account.removeListener(_later);
    _s?.recordings.removeListener(_later);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

/// What is sent, where and why, what is not done with it, and how to stop; OK (big) or no thanks. A [reminder] (not
/// the [last]): not now, or don't ask me again. After OK: thanks, and what they may say about themselves (optional).
class _AskSheet extends StatefulWidget {
  final bool reminder, last;
  const _AskSheet({required this.reminder, required this.last});

  @override
  State<_AskSheet> createState() => _AskSheetState();
}

class _AskSheetState extends State<_AskSheet> {
  bool _agreed = false;

  Future<void> _agree() async {
    await context.talqin.recordings.setSharing(true);
    if (mounted) setState(() => _agreed = true);
  }

  /// No thanks (or not now): reminded later; [never]: don't ask me again (as off in the settings).
  Future<void> _decline({bool never = false}) async {
    final r = context.talqin.recordings;
    never ? await r.setSharing(false) : await r.notNow();
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    final points = [
      (Icons.mic_rounded, t.shareAskWhat),
      (Icons.lock_rounded, t.shareAskNot),
      (Icons.toggle_on_rounded, t.shareAskStop),
    ];
    final sheet = MoreBelow(
      inSheet: true,
      builder: (scroll) => SingleChildScrollView(
        controller: scroll,
        padding: EdgeInsets.fromLTRB(22, 4, 22, 20 + MediaQuery.paddingOf(context).bottom),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Center(
            child: Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(color: c.primarySoft, shape: BoxShape.circle),
              child: Icon(_agreed ? Icons.favorite_rounded : Icons.volunteer_activism_rounded, size: 32, color: c.primary),
            ),
          ),
          const SizedBox(height: 14),
          Text(_agreed ? t.shareAskThanks : (widget.reminder ? t.shareAskAgainTitle : t.shareAskTitle),
              textAlign: TextAlign.center, style: TextStyle(fontSize: 19, fontWeight: FontWeight.w700, color: c.text)),
          const SizedBox(height: 8),
          if (!_agreed) ...[
            Text(t.shareAskBody, style: TextStyle(fontSize: 14.5, color: c.text, height: 1.7)),
            const SizedBox(height: 10),
            for (final (icon, text) in points)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Padding(padding: const EdgeInsets.only(top: 2), child: Icon(icon, size: 19, color: c.primary)),
                  const SizedBox(width: 10),
                  Expanded(child: Text(text, style: TextStyle(fontSize: 13.5, color: c.soft, height: 1.6))),
                ]),
              ),
            const SizedBox(height: 22),
            SizedBox(height: 52, child: FilledButton(onPressed: _agree, child: Text(t.shareAskOk))),
            const SizedBox(height: 4),
            // the first question, or the last reminder: no thanks; a reminder before it: not now, or never again
            if (!widget.reminder || widget.last)
              TextButton(
                onPressed: _decline,
                style: TextButton.styleFrom(foregroundColor: c.soft),
                child: Text(t.shareAskNo),
              )
            else
              Row(children: [
                Expanded(
                  child: TextButton(
                    onPressed: _decline,
                    style: TextButton.styleFrom(foregroundColor: c.soft),
                    child: Text(t.shareAskLater),
                  ),
                ),
                Expanded(
                  child: TextButton(
                    onPressed: () => _decline(never: true),
                    style: TextButton.styleFrom(foregroundColor: c.soft),
                    child: Text(t.shareNoMore, textAlign: TextAlign.center),
                  ),
                ),
              ]),
          ] else ...[
            Text(t.shareAskAbout, textAlign: TextAlign.center, style: TextStyle(fontSize: 14, color: c.soft, height: 1.6)),
            const SizedBox(height: 6),
            const AboutYou(),
            const SizedBox(height: 20),
            SizedBox(height: 52, child: FilledButton(onPressed: () => Navigator.pop(context), child: Text(t.done))),
          ],
        ]),
      ),
    );
    // its X at the line's end (left in Arabic, right in English): closed with no answer (asked again another time)
    return Stack(children: [
      sheet,
      PositionedDirectional(
        top: -14,
        end: 6,
        child: IconButton(
          tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
          onPressed: () => Navigator.pop(context),
          icon: Icon(Icons.close_rounded, color: c.soft),
        ),
      ),
    ]);
  }
}
