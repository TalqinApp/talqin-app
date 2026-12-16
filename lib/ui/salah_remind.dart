// A reminder by the prayers (salah.dart), inside a reminder's card (RemindCard): the reader's town, which prayers with
// today's adhan of each, how long before or after it, and how the times are worked out. The town from the phone's
// location or chosen from the list (showPlaceSheet); the way of working out the times as the country does, or chosen
// (showMethodSheet).
import 'package:app_settings/app_settings.dart';
import 'package:flutter/material.dart';

import '../platform/desk.dart';
import '../data/here.dart';
import '../data/salah.dart';
import '../data/settings.dart';
import '../l10n/app_localizations.dart';
import '../services.dart';
import 'screens/wird_screen.dart' show timeText;
import 'theme.dart';
import 'widgets/common.dart';
import 'widgets/sheet.dart';

String salahName(AppLocalizations t, Salah s) => switch (s) {
      Salah.fajr => t.salahFajr,
      Salah.dhuhr => t.salahDhuhr,
      Salah.asr => t.salahAsr,
      Salah.maghrib => t.salahMaghrib,
      Salah.isha => t.salahIsha,
    };

/// "15 minutes after the adhan", "at the adhan", ...
String offsetText(AppLocalizations t, int offset) => switch (offset) {
      0 => t.remindAtAdhan,
      60 => t.remindHourAfter,
      -60 => t.remindHourBefore,
      > 0 => t.remindAfterAdhan(offset),
      _ => t.remindBeforeAdhan(-offset),
    };

/// The prayers chosen, in their order ("every prayer" for the five).
String prayersText(AppLocalizations t, Set<Salah> prayers) => prayers.length == Salah.values.length
    ? t.salahAll
    : [for (final s in Salah.values) if (prayers.contains(s)) salahName(t, s)].join(t.localeName == 'ar' ? '، ' : ', ');

/// Today's adhan of each prayer at the reader's place (minutes of the day, on the phone's clock).
Map<Salah, int> todayAdhan(Settings s, PrayerPlace place) => {
      for (final e in salahTimes(place, DateTime.now(), s.prayerMethod, hanafi: s.prayerHanafi).entries)
        e.key: e.value.toLocal().hour * 60 + e.value.toLocal().minute,
    };

/// The reminder [kind]'s choices when it goes by the prayers: under its switch, in its card.
class SalahRemindPart extends StatelessWidget {
  final String kind; // 'wird', 'lessons'
  final SalahRemind remind;
  const SalahRemindPart({super.key, required this.kind, required this.remind});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    final s = context.talqin.settings;
    final place = s.prayerPlace;
    final lang = t.localeName;
    final adhan = place == null ? null : todayAdhan(s, place);
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      // the town
      Row(children: [
        const SizedBox(width: 4),
        Icon(place?.gps ?? false ? Icons.my_location_rounded : Icons.location_city_rounded, size: 19, color: c.soft),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
              place == null
                  ? t.salahPlaceNone
                  : place.gps
                      ? t.salahGpsNear(place.name(lang))
                      : place.name(lang),
              style: TextStyle(fontSize: 14, color: c.text, height: 1.4)),
        ),
        TextButton(
          onPressed: () async {
            final p = await showPlaceSheet(context);
            if (p != null) s.prayerPlace = p;
          },
          child: Text(place == null ? t.salahPlaceChoose : t.salahPlaceChange),
        ),
      ]),
      if (place != null && adhan != null) ...[
        const SizedBox(height: 10),
        Padding(
          padding: const EdgeInsetsDirectional.only(start: 4),
          child: Text(t.salahWhich, style: TextStyle(fontSize: 14, color: c.text)),
        ),
        const SizedBox(height: 8),
        // each prayer with today's adhan: tapped, chosen or not (chosen: filled, with a tick)
        Wrap(spacing: 8, runSpacing: 8, children: [
          for (final p in Salah.values)
            _PrayerChip(
              name: salahName(t, p),
              time: timeText(context, adhan[p]!),
              on: remind.prayers.contains(p),
              onTap: () => s.setRemindSalah(
                  kind,
                  remind.copyWith(
                      prayers: remind.prayers.contains(p) ? ({...remind.prayers}..remove(p)) : {...remind.prayers, p})),
            ),
        ]),
        if (remind.prayers.isEmpty) ...[
          const SizedBox(height: 6),
          Text(t.salahNone, style: TextStyle(fontSize: 13, color: c.warnText)),
        ],
        const SizedBox(height: 10),
        // how long before or after the adhan
        Row(children: [
          const SizedBox(width: 4),
          Expanded(child: Text(t.wirdRemindTime, style: TextStyle(fontSize: 14, color: c.text))),
          DropdownButton<int>(
            value: SalahRemind.offsets.contains(remind.offset) ? remind.offset : 15,
            underline: const SizedBox.shrink(),
            borderRadius: BorderRadius.circular(14),
            items: [
              for (final o in SalahRemind.offsets)
                DropdownMenuItem(value: o, child: Text(offsetText(t, o), style: const TextStyle(fontSize: 14))),
            ],
            onChanged: (o) {
              if (o != null) s.setRemindSalah(kind, remind.copyWith(offset: o));
            },
          ),
        ]),
        // how the times are worked out
        InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: () => showMethodSheet(context),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(4, 8, 4, 8),
            child: Row(children: [
              Icon(Icons.tune_rounded, size: 17, color: c.soft),
              const SizedBox(width: 8),
              Expanded(
                child: Text('${t.salahMethod}: ${t.methodName(s.prayerMethod)}',
                    style: TextStyle(fontSize: 13, color: c.soft, height: 1.4)),
              ),
              Icon(Icons.chevron_right_rounded, size: 18, color: c.faint),
            ]),
          ),
        ),
        Padding(
          padding: const EdgeInsetsDirectional.only(start: 4, top: 2),
          child: Text(t.salahTimesNote, style: TextStyle(fontSize: 12, color: c.soft, height: 1.4)),
        ),
      ],
    ]);
  }
}

