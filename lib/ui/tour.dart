// A walk through a page: the first time it is opened, a few of its parts lit one at a time, each with a short word on
// what it does and how (the reader asked for it: many did not know how to use the app). Light on purpose: a dimmed
// screen with a hole round the part, a card beside it, a short fade; nothing that keeps drawing.
//
// When: once per page, the first time it opens, after a moment (the page settled); never over a sheet, a dialog or
// another walk, never while reciting or listening, never in the welcome steps. Marked seen as soon as it starts (left
// halfway, it does not come back). Only its buttons move it (Next, Back, Skip): a tap elsewhere does nothing.
// Skipped, a page's walk is not shown again (the others still are). Settings shows them all again; a page's (?) its own.
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show ScrollCacheExtent;
import 'package:flutter/services.dart';

import '../l10n/app_localizations.dart';
import '../services.dart';
import 'theme.dart';

/// A part of a page a walk can light: [id] names it ('home.wird'). [onShow]: what makes it shown first (its tab
/// opened), as its step comes.
class TourSpot extends StatefulWidget {
  final String id;
  final Widget child;
  final VoidCallback? onShow;
  const TourSpot(this.id, {super.key, required this.child, this.onShow});

  static final _spots = <String, Set<_TourSpotState>>{};

  /// The part [id] shown on [route] now (laid out, on screen or scrolled to), if any.
  static BuildContext? find(String id, ModalRoute<dynamic>? route) {
    for (final s in _spots[id] ?? const <_TourSpotState>{}) {
      if (!s.mounted || ModalRoute.of(s.context) != route) continue;
      final box = s.context.findRenderObject();
      if (box is! RenderBox || !box.attached || !box.hasSize || box.size.isEmpty) continue;
      if (!TickerMode.valuesOf(s.context).enabled) continue; // a page out of view (a PageView's, an IndexedStack's)
      return s.context;
    }
    return null;
  }

  @override
  State<TourSpot> createState() => _TourSpotState();
}

class _TourSpotState extends State<TourSpot> {
  @override
  void initState() {
    super.initState();
    TourSpot._spots.putIfAbsent(widget.id, () => {}).add(this);
  }

  @override
  void didUpdateWidget(TourSpot old) {
    super.didUpdateWidget(old);
    if (old.id == widget.id) return;
    TourSpot._spots[old.id]?.remove(this);
    TourSpot._spots.putIfAbsent(widget.id, () => {}).add(this);
  }

