// The screen kept on while a page that needs it is shown (the Quran page, a lesson: reading, listening, reciting),
// or a job runs that needs it (the whole Mushaf downloading), and only then: another page over it, or the app's other
// pages, let it sleep as the phone is set to.
import 'package:flutter/widgets.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import '../../services.dart';

/// The app's pages coming and going (the router's observer): a page under another one knows it is covered.
final screenRoutes = RouteObserver<PageRoute<dynamic>>();

/// The screen kept on while [job] runs (the whole Mushaf downloading), whatever page is shown.
Future<T> keepScreenOnWhile<T>(Future<T> job) async {
  _ScreenOnState._held++;
  _ScreenOnState._apply();
  try {
    return await job;
  } finally {
    _ScreenOnState._held--;
    _ScreenOnState._apply();
  }
}

class ScreenOn extends StatefulWidget {
  final Widget child;
  const ScreenOn({super.key, required this.child});

  @override
  State<ScreenOn> createState() => _ScreenOnState();
}

class _ScreenOnState extends State<ScreenOn> with RouteAware {
  static var _held = 0; // pages shown now that keep the screen on
  static AppLifecycleListener? _life;
  bool _holding = false;

  static void _apply() {
    (_held > 0 ? WakelockPlus.enable() : WakelockPlus.disable()).catchError((Object _) {}); // none in the tests
  }

  void _hold(bool on) {
    if (on == _holding) return;
    _holding = on;
    _held += on ? 1 : -1;
    _apply();
  }

  @override
  void initState() {
    super.initState();
    // back in the app: on again (a browser lets it go when the page is hidden)
    _life ??= AppLifecycleListener(onResume: () {
      if (_held > 0) _apply();
    });
    _hold(true);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final route = ModalRoute.of(context);
    if (route is PageRoute) screenRoutes.subscribe(this, route);
  }

  @override
  void didPushNext() => _hold(false); // another page over this one

  @override
  void didPopNext() => _hold(true); // this one shown again

  @override
  void dispose() {
    screenRoutes.unsubscribe(this);
    _hold(false);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

/// The Quran page: while it is the page shown (no other page over it), the app opens on it again next time; anywhere
/// else (the dashboard, a lesson, the settings), on the dashboard.
class ReopenHere extends StatefulWidget {
  final Widget child;
  const ReopenHere({super.key, required this.child});

  @override
  State<ReopenHere> createState() => _ReopenHereState();
}

class _ReopenHereState extends State<ReopenHere> with RouteAware {
  static var _shown = 0; // such pages shown now (two for a moment: one Quran page making way for another)
  late final _settings = context.talqin.settings;
  bool _on = false;

  void _show(bool on) {
    if (on == _on) return;
    _on = on;
    _shown += on ? 1 : -1;
    _settings.reopenQuran = _shown > 0;
  }

  @override
  void initState() {
    super.initState();
    _show(true);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final route = ModalRoute.of(context);
    if (route is PageRoute) screenRoutes.subscribe(this, route);
  }

  @override
  void didPushNext() => _show(false); // another page over this one

  @override
  void didPopNext() => _show(true); // this one shown again

  @override
  void dispose() {
    screenRoutes.unsubscribe(this);
    _show(false);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
