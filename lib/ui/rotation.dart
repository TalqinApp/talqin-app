// Turning the screen on the Quran's pages (the Quran page, a lesson): a button turns it sideways or back, whatever the
// phone's own setting, while that page is shown. Under another page, and once it is left, the phone decides again (a
// phone that turns by itself turns them too).
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'widgets/screen_on.dart' show screenRoutes;

_TurnsHereState? _shown; // the page shown now where the button turns the screen
bool? _applied; // the way the screen is held to: sideways, upright, or null (as the phone is held)

void _hold(bool? sideways) {
  if (sideways == _applied) return;
  _applied = sideways;
  SystemChrome.setPreferredOrientations(switch (sideways) {
    true => const [DeviceOrientation.landscapeLeft, DeviceOrientation.landscapeRight],
    false => const [DeviceOrientation.portraitUp],
    null => const <DeviceOrientation>[],
  }).catchError((Object _) {}); // none in the tests
}

/// The screen on its side now.
bool isLandscape(BuildContext context) => MediaQuery.orientationOf(context) == Orientation.landscape;

/// The button: the screen turned the other way from how it is now, while this page is shown.
void turnScreen(BuildContext context) {
  final page = _shown;
  if (page == null) return;
  page._choice = !isLandscape(context);
  _hold(page._choice);
}

/// A page where the button turns the screen: its choice holds while the page is shown.
class TurnsHere extends StatefulWidget {
  final Widget child;
  const TurnsHere({super.key, required this.child});

  @override
  State<TurnsHere> createState() => _TurnsHereState();
}

class _TurnsHereState extends State<TurnsHere> with RouteAware {
  bool? _choice; // this page's, kept while another page is over it

  @override
  void initState() {
    super.initState();
    _shown = this;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final route = ModalRoute.of(context);
    if (route is PageRoute) screenRoutes.subscribe(this, route);
  }

  @override
  void didPushNext() {
    // another page over this one: as the phone is held (a page of its own that turns takes it from there)
    if (_shown != this) return;
    _shown = null;
    _hold(null);
  }

  @override
  void didPopNext() {
    _shown = this;
    _hold(_choice);
  }

  @override
  void dispose() {
    screenRoutes.unsubscribe(this);
    if (_shown == this) {
      _shown = null;
      _hold(null);
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