  @override
  void dispose() {
    TourSpot._spots[widget.id]?.remove(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

/// A list's cacheExtent on a page with a walk: all its parts built (a few cards), so each step's part is there to be
/// scrolled to, the ones below the screen and those scrolled past (Back).
const keepBuilt = ScrollCacheExtent.pixels(100000);

/// A step of a walk: the part lit ([spot]), its name and what to do with it.
class TourStep {
  final String spot;
  final String title;
  final String text;
  const TourStep(this.spot, this.title, this.text);
}

/// The walks shown, and whether to show them (Settings).
abstract final class Tours {
  /// Off in the app's tests (a walk would cover what they tap); the tests of the walks turn it on.
  static bool? debugOn;
  static bool get _on =>
      debugOn ?? !(kDebugMode && WidgetsBinding.instance.runtimeType.toString().contains('TestWidgetsFlutterBinding'));

  /// One at a time; heard (a page may hide what would cover the walk's parts).
  static final active = ValueNotifier<bool>(false);
  static bool get running => active.value;
  static set running(bool on) => active.value = on;

  /// Walks are shown (not in the app's tests).
  static bool get on => _on;
}

/// A page with a walk ([id]): shown the first time it opens, when [ready] (its parts there: what it shows loaded).
class PageTour extends StatefulWidget {
  final String id;
  final List<TourStep> Function(BuildContext context) steps;
  final bool Function()? ready;
  final Widget child;
  const PageTour({super.key, required this.id, required this.steps, this.ready, required this.child});

  static final _shown = <_PageTourState>{};

  // the walk of the page [context] is on (its app bar's (?) is outside it): the latest built
  static _PageTourState? _on(BuildContext context) {
    final route = ModalRoute.of(context);
    return _shown.where((x) => x.mounted && ModalRoute.of(x.context) == route).lastOrNull;
  }

  /// The walk of the page [context] is on, again (its (?)).
  static void replay(BuildContext context) => _on(context)?._show();

  /// The page [context] is on has a walk.
  static bool has(BuildContext context) => _on(context) != null;

  @override
  State<PageTour> createState() => _PageTourState();
}

class _PageTourState extends State<PageTour> {
  Timer? _wait;
  var _tries = 0;
  late final _settings = context.talqin.settings;

  @override
  void initState() {
    super.initState();
    PageTour._shown.add(this);
    _settings.addListener(_arm); // shown all again (Settings): the page already open too
    _arm();
  }

  @override
  void dispose() {
    _wait?.cancel();
    _settings.removeListener(_arm);
    PageTour._shown.remove(this);
    super.dispose();
  }

  // not seen yet: looked at in a moment (the page settled)
  void _arm() {
    if (!Tours._on || _wait != null || _settings.tourSeen(widget.id)) return;
    _tries = 0;
    _wait = Timer(const Duration(milliseconds: 800), _try);
  }

  // the page in front, nothing going on: shown; else looked at again a little later (a minute at most, then the next
  // time the page opens)
  void _try() {
    _wait = null;
    if (!mounted || _settings.tourSeen(widget.id)) return;
    if (_free()) {
      _show();
    } else if (++_tries < 60) {
      _wait = Timer(const Duration(seconds: 1), _try);
    }
  }

  bool _free() {
    final s = context.talqin;
    return !Tours.running &&
        (ModalRoute.of(context)?.isCurrent ?? true) &&
        !s.recitation.busy &&
        !s.player.playing &&
        (widget.ready?.call() ?? true);
  }

  Future<void> _show() async {
    if (!mounted || Tours.running) return;
    final route = ModalRoute.of(context);
    final steps = [for (final s in widget.steps(context)) if (TourSpot.find(s.spot, route) != null) s];
    if (steps.isEmpty) return; // none of its parts shown now: the next time
    context.talqin.settings.setTourSeen(widget.id); // started: not again (left halfway too)
    Tours.running = true;
    try {
      await Navigator.of(context, rootNavigator: true).push(_TourRoute(steps, route));
    } finally {
      Tours.running = false;
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

class _TourRoute extends PopupRoute<void> {
  final List<TourStep> steps;
  final ModalRoute<dynamic>? page;
  _TourRoute(this.steps, this.page);

  @override
  Color? get barrierColor => null; // the dim is drawn round the hole

  @override
  bool get barrierDismissible => false;

  @override
  String? get barrierLabel => null;

  @override
  Duration get transitionDuration => const Duration(milliseconds: 180);

  @override
  Widget buildPage(BuildContext context, Animation<double> animation, Animation<double> secondaryAnimation) =>
      _TourView(steps: steps, page: page);

  @override
  Widget buildTransitions(
          BuildContext context, Animation<double> animation, Animation<double> secondaryAnimation, Widget child) =>
      FadeTransition(opacity: animation, child: child);
}

class _TourView extends StatefulWidget {
  final List<TourStep> steps;
  final ModalRoute<dynamic>? page;
  const _TourView({required this.steps, required this.page});

  @override
  State<_TourView> createState() => _TourViewState();
}

class _TourViewState extends State<_TourView> {
  var _i = 0;
  Rect? _hole; // where the part is, on this screen
  var _moving = true; // scrolled to: the card waits
  var _nudged = false; // a tap beside the buttons: «next» glows for a moment (only the buttons move it)
  Timer? _unnudge;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _go(0));
  }

  // to step [i] (coming from the one before it, or after it: [back]): its part scrolled into view, then lit
  Future<void> _go(int i, {bool back = false}) async {
    if (i >= widget.steps.length) return _close();
    if (i < 0) return _go(0);
    final first = TourSpot.find(widget.steps[i].spot, widget.page);
    if (first == null) {
      // gone meanwhile: the one after it (or before it); none before: from here on
      if (back && i == 0) return _go(_i);
      return _go(back ? i - 1 : i + 1, back: back);
    }
    setState(() {
      _i = i;
      _moving = true;
    });
    // shown first (its tab opened): drawn so, then looked for again
    final show = (first.widget as TourSpot).onShow;
    if (show != null) {
      show();
      WidgetsBinding.instance.scheduleFrame();
      await WidgetsBinding.instance.endOfFrame;
      if (!mounted || _i != i) return;
    }
    final spot = show == null ? first : TourSpot.find(widget.steps[i].spot, widget.page);
    if (spot == null || !spot.mounted) return _go(back ? i - 1 : i + 1, back: back);
    final scroll = Scrollable.maybeOf(spot);
    if (scroll != null) {
      // a tall part: from its top, as much of it lit as there is room for
      final tall = (spot.size?.height ?? 0) > scroll.position.viewportDimension * 0.5;
      await Scrollable.ensureVisible(spot,
          alignment: tall ? 0 : 0.35, duration: const Duration(milliseconds: 250), curve: Curves.easeOut);
    }
    if (!mounted || _i != i) return;
    // the next frame: where it is now
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _i != i) return;
      setState(() {
        _hole = _rectOf(widget.steps[i].spot);
        _moving = false;
      });
    });
    WidgetsBinding.instance.scheduleFrame();
  }

  Rect? _rectOf(String id) {
    final spot = TourSpot.find(id, widget.page);
    final box = spot?.findRenderObject() as RenderBox?;
    final me = context.findRenderObject() as RenderBox?;
    if (box == null || me == null || !me.hasSize) return null;
    final at = me.globalToLocal(box.localToGlobal(Offset.zero));
    return (at & box.size).intersect(Offset.zero & me.size);
  }

  void _close() {
    if (mounted) Navigator.of(context).pop();
  }

  void _next() {
    if (_moving) return;
    _go(_i + 1);
  }

  /// A tap on the dim or the part: «next» glows for a moment, the card's edge thicker (only the buttons move it).
  void _nudge() {
    _unnudge?.cancel();
    setState(() => _nudged = true);
    _unnudge = Timer(const Duration(milliseconds: 450), () {
      if (mounted) setState(() => _nudged = false);
    });
  }

  @override
  void dispose() {
    _unnudge?.cancel();
    super.dispose();
  }

  void _back() {
    if (_moving || _i == 0) return;
    _go(_i - 1, back: true);
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    final size = MediaQuery.sizeOf(context); // turned or resized: the part looked for again
    final step = widget.steps[_i];
    final hole = _moving ? null : (_rectOf(step.spot) ?? _hole);
    final last = _i == widget.steps.length - 1;
    final first = _i == 0;
    // a clear edge and a deep shadow: it stands out over a lit part as big as the screen too (the card over it)
    final card = Material(
      color: c.card,
      elevation: 16,
      shadowColor: Colors.black,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: c.primary, width: _nudged ? 3 : 1.5),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 14, 18, 8),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Expanded(
              child: Text(step.title,
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: c.primaryText, height: 1.4)),
            ),
            const SizedBox(width: 8),
            Padding(
              padding: const EdgeInsets.only(top: 3),
              child: Text(t.tourCount(_i + 1, widget.steps.length), style: TextStyle(fontSize: 12.5, color: c.soft)),
            ),
          ]),
          const SizedBox(height: 4),
          Flexible(
            child: SingleChildScrollView(
              child: Text(step.text, style: TextStyle(fontSize: 14.5, color: c.text, height: 1.65)),
            ),
          ),
          const SizedBox(height: 6),
          // skip at the start; back and on at the end (only these move it: a tap elsewhere makes «next» glow a moment)
          Row(children: [
            if (!last)
              TextButton(
                key: const ValueKey('tourSkip'),
                onPressed: _close,
                style: TextButton.styleFrom(foregroundColor: c.soft, padding: const EdgeInsets.symmetric(horizontal: 8)),
                child: Text(t.tourSkip),
              ),
            const Spacer(),
            if (!first) ...[
              OutlinedButton(
                key: const ValueKey('tourBack'),
                onPressed: _back,
                style: OutlinedButton.styleFrom(minimumSize: const Size(64, 40), padding: const EdgeInsets.symmetric(horizontal: 12)),
                child: Text(t.tourBack),
              ),
              const SizedBox(width: 8),
            ],
            // a soft glow round it for a moment (a tap elsewhere)
            AnimatedContainer(
              key: const ValueKey('tourGlow'),
              duration: const Duration(milliseconds: 180),
              curve: Curves.easeOut,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(color: c.primary.withValues(alpha: _nudged ? 0.45 : 0), blurRadius: 14, spreadRadius: 3),
                ],
              ),
              child: FilledButton(
                key: const ValueKey('tourNext'),
                onPressed: _next,
                style: FilledButton.styleFrom(
                    minimumSize: const Size(80, 40), padding: const EdgeInsets.symmetric(horizontal: 14)),
                child: Text(last ? t.tourDone : t.tourNext),
              ),
            ),
          ]),
        ]),
      ),
    );
    // the arrows as the text reads: on toward the end of the line, back toward its start
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.escape): _close,
        const SingleActivator(LogicalKeyboardKey.enter): _next,
        const SingleActivator(LogicalKeyboardKey.space): _next,
        const SingleActivator(LogicalKeyboardKey.arrowLeft): rtl ? _next : _back,
        const SingleActivator(LogicalKeyboardKey.arrowRight): rtl ? _back : _next,
      },
      child: Focus(
        autofocus: true,
        child: Stack(children: [
          // a tap on the dim or the part does not reach the page: the buttons are shown (they move it)
          Positioned.fill(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: _nudge,
              // the hole slides to the next part (none yet: all dimmed)
              child: (hole ?? _hole) == null
                  ? CustomPaint(size: size, painter: _Dim(null, c.primary))
                  : TweenAnimationBuilder<Rect?>(
                      tween: RectTween(end: hole ?? _hole),
                      duration: const Duration(milliseconds: 220),
                      curve: Curves.easeOut,
                      builder: (context, r, _) => CustomPaint(size: size, painter: _Dim(r, c.primary)),
                    ),
            ),
          ),
          if (hole != null)
            Positioned.fill(
              child: SafeArea(
                child: CustomSingleChildLayout(
                  delegate: _CardPlace(hole.shift(-_safeOffset(context)), MediaQuery.paddingOf(context)),
                  child: Semantics(
                    liveRegion: true,
                    container: true,
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 150),
                      child: KeyedSubtree(key: ValueKey(_i), child: card),
                    ),
                  ),
                ),
              ),
            ),
        ]),
      ),
    );
  }

  Offset _safeOffset(BuildContext context) {
    final p = MediaQuery.paddingOf(context);
    return Offset(p.left, p.top);
  }
}

