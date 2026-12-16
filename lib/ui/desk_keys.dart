// The keyboard, on a computer (its browser too): Esc goes back as a phone's back does, F11 the window full screen; and on
// the pages of the Quran ([PageKeys]) the arrows turn the pages (the next one to the left, as a Mushaf's), space starts and
// stops reciting (a reciter playing: pauses them, and on again), H hides the text. The mouse's wheel turns the pages that are not scrolled.
import 'package:flutter/foundation.dart' show defaultTargetPlatform, kIsWeb;
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app.dart' show router;
import '../platform/desk.dart';
import '../platform/desk_window.dart';
import '../services.dart';

/// A keyboard is the usual way here: its keys are worth telling.
bool get hasKeyboard =>
    onDesk ||
    (kIsWeb && defaultTargetPlatform != TargetPlatform.android && defaultTargetPlatform != TargetPlatform.iOS);

/// Around the whole app: the keys that do the same everywhere (what is under took none of them: a dialog closes by
/// itself, a field keeps its letters).
class DeskKeys extends StatelessWidget {
  final Widget child;
  const DeskKeys({super.key, required this.child});

  @override
  Widget build(BuildContext context) => Focus(
        canRequestFocus: false,
        skipTraversal: true,
        onKeyEvent: (_, e) {
          if (e is! KeyDownEvent) return KeyEventResult.ignored;
          if (e.logicalKey == LogicalKeyboardKey.f11 && onDesk) {
            setWindowFull(!windowFull.value);
            return KeyEventResult.handled;
          }
          if (e.logicalKey == LogicalKeyboardKey.escape) {
            if (onDesk && windowFull.value) {
              setWindowFull(false);
              return KeyEventResult.handled;
            }
            // back, as a phone's (never out of the app)
            final update = context.talqin.update;
            if (update.value != null) {
              update.value = null; // "later"
              return KeyEventResult.handled;
            }
            if (router.canPop()) {
              router.routerDelegate.popRoute();
              return KeyEventResult.handled;
            }
          }
          return KeyEventResult.ignored;
        },
        child: child,
      );
}

/// A page of the Quran's keys and wheel: [onTurn] 1 the next page, -1 the one before; [onScroll] down (or up) a little,
/// or ([far]) nearly a screen (null: not scrolled, the wheel and those keys turn the pages; with [scrolls], the page
/// scrolls by itself: left to it). [onWheel]: told of the wheel, when the page scrolls by itself.
class PageKeys extends StatefulWidget {
  final ValueChanged<int>? onTurn;
  final void Function(int way, {required bool far})? onScroll;
  final ValueChanged<double>? onWheel;
  final bool scrolls;
  final VoidCallback? onStart, onHide;
  final Widget child;
  const PageKeys({super.key, this.onTurn, this.onScroll, this.onWheel, this.scrolls = false, this.onStart, this.onHide, required this.child});

  @override
  State<PageKeys> createState() => _PageKeysState();
}

class _PageKeysState extends State<PageKeys> {
  DateTime _wheelAt = DateTime(0);

  KeyEventResult _key(FocusNode node, KeyEvent e) {
    if (e is KeyUpEvent) return KeyEventResult.ignored;
    final keys = HardwareKeyboard.instance;
    if (keys.isControlPressed || keys.isAltPressed || keys.isMetaPressed) return KeyEventResult.ignored;
    final scroll = widget.onScroll, turn = widget.onTurn;
    final k = e.logicalKey, again = e is KeyRepeatEvent;
    final VoidCallback? act;
    if (widget.scrolls && (k == LogicalKeyboardKey.arrowDown || k == LogicalKeyboardKey.arrowUp ||
        k == LogicalKeyboardKey.pageDown || k == LogicalKeyboardKey.pageUp)) {
      act = null;
    } else if (k == LogicalKeyboardKey.arrowLeft) {
      act = turn == null ? null : () => turn(1);
    } else if (k == LogicalKeyboardKey.arrowRight) {
      act = turn == null ? null : () => turn(-1);
    } else if (k == LogicalKeyboardKey.pageDown || k == LogicalKeyboardKey.arrowDown) {
      act = scroll == null ? () => turn?.call(1) : () => scroll(1, far: k == LogicalKeyboardKey.pageDown);
    } else if (k == LogicalKeyboardKey.pageUp || k == LogicalKeyboardKey.arrowUp) {
      act = scroll == null ? () => turn?.call(-1) : () => scroll(-1, far: k == LogicalKeyboardKey.pageUp);
    } else if (k == LogicalKeyboardKey.space) {
      // a reciter playing: paused, or on again; the microphone (or the lesson's listening) only when none is
      final player = context.talqin.player;
      act = again ? () {} : (player.active ? (player.paused ? player.resume : player.pause) : widget.onStart);
    } else if (e.physicalKey == PhysicalKeyboardKey.keyH) {
      act = again ? () {} : widget.onHide; // the key itself: an Arabic keyboard's too
    } else {
      act = null;
    }
    if (act == null) return KeyEventResult.ignored;
    act();
    return KeyEventResult.handled;
  }

  void _wheel(PointerSignalEvent e) {
    if (e is PointerScrollEvent) widget.onWheel?.call(e.scrollDelta.dy);
    if (e is! PointerScrollEvent || widget.onScroll != null || widget.scrolls) return;
    final d = e.scrollDelta.dy;
    final now = DateTime.now();
    // a wheel's one notch, or a trackpad's whole stroke: one page
    if (d.abs() < 4 || now.difference(_wheelAt) < const Duration(milliseconds: 420)) return;
    _wheelAt = now;
    widget.onTurn?.call(d > 0 ? 1 : -1);
  }

  @override
  Widget build(BuildContext context) => Focus(
        autofocus: true,
        onKeyEvent: _key,
        child: Listener(onPointerSignal: _wheel, child: widget.child),
      );
}