/// A prayer to remind at, with today's adhan: chosen, filled with the app's colour and ticked; else plain, an empty
/// circle.
class _PrayerChip extends StatelessWidget {
  final String name, time;
  final bool on;
  final VoidCallback onTap;
  const _PrayerChip({required this.name, required this.time, required this.on, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final fg = on ? c.onPrimary : c.text;
    return Semantics(
      selected: on,
      button: true,
      child: Material(
        color: on ? c.primary : c.card,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14), side: BorderSide(color: on ? c.primary : c.line, width: 1.5)),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(10, 8, 14, 8),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              Icon(on ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
                  size: 20, color: on ? c.onPrimary : c.faint),
              const SizedBox(width: 8),
              Column(mainAxisSize: MainAxisSize.min, children: [
                Text(name, style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700, color: fg)),
                Text(time, style: TextStyle(fontSize: 12, color: on ? c.onPrimary.withValues(alpha: 0.85) : c.soft)),
              ]),
            ]),
          ),
        ),
      ),
    );
  }
}

/// The reader's town: their phone's location, or one chosen from the list (searched by its name, in Arabic or in
/// Latin letters, or its country's).
Future<PrayerPlace?> showPlaceSheet(BuildContext context) =>
    showSheet<PrayerPlace>(context, builder: (_) => const _PlaceSheet());

class _PlaceSheet extends StatefulWidget {
  const _PlaceSheet();

  @override
  State<_PlaceSheet> createState() => _PlaceSheetState();
}

class _PlaceSheetState extends State<_PlaceSheet> {
  final _query = TextEditingController();
  Cities? _cities;
  List<PrayerPlace> _found = const [];
  bool _locating = false;
  HereError? _error;