/// The screen dimmed, but for a rounded hole round the part (a thin light ring round it).
class _Dim extends CustomPainter {
  final Rect? hole;
  final Color ring;
  _Dim(this.hole, this.ring);

  @override
  void paint(Canvas canvas, Size size) {
    final all = Offset.zero & size;
    final dim = Paint()..color = Colors.black.withValues(alpha: 0.62);
    final h = hole;
    if (h == null) {
      canvas.drawRect(all, dim);
      return;
    }
    final r = RRect.fromRectAndRadius(h.inflate(6), const Radius.circular(16));
    canvas.drawPath(Path()
      ..fillType = PathFillType.evenOdd
      ..addRect(all)
      ..addRRect(r), dim);
    canvas.drawRRect(
        r,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5
          ..color = Colors.white.withValues(alpha: 0.9));
  }

  @override
  bool shouldRepaint(_Dim old) => old.hole != hole || old.ring != ring;
}

/// The card under the lit part, or over it when there is more room there; over the part's own bottom when it is
/// most of the screen (the Mushaf's page).
class _CardPlace extends SingleChildLayoutDelegate {
  final Rect hole; // in the safe area's terms
  final EdgeInsets pad;
  _CardPlace(this.hole, this.pad);

  static const _gap = 14.0, _side = 16.0;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints c) => BoxConstraints(
        maxWidth: (c.maxWidth - 2 * _side).clamp(0, 400),
        maxHeight: c.maxHeight * 0.5,
      );

  @override
  Offset getPositionForChild(Size size, Size child) {
    final x = (hole.center.dx - child.width / 2).clamp(_side, (size.width - _side - child.width).clamp(_side, 1e9));
    final below = size.height - hole.bottom - _gap - 8;
    final above = hole.top - _gap - 8;
    double y;
    if (below >= child.height && below >= above) {
      y = hole.bottom + _gap;
    } else if (above >= child.height) {
      y = hole.top - _gap - child.height;
    } else if (below >= child.height) {
      y = hole.bottom + _gap;
    } else {
      y = size.height - child.height - 24; // the part is most of the screen: the card over its bottom
    }
    return Offset(x, y.clamp(8, (size.height - child.height - 8).clamp(8, 1e9)));
  }

  @override
  bool shouldRelayout(_CardPlace old) => old.hole != hole || old.pad != pad;
}