  @override
  void initState() {
    super.initState();
    Cities.load().then((c) {
      if (!mounted) return;
      setState(() {
        _cities = c;
        _found = c.search('');
      });
    });
    _query.addListener(() {
      final c = _cities;
      if (c != null) setState(() => _found = c.search(_query.text));
    });
  }

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  Future<void> _useGps() async {
    setState(() {
      _locating = true;
      _error = null;
    });
    try {
      final at = await here();
      final cities = _cities ?? await Cities.load();
      if (mounted) Navigator.pop(context, placeAt(cities, at.lat, at.lng));
    } on HereError catch (e) {
      if (mounted) setState(() => _error = e);
    } finally {
      if (mounted) setState(() => _locating = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    final lang = t.localeName;
    final cities = _cities;
    final e = _error;
    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.85),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
          child: Text(t.salahPlace, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: c.text)),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: FilledButton.tonalIcon(
            onPressed: _locating ? null : _useGps,
            icon: _locating
                ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                : const Icon(Icons.my_location_rounded, size: 19),
            label: Text(_locating ? t.salahLocating : t.salahUseGps),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 4),
          child: Text(t.salahGpsHelp, style: TextStyle(fontSize: 12.5, color: c.soft, height: 1.4)),
        ),
        if (e != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: Note(
              kind: NoteKind.warn,
              action: onDesk ? null : switch (e) {
                HereError.off => TextButton(
                    onPressed: () => AppSettings.openAppSettings(type: AppSettingsType.location),
                    child: Text(t.openLocationSettings)),
                HereError.deniedForever => TextButton(
                    onPressed: () => AppSettings.openAppSettings(), child: Text(t.openAppSettings)),
                _ => null,
              },
              child: Text(switch (e) {
                HereError.off => t.salahGpsOff,
                HereError.denied => t.salahGpsDenied,
                HereError.deniedForever => t.salahGpsDeniedForever,
                HereError.failed => t.salahGpsFailed,
              }),
            ),
          ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
          child: TextField(
            controller: _query,
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(
              hintText: t.salahSearch,
              prefixIcon: const Icon(Icons.search_rounded),
              isDense: true,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
            ),
          ),
        ),
        Flexible(
          child: cities == null
              ? const Padding(padding: EdgeInsets.all(24), child: Center(child: CircularProgressIndicator()))
              : _found.isEmpty
                  ? Padding(
                      padding: const EdgeInsets.all(20),
                      child: Text(t.salahNoCity, textAlign: TextAlign.center, style: TextStyle(color: c.soft)))
                  : ListView.builder(
                      shrinkWrap: true,
                      itemCount: _found.length,
                      itemBuilder: (context, i) {
                        final p = _found[i];
                        // the other name under it (Latin under Arabic, and the other way), and the country
                        final other = lang == 'ar' && p.ar.isNotEmpty ? p.en : '';
                        return ListTile(
                          dense: true,
                          leading: Icon(Icons.location_on_outlined, color: c.soft),
                          title: Text(p.name(lang), style: TextStyle(fontSize: 15, color: c.text)),
                          subtitle: Text([if (other.isNotEmpty) other, cities.country(p.country, lang)].join(' · '),
                              style: TextStyle(fontSize: 12.5, color: c.soft)),
                          onTap: () => Navigator.pop(context, p),
                        );
                      },
                    ),
        ),
        const SizedBox(height: 8),
      ]),
    );
  }
}

/// How the prayers' times are worked out: as the place's country does (the first choice), or another way; and Asr
/// the Hanafi way or not.
Future<void> showMethodSheet(BuildContext context) => showSheet<void>(context, builder: (_) => const _MethodSheet());

class _MethodSheet extends StatelessWidget {
  const _MethodSheet();

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    final s = context.talqin.settings;
    return ListenableBuilder(
      listenable: s,
      builder: (context, _) {
        final country = s.prayerPlace?.country ?? '';
        final own = methodFor(country);
        final chosen = s.prayerMethod;
        return ConstrainedBox(
          constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.8),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
              child: Text(t.salahMethod, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: c.text)),
            ),
            Flexible(
              child: ListView(shrinkWrap: true, children: [
                RadioGroup<String>(
                  groupValue: chosen,
                  onChanged: (m) => s.prayerMethod = m == own ? null : m, // its country's: follows it if they move
                  child: Column(children: [
                    RadioListTile<String>(
                      value: own,
                      title: Text(t.salahMethodAuto(t.methodName(own)), style: TextStyle(fontSize: 14.5, color: c.text)),
                    ),
                    const Divider(height: 1),
                    for (final m in prayerMethods)
                      if (m != own)
                        RadioListTile<String>(
                          value: m,
                          dense: true,
                          title: Text(t.methodName(m), style: TextStyle(fontSize: 14, color: c.text)),
                        ),
                  ]),
                ),
              ]),
            ),
            const Divider(height: 1),
            SwitchListTile(
              value: s.prayerHanafi,
              onChanged: (v) => s.prayerHanafi = v == hanafiFor(country) ? null : v,
              title: Text(t.salahHanafi, style: TextStyle(fontSize: 14.5, color: c.text)),
              subtitle: Text(t.salahHanafiHelp, style: TextStyle(fontSize: 12.5, color: c.soft)),
            ),
            const SizedBox(height: 8),
          ]),
        );
      },
    );
  }
}
